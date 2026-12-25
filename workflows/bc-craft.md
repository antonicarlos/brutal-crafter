# Workflow `/bc-craft` — Planejamento Arquitetural + Decomposição Atômica

> **🎙️ Voz ativa:** Mantenha o tom ácido, direto e de trincheira do `SKILL.md` do início ao fim. Corte jargão corporativo, destrua premissas podres sem anestesia e recuse macro-tasks preguiçosas.

Carregado **sob demanda** no `/bc-craft [-s | -d] [-j] [--status] <demanda | PROJ-123>` e invocado pela Etapa 3 de `workflows/bc-dev-auto.md`.

**Dependências sob demanda (carregar somente após validar argumentos):**
- Se chamado sem argumentos: interrompa no seletor de 2 linhas de `[SKILL_DIR]/SKILL.md` sem carregar arquivos extras.
- Se `--status`: execute apenas a Seção 1 sem carregar `references/` ou `templates/`.
- Se `/bc-craft -j` sem nova demanda: pule direto para a Etapa 7 (Sync Jira) usando o `.active` atual.
- Ler `[SKILL_DIR]/references/engineering-rules.md` e `[SKILL_DIR]/references/books-routing.md` (carregar 1–2 `.nano.md` pertinentes).
- Ler `[SKILL_DIR]/integrations/jira-mcp.md` **somente** se houver `-j` ou chave Jira (`PROJ-123`).
- Usar `[SKILL_DIR]/templates/01-plan.tpl.md` e `[SKILL_DIR]/templates/02-tasks.tpl.md`.

---

## 1. Atalho `--status` (Painel de Progresso)

Quando invocado com `/bc-craft --status`:
1. Leia `[WORKSPACE_DIR]/.active`. Se não existir, liste os diretórios `YYYYMMDD-*` encontrados em `[WORKSPACE_DIR]/`.
2. Carregue `02-tasks.md` do workspace ativo e exiba:
   - Slug ativo, `jira_source` (se houver) e progresso real (`X/Y`).
   - Tabela compacta agrupada por Fase com `ID | Camada | Jira Key (ou PENDENTE) | Título | Estimativa | Estado ([x]/[ ]/[!])`.
   - Se houver task `[!]`, exiba o erro em linha única registrado.
3. Encerre com bloco `bash` Zero-Placeholder pronto para retomar a próxima task `[!]` ou `[ ]` (Modo Pessoa e `/bc-dev --auto --resume`).

---

## 2. Sequência Obrigatória de Execução (8 Etapas)

Execute estritamente nesta ordem — **nunca** salve resumos mutilados em disco:

1. **Intake Jira (Condicional):** Se a entrada contiver chave de card Jira (ex: `PROJ-123`), carregue `[SKILL_DIR]/integrations/jira-mcp.md` e leia título, descrição, comentários recentes, critérios de aceite e subtasks antes de planejar.
2. **Planejamento Arquitetural:**
   - Estruture nos **4 Pilares obrigatórios**: `🎯 1. Problema Real`, `💡 2. Solução Recomendada`, `⚠️ 3. Riscos e Armadilhas`, `🚀 4. Melhorias e Evolução`.
   - Defina tabela explícita `✅ IN SCOPE` vs `❌ OUT OF SCOPE` (Bounded Context).
   - Inclua **Mini-ADR** documentando a decisão adotada e as alternativas descartadas pelo filtro YAGNI.
3. **Persistência do Plano (`01-plan.md`):**
   - Crie `[WORKSPACE_DIR]/YYYYMMDD-<slug>/` (slug curto em kebab-case).
   - Atualize `[WORKSPACE_DIR]/.active` contendo **apenas** `YYYYMMDD-<slug>`.
   - Grave **`01-plan.md` completo** seguindo `[SKILL_DIR]/templates/01-plan.tpl.md`.
