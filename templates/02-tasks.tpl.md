---
slug: "{{YYYYMMDD-slug}}"
created_at: "{{YYYY-MM-DD}}"
mode: "{{short|deep}}"
plan_ref: "01-plan.md"
jira_source: "{{PROJ-123 ou none}}"
jira_project: "{{PROJ ou none}}"
progress: "0/0"
---

# Tarefas Atômicas: {{Título da Demanda}}

> **Contrato de Estado:** `- [ ]` Pendente | `- [x]` Concluída e validada com build + testes reais | `- [!]` Bloqueada / Falhou (`Localização | Causa-Raiz | Correção/Tentativas`)

---

## Fase 1 — {{Nome da Fase (máximo 5 tasks por fase)}}

### - [ ] [TASK-01] [JIRA: PENDENTE] {{Título Claro e Executável}}
- **⏱️ Estimativa:** {{ex: 45 min}}
- **🎯 Problema que Resolve:** {{Dor técnica específica resolvida por esta task}}
- **🧩 Detalhamento Técnico Profundo:** {{Tipos, assinaturas, padrões, bibliotecas, tratamento de erro/timeout/lock}}
- **🛠️ Arquivos & Alvos:**
  - `{{caminho/exato/do/arquivo.ext}}` (`{{Classe/Método/Tabela}}`)
- **✅ Critérios de Aceite e Testes (EARS):**
  - `EARS-01`: WHEN {{evento de disparo}}, o {{sistema}} SHALL {{comportamento esperado}}.
  - `EARS-02`: WHILE {{estado do sistema}}, o {{sistema}} SHALL {{comportamento contínuo}}.
  - `EARS-03`: IF {{erro, timeout ou condição anômala}}, THEN o {{sistema}} SHALL {{recuperação graciosa}}.
- **🌐 E2E:** `{{Obrigatório — motivo | N/A — justificativa}}`
- **📜 Contrato / Schema:** `{{N/A | OpenAPI/GraphQL/Proto/DTO/Evento — compatível ou Expand-and-Contract}}`
- **🔗 Dependências:** {{Nenhuma | Depende de TASK-XX | Desbloqueia TASK-YY}}
- **🧪 Comando de Validação:** `{{comando exato de build/teste para esta task}}`

---

<!-- INCLUIR FASES ADICIONAIS NO MODO -d (ATÉ 5 TASKS POR FASE) -->
<!-- INCLUIR SEÇÃO ABAIXO APENAS NO MODO -s QUANDO A DEMANDA EXCEDER 5 TASKS -->
## Wave 2 — Backlog (Fora do corte `-s`)

> As entregas abaixo foram fatiadas para manter Wave 1 executável sem paralisia. Responda `-d` para expandir em tarefas completas com análise forense.

- {{Item futuro 1 — estimativa aproximada}}
- {{Item futuro 2 — estimativa aproximada}}
