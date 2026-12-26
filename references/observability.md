# Observabilidade em Duas Camadas (`brutal-crafter`)

Carregado **sob demanda** por `/bc-x --focus obs`, `/bc-craft -d` e `/bc-dev` (quando tocar telemetria, rotas críticas, workers ou release).

---

## Camada A — Sistema Alvo (Produção)

1. **Logs Estruturados:**
   - Formato JSON ou `key=value`; proibido `console.log`/`print`, `catch {}` vazio ou log em loop quente.
   - Campos mínimos: `timestamp` (ISO-8601 UTC), `level`, `op`, `duration_ms`, `trace_id`/`correlation_id` e identificador de domínio seguro.
2. **Zero PII nos Logs (Allowlist Estrita):**
   - Permitir apenas IDs opacos, status, códigos de erro e durações.
   - **Proibido** logar senhas, tokens, JWT, CPF/CNPJ, email em texto claro, cartão, headers `Authorization`/`Cookie` ou payload bruto de webhook.
3. **Métricas RED / Golden Signals:**
   - Instrumentar **Rate**, **Errors**, **Duration** (p95/p99) e saturação (pools/filas).
   - **Proibido** labels de alta cardinalidade (`user_id`, `request_id`, UUID livre).
4. **Tracing & Correlação:**
   - Propagar `traceparent` (W3C/OTel) ou `correlation_id` em HTTP de saída, filas, Outbox e jobs assíncronos.
5. **Healthchecks Separados:**
   - `/health/live`: leve, sem depender de banco/rede externa.
   - `/health/ready`: valida dependências críticas (DB, cache, broker) com timeout curto.

---

## Camada B — Própria `brutal-crafter` (`events.jsonl`)

- Arquivo **append-only** (gitignored) em `.docs/brutal-crafter/YYYYMMDD-<slug>/events.jsonl`.
- **9 eventos oficiais:**
  `plan_created` | `task_started` | `task_passed` | `task_failed` | `circuit_breaker_tripped` | `e2e_preflight` | `e2e_run` | `git_commit` | `dod_verdict`.
- **Formato mínimo (JSON por linha, `ts` em ISO-8601 UTC):**
  ```json
  {"ts":"2026-12-25T22:15:00Z","cmd":"bc-dev","mode":"auto","task":"TASK-02","event":"task_failed","status":"fail","attempt":2,"duration_ms":4120,"reason":"EARS-03 timeout on webhook callback"}
  ```
- No evento **`dod_verdict`**, incluir obrigatoriamente **`refs_loaded`** (lista de arquivos `references/*` efetivamente carregados) para medir o Progressive Disclosure.
- Resumo exibido em `/bc-craft --status` e no `/bc-dev` vazio (`X/Y`, tempo total, falhas por task, último bloqueio). Se `events.jsonl` ainda não existir, degradar silenciosamente sem erro.
