# Workflow `/bc-dev --auto` — Modo Agêntico (6 Etapas + Retomada Híbrida)

Carregado **sob demanda** quando `--auto` está presente em `/bc-dev`:
- `/bc-dev --auto PROJ-123 [-s | -d] [--e2e] [--allow-db] [--allow-git] [--allow-push] [--allow-jira]`
- `/bc-dev --auto "descrição da demanda" [-s | -d] [--allow-*]`
- `/bc-dev --auto --resume [--allow-*]` *(retomada híbrida pós Modo Pessoa, falha em Circuit Breaker ou edição manual)*

**Dependências sob demanda (carregar somente após validar argumentos):**
- `[SKILL_DIR]/workflows/bc-craft.md` e templates de plano/tasks (Etapa 3, quando não for `--resume`).
- `[SKILL_DIR]/references/engineering-rules.md` e `[SKILL_DIR]/references/books-routing.md`.
- `[SKILL_DIR]/references/testing-e2e.md` **somente** se `--e2e` estiver ativo ou alguma task exigir `E2E: obrigatório`.
- `[SKILL_DIR]/integrations/trackers/jira-mcp.md` **somente** se houver chave Jira (`PROJ-123`) ou `--allow-jira`.
- `[SKILL_DIR]/templates/03-dev-log.tpl.md`.

---

## Etapa 1 — Ingestão & Gate de Ambiguidade

1. **Rota `--resume` (Retomada Híbrida):**
   - Verifique `[WORKSPACE_DIR]/.active` e a existência de `02-tasks.md`.
   - Se ambos existirem: **pule direto para a Etapa 2 (Pre-Flight)** e retome na primeira task `- [!]` ou `- [ ]`, **pulando intactas todas as tasks `- [x]`** (independentemente de terem sido feitas via Modo Pessoa ou manualmente).
   - Se `.active` ou `02-tasks.md` não existirem: aborte em linha única (`WORKSPACE | Nenhum 02-tasks.md ativo para --resume | Informe uma demanda ou chave Jira com /bc-dev --auto`).
2. **Rota Nova Demanda / Card Jira:**
   - Se recebeu chave Jira (`PROJ-123`), carregue `[SKILL_DIR]/integrations/trackers/jira-mcp.md` e leia descrição, comentários recentes, critérios de aceite e subtasks.
   - **Gate de Ambiguidade:** Avalie se há contradição direta ou ausência de regra crítica de negócio/contrato externo que não possa ser inferida do código existente.
   - Se houver ambiguidade bloqueante: **pause imediatamente** e faça no máximo **3 perguntas bloqueantes objetivas**. É estritamente proibido inventar regra de negócio no escuro.

---

## Etapa 2 — Reconhecimento Cirúrgico & Pre-Flight

1. Execute inspeção nativa focada exclusivamente nos módulos, rotas, tabelas e testes impactados pela demanda (`rg`/`grep`, leitura direta — sem `npx repomix`).
2. Execute `git status -sb` e `git branch --show-current`, validando flags (`--allow-push` implica `--allow-git`; `--allow-db` libera apenas migrations idempotentes aditivas/seguras e seeds em host estritamente local: `localhost`, `127.0.0.1` ou container local):
   - Se houver **alterações não relacionadas** no working tree (fora da feature atual), **pause imediatamente e avise o usuário** antes de misturar código.
   - Se `--allow-git` (ou `--allow-push`) estiver ativo e a branch atual for protegida (`main`, `master`, `develop`, `prod`), crie automaticamente `feat/<slug>` antes do primeiro commit.
   - Antes de aplicar qualquer SQL/migration, inspecione o script gerado: se detectar operação destrutiva (`DROP`, `TRUNCATE`, `DELETE` sem `WHERE`, `ALTER` com perda de dados) em `localhost` fora de um rollback explicitamente acionado pelo usuário, **pause e peça confirmação em linha única exibindo o trecho SQL exato**.

---

## Etapa 3 — Craft Automático *(Pulada quando `--resume`)*

1. Execute integralmente o fluxo de `[SKILL_DIR]/workflows/bc-craft.md`:
   - Use `-s` ou `-d` conforme a flag informada pelo usuário (padrão `-s`).
   - Se a complexidade real exceder 5 tasks no modo `-s`: registre Wave 1 (até 5 tasks executáveis) e Wave 2 em `02-tasks.md`, avisando explicitamente sobre Wave 2 (ou escale para `-d` se o escopo exigir atomicidade indivisível).
2. Persista `01-plan.md`, `02-tasks.md` e atualize `.active` em `[WORKSPACE_DIR]/YYYYMMDD-<slug>/`.

---

## Etapa 4 — Loop de Execução com Circuit Breaker (3 Tentativas)

Itere sequencialmente por todas as tasks `- [!]` e `- [ ]` de `02-tasks.md`, respeitando rigorosamente o grafo de dependências:

Para cada task pendente:
1. **Implementar:** Aplique alterações nos arquivos alvo seguindo `references/engineering-rules.md` (zero leaks, timeouts, locks, idempotência, Good Taste, Never Break Userspace).
   - Se houver migration/DDL: gere migration idempotente + script de rollback obrigatório antes e **inspecione o SQL gerado**. Só execute automaticamente se `--allow-db` estiver ativo, o host de destino for estritamente local (`localhost`, `127.0.0.1` ou container local) **E** o script for aditivo/seguro (sem `DROP`, `TRUNCATE`, `DELETE` sem `WHERE` ou `ALTER` destrutivo). Em host remoto (`dev` compartilhado, `staging`, `prod`) ou diante de SQL destrutivo fora de rollback explicitamente acionado pelo usuário, pause e peça confirmação em linha única exibindo o trecho SQL exato.
