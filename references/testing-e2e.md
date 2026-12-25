# Guia Adaptativo de Testes E2E & Checagem de Contrato

Carregado **sob demanda** quando `--e2e` for informado ou quando a task contiver `E2E: obrigatório`.

---

## 1. Matriz de Obrigatoriedade

| Cenário da Task | E2E | Justificativa |
| :--- | :---: | :--- |
| Rota HTTP/gRPC pública ou endpoint crítico | **Obrigatório** | Valida serialização, middlewares, status code e persistência real. |
| Autenticação / Autorização / Tenant / IDOR | **Obrigatório** | Mocks mascaram falhas de filtro e token. |
| Pagamento, saldo ou transição financeira | **Obrigatório** | Exige validação ponta a ponta e idempotência. |
| Integração externa (fila, webhook, broker, API) | **Obrigatório** | Garante retry, timeout e contrato real (ou sandbox/Testcontainers). |
| Migration em fluxo principal | **Obrigatório** | Confirma compatibilidade do schema novo com o fluxo vivo. |
| Utilitário puro, DTO interno, refactor interno, log/métrica | `N/A — justificativa` | Coberto por testes unitários/integração sem ganho em E2E. |

---

## 2. Pre-Flight de Ambiente (Anti-Falso-Positivo no Circuit Breaker)

Antes de executar E2E — e **antes** de contabilizar falha de código nas 3 tentativas do Circuit Breaker — valide:

1. **Serviço no ar:** processo/container rodando e respondendo healthcheck (`HTTP 200` / ready probe).
2. **Portas livres:** sem colisão de porta com instância órfã.
3. **Banco pronto:** schema migrado localmente e seed de teste isolado.
4. **Cleanup garantido:** teardown remove dados/registros criados pelo teste.

> **Regra do Circuit Breaker:** Se qualquer item acima falhar, **NÃO** reescreva código nem gaste tentativa `1/3`..`3/3`. Pause imediatamente marcando a task como `- [!]` com prefixo:
> `> Bloqueio: INFRA | <item que falhou e saída real> | <ação para subir/corrigir ambiente>`

---

## 3. Playbooks por Stack

### Backend / API
- Disparar requisição HTTP/gRPC real contra ambiente local ou container efêmero (Testcontainers / docker-compose / Playwright API / Newman).
- Verificar **idempotência**: reenviar o mesmo payload/chave deve retornar resultado consistente sem duplicar registro ou cobrança.
- Verificar **cenário de erro real**: timeout, payload inválido (`400`/`422`), recurso inexistente (`404`) e conflito de concorrência (`409`).

### Frontend / UI
- Cobrir apenas a **jornada crítica** da task (ex: login → ação principal → confirmação persistida após reload).
- Validar os 3 estados obrigatórios: **loading**, **empty** e **error**.
- Checagem básica de **acessibilidade (a11y)**: botões/inputs com `role` e `label` acessíveis.

---

## 4. Detecção Automática de Runner E2E

Ao rodar `/bc-dev` sem `--e2e`, se a task estiver marcada como `E2E: obrigatório`, procure sinais no repositório antes de pedir ao usuário:
- Scripts em `package.json`: `test:e2e`, `e2e`, `playwright`, `cypress`.
- Arquivos de config: `playwright.config.*`, `cypress.config.*`, `newman`, `docker-compose*.test.*`.
- Suites de integração/E2E: `tests/e2e`, `e2e/`, `*.e2e.*`, `Testcontainers`.

Se **não** houver runner disponível no repo, registre explicitamente na Matriz DoD como `N/A (sem runner E2E no repo)` em vez de simular execução.

---

## 5. Checagem de Contrato & Schema (*Never Break Userspace*)

Ao alterar qualquer contrato público (`OpenAPI/Swagger`, `GraphQL`, `.proto`, DTOs de API ou eventos de mensageria):
- **Quebra incompatível (bloqueia `✅ FINALIZADO`):** campo removido, mudança de tipo, novo campo obrigatório sem default, alteração semântica de status code/enum.
- **Solução obrigatória:** versionar o contrato (`v2`) ou aplicar **Expand-and-Contract** (adicionar opcional → migrar consumidores → remover em release futura).
