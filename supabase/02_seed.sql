-- =====================================================================
-- Dados de exemplo (empresa fictícia NovaOps Tecnologia)
-- Execute depois do 01_schema.sql
-- =====================================================================

insert into automacoes (codigo, nome, plataforma, responsavel, criticidade, status, ultima_execucao, execucoes_7d, falhas_7d, ultimo_erro) values
('AUT-01','Onboarding de Clientes','n8n','Larissa Monteiro','Alta','operando',   now() - interval '35 minutes', 142,  3, 'HTTP 429 ReceitaWS'),
('AUT-02','Emissão de Notas Fiscais','n8n','Rafael Duarte','Crítica','degradado', now() - interval '12 minutes', 672, 41, 'HTTP 503 Service Unavailable - API NFS-e prefeitura'),
('AUT-03','Atendimento WhatsApp com IA','n8n + OpenAI','Bianca Freitas','Alta','operando', now() - interval '1 minute', 5310, 22, 'Timeout Chatwoot'),
('AUT-04','Conciliação Bancária','Power Automate','Rafael Duarte','Média','operando', now() - interval '8 hours', 7, 0, null),
('AUT-05','Sincronização de Estoque','n8n','Thiago Ramos','Alta','falhando', now() - interval '9 minutes', 1008, 187, 'HTTP 429 Too Many Requests - Shopify'),
('AUT-06','Relatórios Diários de BI','n8n + BigQuery + Power BI','Pedro Portugal','Média','operando', now() - interval '9 hours', 7, 1, 'HTTP 401 Power BI - segredo do Service Principal'),
('AUT-07','Cobrança Automática','n8n + Asaas','Rafael Duarte','Alta','operando', now() - interval '6 hours', 7, 0, null),
('AUT-08','Abertura de Chamados','Make + Jira','Marcos Lima','Baixa','pausado', now() - interval '3 days', 58, 2, 'Cenário pausado para manutenção')
on conflict (codigo) do nothing;

insert into incidentes (codigo, titulo, automacao, categoria, severidade, descricao, causa_raiz, solucao, status, aberto_em, resolvido_em) values
('INC-2026-0001','Falha de autenticação no HubSpot','AUT-01 Onboarding de Clientes','credenciais','P2',
 'Workflow de onboarding falhando com invalid_grant ao buscar negócios no HubSpot.','Token OAuth2 do HubSpot expirado após 6 meses.','Credencial reconectada e 18 execuções reprocessadas.','resolvido','2026-04-03 10:12-03','2026-04-03 12:40-03'),
('INC-2026-0002','Limite da ReceitaWS excedido','AUT-01 Onboarding de Clientes','limite_de_taxa','P3',
 'Erros HTTP 429 na validação de CNPJ durante importação em lote.','Lote de 60 clientes processado sem pausa (limite 3 req/min).','Loop com lotes de 3 itens e Wait de 60 s.','resolvido','2026-05-11 14:05-03','2026-05-11 16:30-03'),
('INC-2026-0003','NFS-e não emitida - certificado vencido','AUT-02 Emissão de Notas Fiscais','credenciais','P1',
 'API da prefeitura retornando HTTP 403 certificado inválido.','Certificado digital A1 expirado.','Novo certificado instalado e notas reprocessadas. Ver PM-02.','resolvido','2026-06-02 08:15-03','2026-06-02 12:20-03'),
('INC-2026-0004','Instabilidade da API de NFS-e no fim do dia','AUT-02 Emissão de Notas Fiscais','timeout','P3',
 'HTTP 503 entre 18h e 20h em vários dias da semana.','Janela de instabilidade conhecida da prefeitura.','Retentativa com backoff e reprocessamento após 20h.','resolvido','2026-06-18 18:40-03','2026-06-18 20:30-03'),
('INC-2026-0005','Webhook do WhatsApp sem eventos','AUT-03 Atendimento WhatsApp com IA','webhook','P2',
 'Nenhuma mensagem chegando ao n8n apesar de clientes enviando mensagens.','URL de teste (/webhook-test/) cadastrada no Meta após atualização.','URL de produção recadastrada no painel do Meta.','resolvido','2026-07-01 09:00-03','2026-07-01 09:45-03'),
