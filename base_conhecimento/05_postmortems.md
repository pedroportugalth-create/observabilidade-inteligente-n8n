# Post-mortems de Incidentes Relevantes

## PM-01 — Cobranças duplicadas (INC-2026-0007)
- **Data:** 14/08/2026 — **Severidade:** P1 — **Automação:** AUT-07 Cobrança Automática
- **Impacto:** 312 clientes receberam dois lembretes de cobrança e 41 boletos foram gerados em duplicidade no Asaas.
- **Linha do tempo:** às 09h02 o workflow falhou por timeout no Asaas; às 09h20 um operador reprocessou manualmente todas as execuções; parte das cobranças já havia sido criada antes do timeout.
- **Causa raiz:** ausência de chave de idempotência e reprocessamento manual sem verificação.
- **Correção:** cancelamento dos boletos duplicados e comunicação aos clientes.
- **Ações preventivas:** consulta ao Asaas por `externalReference` antes de criar a cobrança; reprocessamento de automações financeiras passa a exigir aprovação humana.

## PM-02 — Notas fiscais não emitidas por certificado vencido (INC-2026-0003)
- **Data:** 02/06/2026 — **Severidade:** P1 — **Automação:** AUT-02 Emissão de Notas Fiscais
- **Impacto:** 4 horas sem emissão de NFS-e; 87 notas emitidas com atraso.
- **Causa raiz:** certificado digital A1 expirou; a API da prefeitura retornava HTTP 403 com a mensagem "certificado inválido".
- **Correção:** instalação do novo certificado e reprocessamento das execuções com falha.
- **Ações preventivas:** alerta automático 30 dias antes do vencimento do certificado; inclusão do erro 403 da prefeitura no runbook RB-01.

## PM-03 — Estoque divergente após limite de API (INC-2026-0011)
- **Data:** 25/09/2026 — **Severidade:** P2 — **Automação:** AUT-05 Sincronização de Estoque
- **Impacto:** 23 produtos vendidos sem saldo durante campanha promocional.
- **Causa raiz:** aumento do volume de produtos fez o workflow exceder o limite de 2 requisições/segundo da Shopify; respostas HTTP 429 eram ignoradas porque o nó estava com "Continue On Fail" sem tratamento.
- **Correção:** processamento em lotes de 20 itens com pausa de 12 s e retentativa com backoff.
- **Ações preventivas:** saída de erro tratada com registro em log; alerta quando mais de 5% dos itens falharem.

## PM-04 — Atendimento WhatsApp sem respostas (INC-2026-0014)
- **Data:** 30/10/2026 — **Severidade:** P2 — **Automação:** AUT-03 Atendimento WhatsApp com IA
- **Impacto:** 1h40 sem respostas automáticas; mensagens acumuladas no Chatwoot.
- **Causa raiz:** cota mensal da chave OpenAI atingida (HTTP 429 "insufficient_quota").
- **Correção:** aumento do limite de gastos e transbordo temporário para atendentes humanos.
- **Ações preventivas:** alerta de consumo em 80% da cota; rota de contingência que envia a mensagem direto para humano quando a IA falhar.
