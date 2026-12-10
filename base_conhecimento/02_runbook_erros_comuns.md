# Runbook — Erros Comuns em Automações Low-Code

Procedimentos padronizados para diagnóstico e correção das falhas mais frequentes. Antes de qualquer ação corretiva em produção, registre o incidente e obtenha validação do responsável pela automação.

## RB-01 — HTTP 401 / 403 (credencial inválida ou expirada)
**Sintomas:** nó HTTP Request ou nó de integração falha com "Unauthorized", "Forbidden", "invalid_grant" ou "token expired".
**Causas prováveis:** token OAuth2 expirado; chave de API revogada ou rotacionada; permissões (escopos) alteradas no sistema de origem; certificado digital vencido.
**Diagnóstico:**
1. Verifique no painel de credenciais do n8n a data da última atualização.
2. Teste a credencial com uma chamada simples (ex.: endpoint `/me` ou `/ping`).
3. Confirme no sistema de origem se o usuário de integração continua ativo.
**Correção:** reconectar a credencial OAuth2 ou gerar nova chave; atualizar somente no gerenciador de credenciais do n8n (nunca em nós Code ou variáveis em texto puro). Reprocessar execuções com falha após a correção.
**Prevenção:** calendário de expiração de credenciais; alerta 15 dias antes do vencimento.

## RB-02 — HTTP 429 (limite de requisições excedido)
**Sintomas:** "Too Many Requests", "rate limit exceeded".
**Causas prováveis:** processamento em lote sem pausa; várias execuções simultâneas da mesma automação; reprocessamento em massa.
**Correção:**
1. Ativar "Retry On Fail" no nó com espera de 5 a 10 segundos e no máximo 3 tentativas.
2. Usar o nó "Loop Over Items" com lotes pequenos e um nó "Wait" entre lotes.
3. Respeitar o cabeçalho `Retry-After` quando a API o informar.
**Referência:** a API Shopify (AUT-05) aceita 2 requisições/segundo; a ReceitaWS (AUT-01) aceita 3 requisições/minuto.

## RB-03 — Timeout / API indisponível (HTTP 500, 502, 503, 504)
**Sintomas:** "ETIMEDOUT", "ECONNRESET", "Bad Gateway", "Service Unavailable".
**Causas prováveis:** instabilidade do serviço externo; janela de manutenção; payload muito grande.
**Correção:** verificar a página de status do fornecedor; configurar timeout do nó HTTP para 30 s; habilitar retentativas com backoff; se a indisponibilidade passar de 30 minutos, comunicar a área responsável e acionar o processo de contingência manual.
**Observação:** a API de NFS-e da prefeitura (AUT-02) é instável entre 18h e 20h. Falhas nesse horário devem ser reprocessadas após as 20h antes de escalar.

## RB-04 — Webhook não recebe eventos
**Sintomas:** nenhuma execução registrada apesar de eventos na origem.
**Causas prováveis:** workflow desativado; URL de teste (`/webhook-test/`) usada em produção no lugar da URL de produção (`/webhook/`); assinatura do webhook expirada na origem; mudança de domínio.
**Correção:** confirmar que o workflow está ativo; conferir a URL cadastrada no sistema de origem; reenviar um evento de teste; verificar logs de entrega do sistema de origem.

## RB-05 — Dados inválidos ou JSON malformado
**Sintomas:** "Unexpected token", "Cannot read properties of undefined", campos obrigatórios vazios, erro de validação na API de destino (HTTP 400/422).
**Causas prováveis:** mudança de layout na origem; campo opcional que passou a vir nulo; caracteres especiais não tratados.
**Correção:** adicionar validação de esquema (nó IF ou Code) antes da integração; tratar valores nulos com valores padrão; registrar o item rejeitado em uma tabela de quarentena em vez de interromper todo o lote.

## RB-06 — Execuções duplicadas
**Sintomas:** o mesmo cliente recebe duas cobranças ou dois e-mails; registros duplicados no ERP.
**Causas prováveis:** sistema de origem reenviando o webhook por não receber resposta HTTP 200 a tempo; reprocessamento manual sem checagem.
**Correção:** implementar chave de idempotência (ex.: ID da fatura + data) consultada antes da ação; responder ao webhook imediatamente ("Respond to Webhook") e processar depois.
**Regra:** em automações financeiras (AUT-02, AUT-04, AUT-07), qualquer reprocessamento exige aprovação humana do responsável.

## RB-07 — Falta de memória / execução muito longa
**Sintomas:** "JavaScript heap out of memory", execução cancelada, instância lenta.
**Causas prováveis:** carregamento de arquivos grandes em memória; milhares de itens em um único nó.
**Correção:** paginar consultas; dividir em sub-workflows ("Execute Workflow"); não armazenar binários grandes nos dados da execução; ajustar retenção de execuções.

## RB-08 — Falha de conexão com banco de dados
**Sintomas:** "connection refused", "too many clients", "password authentication failed".
**Causas prováveis:** limite de conexões do pooler; senha rotacionada; IP não liberado.
**Correção:** usar o pooler de conexões do Supabase (modo sessão, porta 5432); revisar a quantidade de execuções simultâneas; atualizar a credencial no n8n.

## RB-09 — Respostas incorretas de IA (alucinação)
**Sintomas:** o assistente de IA responde com informação não presente nas fontes; classificação de intenção errada no atendimento (AUT-03).
**Correção:** reduzir temperatura do modelo; exigir citação de fontes; aplicar RAG com base atualizada; encaminhar para humano quando a confiança for baixa.