('INC-2026-0006','Campos nulos na conciliação','AUT-04 Conciliação Bancária','dados_invalidos','P3',
 'Fluxo do Power Automate falhando com Cannot read properties of null.','Banco passou a enviar o campo memo vazio no OFX.','Tratamento de nulos com valor padrão.','resolvido','2026-07-22 07:10-03','2026-07-22 11:00-03'),
('INC-2026-0007','Cobranças duplicadas','AUT-07 Cobrança Automática','execucao_duplicada','P1',
 '312 clientes receberam lembrete duplicado e 41 boletos duplicados.','Reprocessamento manual sem chave de idempotência.','Boletos cancelados, clientes comunicados, idempotência implementada. Ver PM-01.','resolvido','2026-08-14 09:25-03','2026-08-14 15:10-03'),
('INC-2026-0008','Relatório de BI não atualizado','AUT-06 Relatórios Diários de BI','credenciais','P3',
 'Dataset do Power BI sem atualização; API retornando HTTP 401.','Segredo do Service Principal expirado (validade 12 meses).','Novo segredo gerado e credencial atualizada no n8n.','resolvido','2026-08-29 08:30-03','2026-08-29 09:50-03'),
('INC-2026-0009','Falta de memória no sync de estoque','AUT-05 Sincronização de Estoque','infraestrutura','P2',
 'Execução cancelada com JavaScript heap out of memory.','Consulta trazendo 12 mil produtos de uma vez.','Paginação de 250 itens e sub-workflow por página.','resolvido','2026-09-08 13:00-03','2026-09-08 16:20-03'),
('INC-2026-0010','Conexão recusada com o banco','AUT-06 Relatórios Diários de BI','infraestrutura','P3',
 'Erro too many clients ao gravar staging no Postgres.','Execuções paralelas abrindo conexões diretas.','Uso do pooler do Supabase em modo sessão.','resolvido','2026-09-15 06:10-03','2026-09-15 07:30-03'),
('INC-2026-0011','Estoque divergente por HTTP 429','AUT-05 Sincronização de Estoque','limite_de_taxa','P2',
 '23 produtos vendidos sem saldo durante campanha.','Limite de 2 req/s da Shopify excedido; erros ignorados.','Lotes de 20 itens com pausa e backoff. Ver PM-03.','resolvido','2026-09-25 11:30-03','2026-09-25 15:00-03'),
('INC-2026-0012','JSON inválido no onboarding','AUT-01 Onboarding de Clientes','dados_invalidos','P3',
 'Unexpected token ao processar resposta da ReceitaWS.','API retornou HTML de manutenção em vez de JSON.','Validação do content-type antes do parse.','resolvido','2026-10-06 15:20-03','2026-10-06 16:05-03'),
('INC-2026-0013','Chamados duplicados no Jira','AUT-08 Abertura de Chamados','execucao_duplicada','P4',
 'Formulário criando dois chamados por envio.','Cenário do Make com dois gatilhos ativos.','Gatilho duplicado removido.','resolvido','2026-10-17 10:00-03','2026-10-18 09:00-03'),
('INC-2026-0014','Atendimento WhatsApp sem respostas','AUT-03 Atendimento WhatsApp com IA','limite_de_taxa','P2',
 'IA parou de responder; OpenAI retornando insufficient_quota.','Cota mensal da chave OpenAI atingida.','Limite aumentado e transbordo para humanos. Ver PM-04.','resolvido','2026-10-30 14:10-03','2026-10-30 15:50-03'),
('INC-2026-0015','Sincronização de estoque com HTTP 429 recorrente','AUT-05 Sincronização de Estoque','limite_de_taxa','P2',
 'Taxa de erro acima de 15% nos últimos 7 dias por Too Many Requests.','Em análise: aumento de catálogo após Black Friday.',null,'em_analise','2026-12-08 09:30-03',null)
on conflict (codigo) do nothing;
