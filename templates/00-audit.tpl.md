---
slug: "{{YYYYMMDD-slug}}"
created_at: "{{YYYY-MM-DD}}"
mode: "{{short|deep}}"
scope: "{{full|diff|path/to/dir}}"
---

# Auditoria de Codebase: {{Título do Escopo}}

> **Escopo inspecionado:** `{{escopo}}` | **Método de ingestão:** `{{git diff / busca nativa / repomix local}}`

## 🎯 1. Problema Real
{{Diagnóstico direto da saúde arquitetural e causas-raiz estruturais observadas no código real.}}

## 💡 2. Solução Recomendada
{{Direção pragmática de saneamento com menor blast radius e zero over-engineering.}}

## ⚠️ 3. Riscos e Armadilhas (Proof-of-Failure)

> Todo achado abaixo exige `arquivo:linha`, trecho/evidência real e mecanismo concreto de falha em produção.

| ID | Sev | Localização (`arquivo:linha`) | Mecanismo Concreto de Falha | Correção Direta |
| :--- | :---: | :--- | :--- | :--- |
| `AUD-01` | `P0` | `path/arquivo.ext:42` | {{Como derruba/corrompe produção}} | {{Ação cirúrgica}} |

### Evidências Detalhadas
#### `[AUD-01] [P0]` {{Título curto do risco}}
- **Localização:** `path/arquivo.ext:42-58`
- **Evidência:**
  ```text
  {{trecho real enxuto do código}}
  ```
- **Mecanismo de Falha:** {{Cadeia causal exata em produção}}
- **Referência Técnica:** {{Regra de engineering-rules.md ou livro .nano.md}}

## 🚀 4. Melhorias e Evolução
- {{Ação imediata executável com estimativa concreta (ex: 30 min)}}

---

<!-- INCLUIR SEÇÃO ABAIXO APENAS NO MODO -d (DEEP) -->
## 🔬 Deep Dive (Somente Modo `-d`)

### Mapa de Dependências & Pontos de Acoplamento
```mermaid
flowchart LR
    A["Modulo A"] --> B["Modulo B"]
```

### Inventário Completo Categorizado
| Categoria | Achados (`IDs`) | Severidade Máxima |
| :--- | :--- | :---: |
| Vazamento de Recursos | `AUD-01` | `P0` |
| Concorrência & Idempotência | `AUD-02` | `P1` |
| Resiliência & Timeouts | `AUD-03` | `P1` |
| Arquitetura & Fronteiras | `AUD-04` | `P2` |

### Plano de Remediação Sequenciado
1. **Onda 1 (`P0` — {{X horas}}):** {{Itens críticos de contenção imediata}}
2. **Onda 2 (`P1` — {{X horas}}):** {{Resiliência e concorrência}}
3. **Onda 3 (`P2/P3` — {{X horas}}):** {{Desacoplamento e higiene}}
