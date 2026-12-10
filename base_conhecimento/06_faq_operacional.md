# FAQ Operacional — Equipe de Automação

**Como sei se uma automação está funcionando?**
Consulte o status das automações (tabela `automacoes`) e a lista de execuções do n8n. Taxa de erro acima de 5% nos últimos 7 dias indica atenção; acima de 15%, abrir incidente.

**Posso reprocessar uma execução com falha?**
Sim, para automações não financeiras, após corrigir a causa. Para AUT-02, AUT-04 e AUT-07, somente com aprovação do responsável (Rafael Duarte) e verificando duplicidade.

**Onde fica a lista de responsáveis?**
No Catálogo de Automações. Em ausência do responsável, acionar a Coordenação de Tecnologia.

**O que fazer quando a IA do atendimento (AUT-03) responde errado?**
Registrar exemplo da conversa, verificar se a base de conhecimento do atendimento está atualizada e, se o problema for recorrente, abrir incidente P3.

**Como atualizar uma credencial expirada?**
Em n8n → Credentials, editar a credencial e reconectar. Nunca colar tokens em nós Code. Depois, executar um teste e reprocessar as falhas (ver RB-01).

**Qual o horário de janela de manutenção?**
Domingos, das 22h às 02h. Alterações em produção fora dessa janela precisam de aprovação da Coordenação de Tecnologia, exceto correções de P1/P2.

**O relatório de BI não atualizou. O que verificar?**
1) Se o workflow AUT-06 executou às 06h; 2) se a carga no BigQuery terminou; 3) se o Service Principal do Power BI tem permissão no workspace; 4) se houve erro 401 na API do Power BI (segredo do Service Principal expira a cada 12 meses).

**Quem pode usar o Assistente de Monitoramento no Telegram?**
Apenas membros da equipe de Operações e responsáveis cadastrados na lista de usuários autorizados do bot.

**O assistente pode executar correções sozinho?**
Não. Ele consulta fontes, classifica, resume e recomenda. Qualquer ação (como registrar um incidente) só é executada após aprovação humana pelo Telegram.