2. **Testes EARS:** Escreva testes automatizados vinculando cada `EARS-XX` ao nome do teste.
3. **Build & Testes Reais (+ Pre-Flight E2E):** Execute build e testes no terminal real. Se `--e2e` estiver ativo ou a task exigir `E2E: obrigatório` com runner no repo, rode o **Pre-Flight de Ambiente** (`references/testing-e2e.md`) antes do E2E — **falha de infraestrutura pausa como `- [!]` (`INFRA | Causa | Ação`) sem consumir tentativas do Circuit Breaker**. Proibido simular.
4. **Se PASS:**
   - Registre comando e saída real em `03-dev-log.md` e faça append de `task_passed` em `events.jsonl` (ISO-8601 UTC; `references/observability.md`).
   - Atualize `02-tasks.md`: marque `- [x] [TASK-XX]` e atualize `progress: "X/Y"`.
   - Se `--allow-git` (ou `--allow-push`) estiver ativo em `feat/<slug>`, faça stage **somente dos arquivos explícitos de código/migration/teste alterados** (**PROIBIDO** `git add .`, `git add -A` e **PROIBIDO** commitar `.docs/brutal-crafter/`, `jira.local.json` ou `.env`) e crie commit atômico em Conventional Commits (ex: `feat(PROJ-123): implementa validacao HMAC`).
5. **Circuit Breaker (Máximo 3 Tentativas por Task):**
   - Se build ou testes falharem, diagnostique a causa-raiz real, faça append de `task_failed` em `events.jsonl` e tente corrigir (Tentativa 2/3, depois 3/3).
   - Se a mesma task **falhar 3 vezes seguidas**:
     1. **Aborte o loop imediatamente** (não avance para tasks seguintes nem empilhe gambiarras).
     2. Marque `- [!] [TASK-XX]` em `02-tasks.md` com erro em linha única (`Localização | Causa-Raiz | 3 Tentativas`) e registre `circuit_breaker_tripped` em `events.jsonl`.
     3. Registre as 3 tentativas e evidências reais em `03-dev-log.md` com `verdict: "BLOQUEADO_PARCIAL"`.
     4. Pule direto para a Etapa 6 emitindo **`⚠️ BLOQUEADO / PARCIAL`** e devolvendo controle ao humano com comandos prontos (`/bc-dev TASK-XX` ou `/bc-dev --auto --resume`).

---

## Etapa 5 — Auditoria Independente de Finalização (Definition of Done)

Executada ao término do loop (sem disparo do Circuit Breaker):

1. Rode a **suíte completa de testes afetados** no terminal e confirme 100% de aprovação real.
2. Inspecione `git diff --stat` e revise o diff gerado checando:
   - Zero debug logs residuais (`console.log`, `fmt.Println`, `Console.WriteLine` temporários).
   - Zero resource leaks, timeouts ausentes ou exceções engolidas (`references/engineering-rules.md`).
   - Zero quebra de userspace / contratos públicos (OpenAPI/Swagger, GraphQL, `.proto`, DTOs de API, eventos de mensageria — campo removido, mudança de tipo ou novo obrigatório sem default bloqueia `✅ FINALIZADO` até haver versionamento ou Expand-and-Contract).
   - `.docs/brutal-crafter/`, `jira.local.json` e `.env` estritamente fora do stage/commits.
3. Preencha em `03-dev-log.md` a **Matriz de Rastreabilidade**:
   `| Origem | Critério EARS | Unit / Int | E2E | Contrato | Resultado |`
4. Verifique se restou alguma task `[ ]`/`[!]` ou escopo fatiado em `Wave 2 — Backlog`.

---

## Etapa 6 — Veredito Binário & Handoff

1. **Veredito Estritamente Binário** (gravado em `03-dev-log.md`, com `dod_verdict` + `refs_loaded` em `events.jsonl`, e exibido em destaque):
   - **`✅ FINALIZADO`** — permitido **SOMENTE** se 100% da Matriz de Rastreabilidade estiver `PASS` com saída real de terminal, todas as tasks planejadas estiverem `- [x]` e sem Wave 2 pendente bloqueando o aceite.
   - **`⚠️ BLOQUEADO / PARCIAL`** — obrigatório se houve Circuit Breaker, qualquer teste `FAIL`, bloqueio de permissão (`--allow-db` pendente) ou itens deixados em `Wave 2 — Backlog` (liste exatamente o que faltou/falhou).
2. **Resumo Pronto para PR:** Entregue bloco markdown conciso (o que foi feito, evidências reais de build/testes, riscos/rollback).
3. **Ações Opt-In Pós-Veredito (Sob Hard-Blocks):**
   - **`--allow-push`:** Implica `--allow-git`. Execute `git push -u origin <feature-branch>` ao concluir a entrega **somente** se o veredito final da Auditoria DoD for `✅ FINALIZADO` e a branch não for `main`/`master`/`develop`/`prod` (nunca `--force`).
   - **`--allow-jira`:** Carregue `[SKILL_DIR]/integrations/trackers/jira-mcp.md` e poste o resumo de `03-dev-log.md` como comentário no card. Nunca transicione para *Done* automaticamente.
4. **Rodapé Copy-Paste (Zero-Placeholder):**
   - Se `✅ FINALIZADO`: `/bc-x --diff` e `/bc-craft --status`.
   - Se `⚠️ BLOQUEADO / PARCIAL`: comando exato do Modo Pessoa para destravar a task específica (`/bc-dev TASK-XX`) + comando exato de retomada (`/bc-dev --auto --resume` com as flags aplicáveis).
