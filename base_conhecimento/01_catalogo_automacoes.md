# Catálogo de Automações — NovaOps Tecnologia

Documento de referência com as automações low-code em produção, seus responsáveis, dependências e acordos de nível de serviço (SLA). Atualizado pela equipe de Operações.

## AUT-01 — Onboarding de Clientes
- **Plataforma:** n8n (workflow `onboarding-clientes`)
- **Fluxo:** HubSpot (novo negócio ganho) → validação de CNPJ na API ReceitaWS → criação do cliente no ERP Omie → e-mail de boas-vindas.
- **Responsável:** Equipe Comercial Ops (Larissa Monteiro)
- **Criticidade:** Alta — atrasos impedem o faturamento do cliente.
- **Frequência:** gatilho por webhook do HubSpot.
- **SLA de correção:** 4 horas úteis.
- **Dependências:** credencial OAuth2 do HubSpot (expira a cada 6 meses), chave de API do Omie, limite de 3 requisições/minuto na ReceitaWS.

## AUT-02 — Emissão de Notas Fiscais
- **Plataforma:** n8n (workflow `emissao-nfse`)
- **Fluxo:** pedido faturado no Omie → montagem do XML → envio à API de NFS-e da prefeitura → armazenamento do PDF no Google Drive.
- **Responsável:** Equipe Financeira (Rafael Duarte)
- **Criticidade:** Crítica — falhas geram multa e atraso de recebimento.
- **Frequência:** a cada 15 minutos (agendamento).
- **SLA de correção:** 2 horas.
- **Dependências:** certificado digital A1 (validade anual), API da prefeitura (instável entre 18h e 20h).

## AUT-03 — Atendimento WhatsApp com IA
- **Plataforma:** n8n + OpenAI + WhatsApp Business Cloud API
- **Fluxo:** mensagem do cliente → classificação de intenção por IA → resposta automática ou transbordo para atendente humano no Chatwoot.
- **Responsável:** Equipe de Atendimento (Bianca Freitas)
- **Criticidade:** Alta — canal principal de suporte.
- **Frequência:** tempo real (webhook).
- **SLA de correção:** 1 hora.
- **Dependências:** token permanente do WhatsApp Business, chave OpenAI, Chatwoot self-hosted.

## AUT-04 — Conciliação Bancária
- **Plataforma:** Power Automate
- **Fluxo:** download do extrato OFX via API do banco → cruzamento com contas a receber do Omie → relatório de divergências por e-mail.
- **Responsável:** Equipe Financeira (Rafael Duarte)
- **Criticidade:** Média.
- **Frequência:** diária, às 07h.
- **SLA de correção:** 1 dia útil.

## AUT-05 — Sincronização de Estoque
- **Plataforma:** n8n (workflow `sync-estoque`)
- **Fluxo:** Shopify ↔ ERP Omie, atualização de saldo de produtos.
- **Responsável:** Equipe de E-commerce (Thiago Ramos)
- **Criticidade:** Alta — estoque divergente gera venda de produto indisponível.
- **Frequência:** a cada 10 minutos.
- **SLA de correção:** 2 horas.
- **Dependências:** API Shopify (limite de 2 requisições/segundo, retorna HTTP 429 ao exceder).

## AUT-06 — Relatórios Diários de BI
- **Plataforma:** n8n → BigQuery → Power BI
- **Fluxo:** extração de dados do Omie e HubSpot → carga no BigQuery → atualização do dataset do Power BI via API.
- **Responsável:** Equipe de Dados (Pedro Portugal)
- **Criticidade:** Média.
- **Frequência:** diária, às 06h.
- **SLA de correção:** antes das 09h do mesmo dia.
- **Dependências:** conta de serviço do Google Cloud, Service Principal do Power BI.

## AUT-07 — Cobrança Automática
- **Plataforma:** n8n + API Asaas
- **Fluxo:** faturas vencidas → geração de boleto/Pix no Asaas → lembrete por WhatsApp e e-mail.
- **Responsável:** Equipe Financeira (Rafael Duarte)
- **Criticidade:** Alta.
- **Frequência:** diária, às 09h.
- **SLA de correção:** 4 horas.
- **Regra importante:** nunca reenviar cobrança sem verificar idempotência (ver runbook, seção "Execuções duplicadas").

## AUT-08 — Abertura de Chamados
- **Plataforma:** Make (antigo Integromat) + Jira Service Management
- **Fluxo:** formulário interno → criação de chamado no Jira → notificação no Slack.
- **Responsável:** Equipe de TI Interna (Marcos Lima)
- **Criticidade:** Baixa.
- **SLA de correção:** 1 dia útil.
