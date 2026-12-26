# Workflow `/bc-craft` — Planejamento Arquitetural + Decomposição em Tasks

Carregado **sob demanda** no `/bc-craft [-s | -d] [-j] [--from-audit P0,P1] [--status] <demanda | PROJ-123>` e invocado pela Etapa 3 de `workflows/bc-dev-auto.md`.

**Dependências sob demanda (carregar somente após validar argumentos):**
- Se chamado sem argumentos: interrompa no seletor de 2 linhas de `[SKILL_DIR]/SKILL.md` sem carregar arquivos extras.
- Se `--status`: execute apenas a Seção 1 sem carregar `references/` ou `templates/`.
- Ler `[SKILL_DIR]/references/engineering-rules.md` e `[SKILL_DIR]/references/books-routing.md` (carregar 1–2 `.nano.md` pertinentes).
- Ler `[SKILL_DIR]/references/testing-e2e.md` **somente** se a demanda tocar fronteira crítica (rota pública, auth, pagamento, integração externa ou migration principal).
- Ler `[SKILL_DIR]/integrations/trackers/jira-mcp.md` (ou provedor `-t`) **somente** se houver `-j`, `-t` ou chave Jira (`PROJ-123`).
- Usar `[SKILL_DIR]/templates/01-plan.tpl.md` e `[SKILL_DIR]/templates/02-tasks.tpl.md`.

---

## 1. Atalho `--status` (Painel de Progresso)

Quando invocado com `/bc-craft --status`:
1. Leia `[WORKSPACE_DIR]/.active`. Se não existir, liste os diretórios `YYYYMMDD-*` encontrados em `[WORKSPACE_DIR]/`.
2. Carregue `02-tasks.md` do workspace ativo e exiba:
   - Slug ativo, `jira_source` (se houver) e progresso real (`X/Y`).
   - Tabela compacta agrupada por Fase com ID, Jira Key (ou `PENDENTE`), Título e Estado (`[x]`, `[ ]`, `[!]`).
   - Se houver task `[!]`, exiba o erro em linha única registrado.
   - Se `events.jsonl` existir no workspace ativo, exiba resumo compacto (tempo total, falhas por task e último bloqueio). Se não existir, ignore silenciosamente.
3. Encerre com bloco ```bash``` Zero-Placeholder pronto para retomar a próxima task `[!]` ou `[ ]` (Modo Pessoa e `/bc-dev --auto --resume`).

---

## 2. Sequência Obrigatória de Execução (7 Etapas)

Execute estritamente nesta ordem — **nunca** salve resumos mutilados em disco:

1. **Intake Jira ou Auditoria (`--from-audit` Condicional):**
   - Se a entrada contiver chave de card Jira (ex: `PROJ-123`), carregue `[SKILL_DIR]/integrations/trackers/jira-mcp.md` (ou provedor informado via `-t`) e leia título, descrição, comentários recentes, critérios de aceite e subtasks antes de planejar.
   - Se `--from-audit <severidades>` (ex: `P0,P1`) estiver presente, leia `00-audit.md` do workspace `.active` e transforme **apenas** os achados das severidades informadas em escopo de `01-plan.md` e tasks EARS em `02-tasks.md` (sem copiar/colar manualmente).
2. **Planejamento Arquitetural:**
   - Estruture nos **4 Pilares obrigatórios**: `🎯 1. Problema Real`, `💡 2. Solução Recomendada`, `⚠️ 3. Riscos e Armadilhas`, `🚀 4. Melhorias e Evolução`.
   - Defina tabela explícita `✅ IN SCOPE` vs `❌ OUT OF SCOPE` (Bounded Context).
   - Inclua **Mini-ADR** documentando a decisão adotada e as alternativas descartadas pelo filtro YAGNI.
3. **Persistência do Plano (`01-plan.md`):**
   - Crie `[WORKSPACE_DIR]/YYYYMMDD-<slug>/` (slug curto em kebab-case).
   - Atualize `[WORKSPACE_DIR]/.active` contendo **apenas** `YYYYMMDD-<slug>` e, se em repositório Git, registre o mapeamento branch sanitizada → slug em `[WORKSPACE_DIR]/.active-branches.json` (fallback silencioso para `.active` em workspaces v3.x).
   - Com `--promote-docs` explícito ao concluir entrega: promova o Mini-ADR relevante para `docs/adr/YYYYMMDD-<slug>.md` e *gotchas* reais para `AGENTS.md` / `CONVENTIONS.md`. Sem a flag, nada é escrito fora de `[WORKSPACE_DIR]/`.
   - Grave **`01-plan.md` completo** seguindo `[SKILL_DIR]/templates/01-plan.tpl.md`.
4. **Decomposição em Tarefas Atômicas:**
   - Ancore cada task no `01-plan.md` e no código real do repositório (verifique caminhos existentes antes de nomear arquivos).
   - Toda task DEVE conter:
     - ID sequencial + tag Jira (`### - [ ] [TASK-01] [JIRA: PENDENTE] Título Claro`)
     - Estimativa concreta (`30 min`, `2 horas`, nunca termos vagos)
     - Problema que resolve
     - Detalhamento técnico profundo (tipos, assinaturas, padrões, locks, timeouts)
     - Arquivos & Alvos exatos
     - Critérios **EARS** numerados (`EARS-01`, `EARS-02`... cobrindo `WHEN`, `WHILE`, `IF...THEN`)
     - Marcação **`E2E`** (`Obrigatório — motivo` para fronteiras críticas ou `N/A — justificativa`) e **`Contrato / Schema`** (`N/A` ou compatibilidade/Expand-and-Contract)
     - Dependências (`Nenhuma` ou `Depende de TASK-XX`)
     - Comando exato de validação/teste no terminal
