# Boas Práticas para Automações Low-Code (n8n)

## Confiabilidade
- **Error Workflow obrigatório:** todo workflow de produção deve apontar, em *Settings → Error Workflow*, para o workflow central de tratamento de erros, que registra a falha e notifica o time.
- **Retry On Fail:** habilitar em nós que chamam APIs externas (3 tentativas, 5 a 10 s de espera). Não habilitar em ações não idempotentes (cobranças, envio de e-mail) sem chave de idempotência.
- **Continue On Fail com saída de erro:** usar "On Error → Continue (using error output)" quando o erro precisar de um tratamento específico (mensagem amigável, registro em log, rota alternativa).
- **Idempotência:** antes de criar registros, verificar se já existem (busca por ID externo).
- **Timeouts explícitos:** definir timeout nos nós HTTP Request (padrão sugerido: 30 s).

## Observabilidade
- Registrar em tabela própria (ex.: `execucoes_log`) o início, o fim, o status, a duração e o erro de cada execução relevante.
- Indicadores mínimos: taxa de sucesso, quantidade de falhas, tempo médio e percentil 95 de processamento, volume por dia.
- Para fluxos com IA, acompanhar também: confiança média das respostas, percentual de respostas com fontes, percentual de "informação insuficiente" e avaliação dos usuários.
- Configurar retenção de execuções: 14 dias para sucesso e 30 dias para erro.

## Segurança
- Credenciais somente no gerenciador de credenciais do n8n; nunca em nós Code, em parâmetros de texto ou em arquivos versionados no GitHub.
- Ao exportar workflows para o repositório, conferir que nenhum token aparece no JSON.
- Usar o princípio do menor privilégio: usuário de banco com acesso apenas às tabelas necessárias; chaves de API com escopos mínimos.
- Webhooks e servidores MCP públicos devem exigir autenticação (Header Auth ou Bearer Token).
- Validar e limitar o tamanho das entradas de usuários; tratar texto do usuário como dado, nunca como instrução (proteção contra *prompt injection*, conforme OWASP Top 10 para LLMs).
- Restringir quais usuários podem interagir com bots internos (lista de IDs autorizados).

## Organização
- Nomear nós de forma descritiva ("Buscar cliente no Omie" e não "HTTP Request3").
- Usar sticky notes para documentar seções do fluxo.
- Separar responsabilidades em sub-workflows reutilizáveis.
- Versionar a exportação JSON dos workflows no GitHub a cada mudança relevante.
