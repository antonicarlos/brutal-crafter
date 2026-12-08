---
slug: "{{YYYYMMDD-slug}}"
created_at: "{{YYYY-MM-DD}}"
mode: "{{short|deep}}"
jira_source: "{{PROJ-123 ou none}}"
---

# Plano Arquitetural: {{Título da Demanda}}

## 🎯 1. Problema Real
{{Dor real e causa-raiz. Premissas falsas descartadas de frente.}}

## 💡 2. Solução Recomendada
{{Design mais simples, profundo (APOSD) e estável (Never Break Userspace) que resolve a dor hoje.}}

## ⚠️ 3. Riscos e Armadilhas
- **{{Risco 1}}:** {{Impacto concreto em produção}} — *Mitigação:* {{ação técnica}}

## 🚀 4. Melhorias e Evolução
- {{Observabilidade, métricas, evolução futura adiada conscientemente por YAGNI}}

---

## Fronteiras de Escopo (Bounded Context)

| ✅ IN SCOPE (Entra nesta entrega) | ❌ OUT OF SCOPE (Explicitamente fora) |
| :--- | :--- |
| {{Item dentro do escopo}} | {{Item fora do escopo + motivo}} |

## Mini-ADR (Decisão & Alternativas Descartadas)
- **Decisão Adotada:** {{Escolha técnica e justificativa}}
- **Alternativas Descartadas (Filtro YAGNI):**
  - *{{Alternativa A}}:* descartada porque {{custo/complexidade desproporcional ao problema atual}}.

---

<!-- INCLUIR SEÇÃO ABAIXO APENAS NO MODO -d (DEEP / FORENSE) -->
## 🔬 Especificação Forense (Somente Modo `-d`)

### Diagrama Conceitual
```mermaid
sequenceDiagram
    participant Client
    participant Service
    participant DB
    Client->>Service: Request (Idempotency-Key)
    Service->>DB: Transação Atômica
    DB-->>Service: OK
    Service-->>Client: 200 OK
```

### Contratos de Interface & Schema
```text
{{Contratos JSON / C# / Go / TypeScript / SQL DDL + estratégia de rollback}}
```

### Checklist Forense dos 6 Eixos de Pontos Cegos

> Todo eixo DEVE gerar task real em `02-tasks.md` OU receber descarte explícito em 1 linha (`N/A — justificativa`).

| # | Eixo Forense | Decisão (`TASK-XX` ou `N/A — justificativa`) |
| :---: | :--- | :--- |
| 1 | **Zero-Downtime & Compatibilidade** (Expand-and-Contract, Never Break Userspace) | `{{TASK-XX ou N/A — justificativa}}` |
| 2 | **Falhas Parciais & Concorrência** (Race conditions, Locks, Outbox, Idempotência, Poison Pill/DLQ) | `{{TASK-XX ou N/A — justificativa}}` |
| 3 | **Dados Legados & Escala** (Backfill, lock em `ALTER TABLE`, índices compostos, TTL/expurgo) | `{{TASK-XX ou N/A — justificativa}}` |
| 4 | **Segurança & Isolamento** (Validação payload, auth/tenant/IDOR, mascaramento PII, rate limit) | `{{TASK-XX ou N/A — justificativa}}` |
| 5 | **Operação às 3h da Manhã** (Logs estruturados com `correlationId`, métricas, alertas, Feature Flag, Rollback) | `{{TASK-XX ou N/A — justificativa}}` |
| 6 | **Edge Cases Silenciosos de Negócio** (UTC vs local, precisão decimal/monetária, eventos fora de ordem, cancelamento no meio do fluxo) | `{{TASK-XX ou N/A — justificativa}}` |