4. **Decomposição em Tarefas Atômicas:**
   - Ancore cada task no `01-plan.md` e no código real do repositório (**verifique caminhos existentes antes de nomear arquivos**).
   - Aplique rigorosamente o **Gate Anti-Macro-Task (Seção 3)** e as regras de modo (`-s` vs `-d` na **Seção 4**).
   - Toda task DEVE conter:
     - ID sequencial + tag Jira (`### - [ ] [TASK-01] [JIRA: PENDENTE] Título Claro`)
     - Camada / Trilha (`Schema`, `Contratos`, `Domínio`, `Persistência`, `Integração`, `Entrypoint`, `Hardening`)
     - Estimativa concreta (`30–120 min`, nunca termos vagos)
     - Problema que resolve
     - Detalhamento técnico profundo (tipos, assinaturas, padrões, locks, timeouts, rollback se DDL)
     - Arquivos & Alvos exatos (máx. 4 arquivos de produção + arquivos de teste)
     - Critérios **EARS** numerados (`EARS-01`, `EARS-02`... cobrindo `WHEN`, `WHILE`, `IF...THEN`)
     - Dependências (`Nenhuma` ou `Depende de TASK-XX`)
     - Comando exato de validação/teste no terminal
5. **Auto-Auditoria Pré-Gravação (Bloqueio Obrigatório):**
   - Antes de gravar `02-tasks.md`, audite **cada task** contra as 5 regras da Seção 3.
   - Qualquer task acima de `2h`, misturando camadas, com `"e"` juntando entregas no título ou tocando mais de 4 arquivos de produção **DEVE ser quebrada automaticamente antes de persistir**.
6. **Persistência das Tarefas (`02-tasks.md`):**
   - Grave **`02-tasks.md` completo** seguindo `[SKILL_DIR]/templates/02-tasks.tpl.md` com YAML frontmatter (`slug`, `created_at`, `mode`, `plan_ref`, `jira_source`, `jira_project`, `progress`) e tag `[JIRA: PENDENTE]` nas tasks novas.
7. **Sync Jira Idempotente (Condicional `-j`):**
   - Se `-j` estiver presente, execute a Seção 3 de `[SKILL_DIR]/integrations/jira-mcp.md` (criação card a card com checkpoint incremental em `02-tasks.md`).
   - Se `/bc-craft -j` for chamado **sem** nova demanda, sincronize diretamente o `02-tasks.md` do workspace `.active`.
8. **Apresentação Sequencial em Tela (3 Blocos):**
   - **Bloco 1:** Plano Arquitetural + caminho salvo (`[WORKSPACE_DIR]/YYYYMMDD-<slug>/01-plan.md`).
   - **Bloco 2:** Tarefas organizadas por Wave/Fase (exibindo Camada e Estimativa) + caminho salvo (`[WORKSPACE_DIR]/YYYYMMDD-<slug>/02-tasks.md`).
   - **Bloco 3:** Caixa Copy-Paste Zero-Placeholder.

---

## 3. 🔪 Gate Anti-Macro-Task (Regras Mecânicas de Fatiamento)

"Tarefa atômica" não é sugestão — é contrato verificável. Se qualquer regra falhar, **quebre a task**:

1. **Teto de Tempo Real:** **30 min a 90 min (máximo absoluto: 2h)**. Estimou 3h ou meio dia? É macro-task disfarçada — fatie em 2 ou 3.
2. **Regra de 1 Camada / 1 Responsabilidade:** **PROIBIDO** misturar camadas diferentes na mesma task (ex: Migration/DDL + Domínio + Repositório/Lock + Endpoint/Worker + Telemetria). Cada fatia técnica verificável vira uma task independente.
3. **Teste do Título (Zero `"e"` de Camadas):** Se o título junta duas entregas distintas (ex: *"Criar tabela, repositório e endpoint de Pix"*), está gorda — **quebre em 3**.
4. **Raio de Explosão Controlado:** Alvo de **1 a 4 arquivos de produção** por task (excluindo arquivos de teste). Passou de 4 arquivos de produção? Fatie.
5. **Testes Colados na Task:** **PROIBIDO** criar task genérica *"TASK-XX: Escrever testes unitários"* no final. Cada task nasce com seus próprios critérios EARS e só fecha `[x]` com os testes dela passando.

---

## 4. Diferenciação Real: `-s` (Short) vs `-d` (Deep Forense)

### Modo `-s` (Padrão / Anti-Paralisia)
- Plano direto nos 4 Pilares + `IN/OUT SCOPE` + Mini-ADR enxuto (leitura em < 1 min).
- **Proibido espremer macro-tasks para caber em 5:** fatiar respeitando integralmente o **Gate Anti-Macro-Task (Seção 3)**.
- Entregar **até 5 tasks atômicas** na **`Wave 1`** (funcional e entregável). Se o fatiamento real gerar `TASK-06..N`, mover honestamente o restante para **`Wave 2 — Backlog`** dentro de `02-tasks.md` e **avisar explicitamente** na resposta para responder `-d` caso queira o detalhamento completo.
- 1 a 2 critérios EARS essenciais por task.

