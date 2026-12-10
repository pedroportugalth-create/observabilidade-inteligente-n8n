# Como configurar e executar — Observabilidade Inteligente (n8n Cloud)

## Visão geral dos arquivos

```
projeto_n8n/
├── supabase/
│   ├── 01_schema.sql        # pgvector, tabela documents, match_documents, tabelas e views de KPI, RLS
│   └── 02_seed.sql          # 8 automações e 15 incidentes de exemplo (empresa fictícia NovaOps)
├── base_conhecimento/       # 6 documentos .md indexados no RAG
├── workflows/
│   ├── 01_ingestao_base_conhecimento.json   # Formulário → chunks → embeddings → Supabase
│   ├── 02_servidor_mcp_monitoramento.json   # MCP Server com 4 ferramentas
│   ├── 03_agente_monitoramento_telegram.json# Bot + AI Agent + RAG + MCP + logs + aprovação humana
│   ├── 04_tratamento_global_erros.json      # Error Workflow central
│   └── 05_relatorio_diario_indicadores.json # Relatório diário com análise por IA
└── testes/casos_de_teste.md
```

## Arquitetura (resumo)

```
Telegram ──► [03] Validação/roteamento ──► AI Agent (Gemini 3.5 Flash-Lite)
                                             ├─ RAG: Supabase Vector Store (documents, pgvector)
                                             ├─ MCP Client ──► [02] MCP Server ──► Postgres (incidentes, automacoes, KPIs)
                                             └─ Memória por chat (Postgres)
              ◄── resposta formatada ◄── parse JSON + métricas ──► execucoes_log
                                             └─ ação sugerida? ──► aprovação humana no Telegram ──► incidentes
[01] Formulário ──► embeddings ──► documents        [04] Error Trigger ──► log + alerta
[05] Agendamento 08h ──► KPIs ──► análise IA ──► Telegram
```

## Passo 1 — Supabase
1. Crie um projeto em supabase.com (plano gratuito serve).
2. Em **SQL Editor**, execute `supabase/01_schema.sql` e depois `supabase/02_seed.sql`.
3. Anote:
   - **Project URL** e **service_role key** (Project Settings → API) → credencial *Supabase API* no n8n.
   - Dados de conexão do **Session pooler** (Connect → Session pooler, porta 5432; ex.: aws-0-eu-central-1.pooler.supabase.com, usuário postgres.<ref>): host, database `postgres`, usuário `postgres.<ref>`, senha → credencial *Postgres* no n8n (ative SSL).

> A service_role ignora o RLS: guarde-a apenas no gerenciador de credenciais do n8n.

## Passo 2 — Telegram
1. No Telegram, fale com **@BotFather** → `/newbot` → copie o token.
2. Descubra seu chat ID (ex.: envie uma mensagem para **@userinfobot**).

## Passo 3 — Credenciais no n8n Cloud (menu *Credentials*)
| Nome sugerido | Tipo | Conteúdo |
|---|---|---|
| Google Gemini | Google Gemini (PaLM) API | chave do Google AI Studio (aistudio.google.com) |
| Supabase API | Supabase API | Project URL + service_role key |
| Supabase Postgres | Postgres | dados do Session pooler, SSL ativo |
| Telegram Bot | Telegram API | token do BotFather |
| MCP Bearer Token | Bearer Auth | um token aleatório longo (ex.: gerado em um gerenciador de senhas) |

## Passo 4 — Importar e ajustar os workflows
Em *Workflows → Import from File*, importe na ordem abaixo. Ao abrir cada um, clique nos nós com alerta e selecione a credencial correspondente.

1. **04 – Tratamento Global de Erros:** no nó *Formatar erro*, troque `SEU_CHAT_ID`. Salve.
2. **02 – Servidor MCP:** ative o workflow. Abra o nó *Servidor MCP* e copie a **Production URL** (termina em `/mcp/monitoramento-lowcode/sse`).
3. **01 – Ingestão:** ative, abra a *Production URL* do formulário e envie os arquivos de `base_conhecimento/` (pode enviar todos de uma vez escolhendo a categoria mais próxima, ou um envio por categoria). Confira no Supabase: `select metadata->>'arquivo', count(*) from documents group by 1;`
4. **03 – Agente:**
   - nó *Configuração*: `chats_autorizados` (IDs separados por vírgula; vazio libera todos) e `chat_supervisor` (quem aprova as ações);
   - nó *servidor_mcp_monitoramento*: cole a URL do passo 2 no campo SSE Endpoint;
   - ative o workflow.
5. **05 – Relatório diário:** troque `SEU_CHAT_ID` no nó *Preparar dados* e ative.
6. Em **Settings** dos workflows 01, 02, 03 e 05, defina **Error Workflow = "04 - Tratamento Global de Erros"**.

## Passo 5 — Testar
Envie `/ajuda` ao bot e siga `testes/casos_de_teste.md`. Para os indicadores: `/status` no bot ou `select * from vw_kpis_assistente;` no Supabase.

## Modelos de IA utilizados
- **LLM:** Google Gemini `gemini-3.5-flash-lite` (agente e relatório diário). O `gemini-2.5-flash` foi descontinuado para contas novas.
- **Embeddings:** `gemini-embedding-001` (3072 dimensões), por isso a coluna `embedding` é `vector(3072)`.
- A versão inicial previa OpenAI; a troca para Gemini foi feita por custo (camada gratuita).

## Observações e solução de problemas
- **Postgres "SSL certificate is not trusted":** ative *Ignore SSL Issues* na credencial (a conexão continua criptografada) ou cole a CA do Supabase (Database → SSL Configuration → Download certificate) no campo *CA Certificate*.
- **n8n 2.x:** o Error Workflow precisa estar publicado antes de ser selecionado nos outros workflows; após editar um workflow publicado, publique de novo.
- **Erro "Single '}' in template" ou variável ausente no agente:** não use chaves `{ }` no *System Message*; o prompt fornecido já evita isso.
- **MCP não conecta:** confira se o workflow 02 está ativo, se a URL é a de produção (não a de teste) e se ambos os nós usam a mesma credencial Bearer.
- **Versões de nós:** os JSONs usam versões estáveis dos nós; se o n8n sugerir atualizar algum nó, é seguro manter como está. Na versão mais nova do nó *MCP Client Tool*, o campo se chama *Endpoint* e há a opção de transporte *SSE*.
- **Aprovação humana:** o nó *Send and Wait* envia ao supervisor uma mensagem com botões Aprovar/Rejeitar (dupla confirmação). A execução fica em espera até a resposta ou por no máximo 2 h.
- **Segurança:** nunca suba credenciais para o GitHub. Os JSONs exportados contêm só o nome/ID das credenciais, não os segredos; mesmo assim, revise antes de publicar.
