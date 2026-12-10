-- =====================================================================
-- Observabilidade Inteligente — Schema do Supabase (PostgreSQL + pgvector)
-- Execute no Supabase: SQL Editor -> New query -> colar -> Run
-- =====================================================================

-- 1) Extensão vetorial ---------------------------------------------------
create extension if not exists vector;

-- 2) Base vetorial (formato esperado pelo nó "Supabase Vector Store" do n8n)
create table if not exists documents (
  id        bigserial primary key,
  content   text,                -- trecho (chunk) do documento
  metadata  jsonb,               -- arquivo, categoria, data de carga...
  embedding vector(3072)         -- Google gemini-embedding-001
);

-- Função de busca por similaridade usada pelo n8n (queryName = match_documents)
create or replace function match_documents (
  query_embedding vector(3072),
  match_count int default null,
  filter jsonb default '{}'
) returns table (
  id bigint,
  content text,
  metadata jsonb,
  similarity float
)
language plpgsql
as $$
#variable_conflict use_column
begin
  return query
  select
    id,
    content,
    metadata,
    1 - (documents.embedding <=> query_embedding) as similarity
  from documents
  where metadata @> filter
  order by documents.embedding <=> query_embedding
  limit match_count;
end;
$$;

-- 3) Catálogo / status das automações monitoradas -------------------------
create table if not exists automacoes (
  codigo            text primary key,          -- AUT-01 ...
  nome              text not null,
  plataforma        text not null,
  responsavel       text not null,
  criticidade       text not null check (criticidade in ('Crítica','Alta','Média','Baixa')),
  status            text not null check (status in ('operando','degradado','falhando','pausado')),
  ultima_execucao   timestamptz,
  execucoes_7d      int default 0,
  falhas_7d         int default 0,
  taxa_erro_7d_pct  numeric generated always as
                     (case when execucoes_7d > 0 then round(100.0 * falhas_7d / execucoes_7d, 1) else 0 end) stored,
  ultimo_erro       text
);

-- 4) Histórico de incidentes ----------------------------------------------
create table if not exists incidentes (
  id            bigserial primary key,
  codigo        text unique not null,           -- INC-AAAA-NNNN
  titulo        text not null,
  automacao     text,                           -- código/nome da automação
  categoria     text,
  severidade    text check (severidade in ('P1','P2','P3','P4')),
  descricao     text,
  causa_raiz    text,
  solucao       text,
  status        text not null default 'aberto' check (status in ('aberto','em_analise','resolvido')),
  origem        text not null default 'manual',  -- manual | assistente_ia
  aprovado_por  text,
  aberto_em     timestamptz not null default now(),
  resolvido_em  timestamptz
);

-- 5) Log de execuções do assistente (base dos indicadores) ----------------
create table if not exists execucoes_log (
  id                 bigserial primary key,
  criado_em          timestamptz not null default now(),
  workflow           text not null default 'agente_telegram',
  chat_id            text,
  usuario            text,
  pergunta           text,
  resposta           text,
  categoria          text,
  severidade         text,
  confianca          numeric(3,2),
  fontes_qtd         int default 0,
  fontes             text,
  ferramentas_usadas text,
  json_valido        boolean,
  info_insuficiente  boolean default false,
  requer_aprovacao   boolean default false,
  decisao_humana     text,            -- aprovado | rejeitado_ou_expirado | null
  status             text not null,   -- sucesso | erro | falha_workflow
  tempo_ms           int,
  erro               text,
  nota_usuario       int check (nota_usuario between 1 and 5)
);

create index if not exists idx_execucoes_log_criado on execucoes_log (criado_em desc);
create index if not exists idx_execucoes_log_chat   on execucoes_log (chat_id, criado_em desc);

-- 6) Indicadores (KPIs) -----------------------------------------------------
-- Visão consolidada dos últimos 30 dias
create or replace view vw_kpis_assistente with (security_invoker = true) as
select
  count(*)                                                       as total_execucoes,
  count(*) filter (where status = 'sucesso')                     as sucessos,
  count(*) filter (where status <> 'sucesso')                    as falhas,
  round(100.0 * count(*) filter (where status = 'sucesso') / nullif(count(*), 0), 1) as taxa_sucesso_pct,
  round(avg(tempo_ms) filter (where status = 'sucesso'))::int   as tempo_medio_ms,
  round((percentile_cont(0.95) within group (order by tempo_ms)
         filter (where status = 'sucesso'))::numeric)::int       as tempo_p95_ms,
  round(avg(confianca) filter (where status = 'sucesso'), 2)     as confianca_media,
  round(100.0 * count(*) filter (where status = 'sucesso' and fontes_qtd > 0)
        / nullif(count(*) filter (where status = 'sucesso'), 0), 1) as pct_respostas_com_fontes,
  round(100.0 * count(*) filter (where status = 'sucesso' and info_insuficiente)
        / nullif(count(*) filter (where status = 'sucesso'), 0), 1) as pct_info_insuficiente,
  round(100.0 * count(*) filter (where status = 'sucesso' and json_valido)
        / nullif(count(*) filter (where status = 'sucesso'), 0), 1) as pct_formato_valido,
  round(avg(nota_usuario), 2)                                    as nota_media_usuarios,
  count(nota_usuario)                                            as qtd_avaliacoes,
  count(*) filter (where requer_aprovacao)                       as acoes_propostas,
  count(*) filter (where decisao_humana = 'aprovado')            as acoes_aprovadas,
  count(*) filter (where decisao_humana like 'rejeitado%')       as acoes_rejeitadas,
  max(criado_em)                                                 as ultima_execucao
from execucoes_log
where criado_em >= now() - interval '30 days';

-- Série diária (horário de Brasília)
create or replace view vw_kpis_diarios with (security_invoker = true) as
select
  (criado_em at time zone 'America/Sao_Paulo')::date             as dia,
  count(*)                                                       as execucoes,
  count(*) filter (where status = 'sucesso')                     as sucessos,
  count(*) filter (where status <> 'sucesso')                    as falhas,
  round(avg(tempo_ms) filter (where status = 'sucesso'))::int   as tempo_medio_ms,
  round(avg(confianca) filter (where status = 'sucesso'), 2)     as confianca_media,
  round(avg(nota_usuario), 2)                                    as nota_media
from execucoes_log
group by 1
order by 1 desc;

-- 7) Segurança --------------------------------------------------------------
-- RLS ligado e sem políticas: as chaves públicas (anon) não acessam nada.
-- O n8n usa a service_role / usuário postgres (guardados apenas no
-- gerenciador de credenciais do n8n), que ignoram o RLS.
alter table documents     enable row level security;
alter table automacoes    enable row level security;
alter table incidentes    enable row level security;
alter table execucoes_log enable row level security;

-- 8) Ajustes de segurança aplicados após a primeira execução -------------
-- A tabela de memória do chat é criada automaticamente pelo n8n (Postgres Chat Memory)
-- sem RLS; habilite assim que ela existir:
alter table if exists n8n_chat_histories enable row level security;
-- Fixa o search_path da função de busca (recomendação do Security Advisor do Supabase)
alter function match_documents(vector, int, jsonb) set search_path = public;
