# Política de Severidade e Escalonamento de Incidentes

## Classificação de severidade

| Nível | Definição | Exemplos | Tempo de resposta | Tempo de resolução |
|---|---|---|---|---|
| **P1 — Crítico** | Processo crítico parado, impacto financeiro ou legal imediato, muitos clientes afetados | Emissão de notas fiscais parada (AUT-02); cobranças duplicadas (AUT-07) | 15 minutos | 2 horas |
| **P2 — Alto** | Processo importante degradado, com contorno manual possível | Atendimento WhatsApp sem IA, transbordo manual (AUT-03); estoque desatualizado (AUT-05) | 30 minutos | 4 horas |
| **P3 — Médio** | Falha parcial com impacto limitado | Relatório de BI atrasado (AUT-06); conciliação com divergência pontual (AUT-04) | 2 horas | 1 dia útil |
| **P4 — Baixo** | Dúvida, melhoria ou falha sem impacto ao cliente | Erro de formatação em e-mail interno; abertura de chamados lenta (AUT-08) | 1 dia útil | 5 dias úteis |

## Critérios auxiliares
- Falhas recorrentes (3 ou mais ocorrências da mesma causa em 7 dias) sobem um nível de severidade.
- Incidentes com exposição de dados pessoais (LGPD) são sempre P1 e devem envolver o Encarregado de Dados (DPO).
- Em caso de dúvida entre dois níveis, classifique no nível mais alto e reavalie depois.

## Escalonamento
1. **Nível 1 — Operações de Automação:** primeira análise, consulta ao runbook e ao histórico de incidentes.
2. **Nível 2 — Responsável pela automação** (ver catálogo): decide sobre correção, reprocessamento e comunicação à área.
3. **Nível 3 — Coordenação de Tecnologia:** acionada para P1 não resolvido em 1 hora ou incidentes envolvendo segurança.

## Ações que exigem validação humana
As seguintes ações nunca podem ser executadas automaticamente pelo assistente de IA ou por automações sem aprovação explícita de um responsável:
- registrar formalmente um novo incidente;
- reprocessar execuções de automações financeiras;
- desativar ou reativar workflows em produção;
- alterar credenciais;
- enviar comunicação a clientes.

## Registro de incidentes
Todo incidente deve conter: automação afetada, categoria, severidade, descrição, causa raiz (quando conhecida), solução aplicada e horários de abertura e resolução. O código segue o padrão `INC-AAAA-NNNN`.