5. **Persistência das Tarefas (`02-tasks.md`):**
   - Grave **`02-tasks.md` completo** seguindo `[SKILL_DIR]/templates/02-tasks.tpl.md` com YAML frontmatter (`slug`, `created_at`, `mode`, `plan_ref`, `jira_source`, `jira_project`, `progress`) e tag `[JIRA: PENDENTE]` nas tasks novas.
6. **Sync Jira Idempotente (Condicional `-j`):**
   - Se `-j` ou `-t <jira|github|linear|gitlab>` estiver presente (`-j` é alias de `-t jira`), execute o provedor correspondente em `[SKILL_DIR]/integrations/trackers/` (criação card a card com checkpoint incremental em `02-tasks.md`).
   - Se `/bc-craft -j` for chamado **sem** nova demanda, sincronize diretamente o `02-tasks.md` do workspace `.active`.
7. **Apresentação Sequencial em Tela (3 Blocos):**
   - **Bloco 1:** Plano Arquitetural + caminho salvo (`[WORKSPACE_DIR]/YYYYMMDD-<slug>/01-plan.md`).
   - **Bloco 2:** Tarefas organizadas por fase + caminho salvo (`[WORKSPACE_DIR]/YYYYMMDD-<slug>/02-tasks.md`).
   - **Bloco 3:** Caixa Copy-Paste Zero-Placeholder.

---

## 3. Diferenciação Real: `-s` (Short) vs `-d` (Deep Forense)

### Modo `-s` (Padrão / Anti-Paralisia)
- Plano direto nos 4 Pilares + `IN/OUT SCOPE` + Mini-ADR enxuto (leitura em menos de 1 minuto).
- **Teto rígido de 5 tasks** (Wave 1).
- Se a demanda real exigir mais de 5 tasks: fatie **Wave 1** (até 5 tasks funcionais e entregáveis), liste o restante em **`Wave 2 — Backlog`** dentro de `02-tasks.md` e **avise explicitamente** na resposta para responder `-d` caso queira o detalhamento completo.
- 1 a 2 critérios EARS essenciais por task.

### Modo `-d` (Deep / Forense — Sem Teto Artificial)
- **SEM teto artificial de 5 tasks** (gere 6, 8, 12+ tasks — exatamente o que a arquitetura exigir).
- Organize em **Fases lógicas de no máximo 5 tasks por fase** para preservar legibilidade ADHD sem amputar escopo.
- Exige: Mini-ADR completo, contratos de interface/schema (JSON/C#/Go/TypeScript/SQL + rollback), diagrama conceitual Mermaid e cobertura EARS exaustiva (`WHEN`, `WHILE`, `IF...THEN`).
- **Checklist Forense Obrigatório de 6 Eixos de Pontos Cegos** (que o `-s` pula de propósito): todo eixo DEVE ser avaliado na tabela de `01-plan.md` e **virar task real em `02-tasks.md`** OU receber **descarte explícito em 1 linha (`N/A — justificativa`)**:
  1. *Zero-Downtime & Compatibilidade* (Expand-and-Contract, Never Break Userspace).
  2. *Falhas Parciais & Concorrência* (Race conditions, Lock otimista/pessimista, Outbox Pattern, Idempotência, Poison Pill/DLQ).
  3. *Dados Legados & Escala* (Backfill de dados antigos, risco de lock em `ALTER TABLE`, índices compostos, TTL/expurgo).
  4. *Segurança & Isolamento* (Validação de payload, autorização/tenant/IDOR, mascaramento de PII em logs, rate limit).
  5. *Operação às 3h da Manhã* (Logs estruturados com `correlationId`, métricas, alertas, Feature Flag e plano real de Rollback).
  6. *Edge Cases Silenciosos de Negócio* (Timezone UTC vs local, precisão decimal/monetária, eventos fora de ordem, cancelamento no meio do fluxo).

---

## 4. Upgrade `-s` -> `-d` Sem Perda de Estado

Quando o usuário responder apenas `-d` após um `/bc-craft -s`:
1. Leia o `.active` atual, carregando `01-plan.md` e `02-tasks.md` existentes.
2. Evolua `01-plan.md` para `mode: "deep"` adicionando contratos, diagrama Mermaid e o Checklist Forense dos 6 Eixos.
3. Evolua `02-tasks.md` para `mode: "deep"` (promovendo itens de Wave 2 e novos achados dos 6 Eixos em Fases de até 5 tasks) **preservando intactas**:
   - Todas as chaves Jira `[KEY-XXXX]` já geradas.
   - Todas as tasks já concluídas `- [x]` ou bloqueadas `- [!]` com seus IDs originais.
   - Atualize `progress` no frontmatter de forma coerente.

---

## 5. Rodapé Copy-Paste (Zero-Placeholder)

Encerre obrigatoriamente com bloco ```bash``` 100% hidratado:
- **Modo Pessoa (executar primeira task pendente):** `/bc-dev TASK-01` (adicione `--allow-db` se `TASK-01` envolver migration; ou `--dry` se quiser revisar antes).
- **Sincronizar Jira (se ainda não rodou `-j`):** `/bc-craft -j`.
- **Alternar para Modo Agêntico:** `/bc-dev --auto --resume` (incluindo `--allow-git` / `--allow-db` se apropriado).