### Modo `-d` (Deep / Forense — Sem Teto Artificial)
- **SEM teto artificial de 5 tasks:** gere **quantas tasks atômicas a arquitetura exigir** (tipicamente **8 a 15+ tasks** em demandas médias/complexas).
- Organize em **Fases lógicas de no máximo 5 tasks por fase** para preservar legibilidade ADHD sem amputar escopo.
- Exige: Mini-ADR completo, contratos de interface/schema (JSON/C#/Go/TypeScript/SQL + rollback), diagrama conceitual Mermaid e cobertura EARS exaustiva (`WHEN`, `WHILE`, `IF...THEN`).
- **Trilhas Obrigatórias de Decomposição (use todas as aplicáveis):**
  1. `Schema` — Migrations idempotentes, índices e scripts de rollback.
  2. `Contratos` — DTOs, schemas de evento/API e validação de entrada.
  3. `Domínio` — Regras puras de negócio e máquinas de estado.
  4. `Persistência` — Repositórios, locks explícitos, idempotência e Outbox.
  5. `Integração` — Clients HTTP/gRPC/fila, timeouts explícitos, retries e circuit breakers.
  6. `Entrypoint` — Controllers, Workers, Consumers e mapeamento de erros.
  7. `Hardening` — Logs estruturados, mascaramento PII, métricas, alertas e feature flags.
- **Checklist Forense Obrigatório de 6 Eixos de Pontos Cegos** (que o `-s` pula de propósito): todo eixo DEVE ser avaliado na tabela de `01-plan.md` e **virar task atômica própria em `02-tasks.md`** OU receber **descarte explícito em 1 linha (`N/A — justificativa`)** (proibido esconder risco como nota dentro de outra task):
  1. *Zero-Downtime & Compatibilidade* (Expand-and-Contract, Never Break Userspace).
  2. *Falhas Parciais & Concorrência* (Race conditions, Lock otimista/pessimista, Outbox Pattern, Idempotência, Poison Pill/DLQ).
  3. *Dados Legados & Escala* (Backfill de dados antigos, risco de lock em `ALTER TABLE`, índices compostos, TTL/expurgo).
  4. *Segurança & Isolamento* (Validação de payload, autorização/tenant/IDOR, mascaramento de PII em logs, rate limit).
  5. *Operação às 3h da Manhã* (Logs estruturados com `correlationId`, métricas, alertas, Feature Flag e plano real de Rollback).
  6. *Edge Cases Silenciosos de Negócio* (Timezone UTC vs local, precisão decimal/monetária, eventos fora de ordem, cancelamento no meio do fluxo).

---

## 5. Upgrade `-s` -> `-d` Sem Perda de Estado

Quando o usuário responder apenas `-d` após um `/bc-craft -s`:
1. Leia o `.active` atual, carregando `01-plan.md` e `02-tasks.md` existentes.
2. Evolua `01-plan.md` para `mode: "deep"` adicionando contratos, diagrama Mermaid e o Checklist Forense dos 6 Eixos.
3. Evolua `02-tasks.md` para `mode: "deep"` (promovendo itens de Wave 2 e novos achados dos 6 Eixos em Fases de até 5 tasks, passando pelo **Gate Anti-Macro-Task**) **preservando intactas**:
   - Todas as chaves Jira `[KEY-XXXX]` já geradas.
   - Todas as tasks já concluídas `- [x]` ou bloqueadas `- [!]` com seus IDs originais.
   - Atualize `progress` no frontmatter de forma coerente.

---

## 6. Rodapé Copy-Paste (Zero-Placeholder)

Encerre obrigatoriamente com bloco `bash` 100% hidratado:
- **Modo Pessoa (executar primeira task pendente):** `/bc-dev TASK-01` (adicione `--allow-db` se `TASK-01` envolver migration; ou `--dry` se quiser revisar antes).
- **Sincronizar Jira (se ainda não rodou `-j`):** `/bc-craft -j`.
- **Alternar para Modo Agêntico:** `/bc-dev --auto --resume` (incluindo `--allow-git` / `--allow-db` se apropriado).