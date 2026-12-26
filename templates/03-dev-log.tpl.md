---
slug: "{{YYYYMMDD-slug}}"
updated_at: "{{YYYY-MM-DD}}"
mode: "{{human|auto}}"
verdict: "{{EM_ANDAMENTO|FINALIZADO|BLOQUEADO_PARCIAL}}"
---

# Log de Execução & Auditoria DoD: {{Título da Demanda}}

## 1. Registro de Execução por Task

### `[TASK-01]` {{Título da Task}}
- **Status:** `PASS` / `FAIL` (`Tentativa 1/3`)
- **Arquivos Alterados:** `{{lista de arquivos}}`
- **Migrations / Rollback:** `{{N/A | path/migration.sql + path/rollback.sql}}`
- **Build & Testes Executados:**
  ```text
  $ {{comando real executado}}
  {{resumo fiel da saída real do terminal — proibido simular}}
  ```
- **Commit (`--allow-git`):** `{{hash + mensagem | não aplicado (modo seguro)}}`
- **Erro em Linha Única (se falhou):** `{{Localização | Causa-Raiz | Correção/Tentativas}}`

---

## 2. Auditoria Independente de Finalização (DoD)

### Higiene do Diff (`git diff --stat`)
```text
{{saída real de git diff --stat}}
```
- **Debug logs residuais:** `0`
- **Resource leaks verificados:** `0`
- **Quebra de userspace / contratos:** `0`
- **`.docs/brutal-crafter/`, `jira.local.json` e `.env` fora do stage:** `PASS`

### Matriz de Rastreabilidade (Definition of Done)

| Origem (Card / Plano) | Critério EARS | Unit / Int | E2E | Contrato | Resultado |
| :--- | :--- | :--- | :---: | :---: | :---: |
| `TASK-01 / 01-plan.md` | `EARS-01` | `{{NomeRealDoTeste}}` | `{{PASS | N/A (motivo)}}` | `{{OK | N/A}}` | `PASS` |

### Visibilidade & Operação (Observabilidade)

| Item | Status (`OK` \| `N/A — justificativa`) | Evidência |
| :--- | :---: | :--- |
| Logs estruturados (zero `console.log`/`print`) | `{{OK \| N/A — motivo}}` | `{{arquivo/campo}}` |
| Zero PII / segredos em logs | `{{OK \| N/A — motivo}}` | `{{allowlist}}` |
| Métricas RED & cardinalidade controlada | `{{OK \| N/A — motivo}}` | `{{métrica/labels}}` |
| Propagação `traceparent` / `correlation_id` | `{{OK \| N/A — motivo}}` | `{{header/fila}}` |
| Healthchecks (`/health/live` vs `/health/ready`) | `{{OK \| N/A — motivo}}` | `{{endpoint}}` |
| Smoke query / telemetria `events.jsonl` | `{{OK \| N/A — motivo}}` | `{{events.jsonl}}` |

### Checklist de Release / Pós-Deploy / Rollback
- **Estratégia de Rollout / Feature Flag:** `{{direto | flag X | canário}}`
- **Métricas dos primeiros 15 min:** `{{error rate, p95/p99, saturação}}`
- **Comando exato de Smoke Check:** `{{comando real}}`
- **Comando exato de Rollback (código + migration):** `{{comando real}}`

---

## 3. Veredito Binário

**Status Final:** `✅ FINALIZADO` *(ou `⚠️ BLOQUEADO / PARCIAL`)*

> *(Se `⚠️ BLOQUEADO / PARCIAL`, listar exatamente o que falhou, o bloqueio em linha única ou o que permaneceu em Wave 2.)*

---

## 4. Resumo Pronto para Pull Request / Jira (`--allow-jira`)

```markdown
## O que foi feito
- {{Resumo objetivo das mudanças validadas}}

## Evidências de Validação
- Build: PASS (`{{comando}}`)
- Testes Unit/Int: PASS (`{{X/X testes verdes cobrindo EARS-01..EARS-NN}}`)
- E2E: `{{PASS (comando) | N/A (justificativa)}}`
- Contrato / Schema: `{{OK (compatível / Expand-and-Contract) | N/A}}`

## Riscos / Rollback
- {{Estratégia de rollback ou N/A}}
```
