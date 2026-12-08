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

| Origem (Card / Plano) | Critério EARS | Teste Executado | Resultado |
| :--- | :--- | :--- | :---: |
| `TASK-01 / 01-plan.md` | `EARS-01` | `{{NomeRealDoTeste}}` | `PASS` |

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
- Testes: PASS (`{{X/X testes verdes cobrindo EARS-01..EARS-NN}}`)

## Riscos / Rollback
- {{Estratégia de rollback ou N/A}}
```
