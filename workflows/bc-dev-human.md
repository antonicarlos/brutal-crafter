# Workflow `/bc-dev` (Modo Pessoa + `--resume` Híbrido)

Carregado **sob demanda** quando o usuário invoca `/bc-dev` **sem** `--auto`:
`/bc-dev [TASK-XX] [--dry] [--resume] [--e2e] [--allow-db] [--allow-git] [--allow-push] [--allow-jira]`

Executar código e testes reais é o **comportamento padrão** (não requer `-e`).

**Dependências sob demanda (carregar somente após validar argumentos):**
- Se chamado sem argumentos e sem `--resume`: execute apenas a Seção 0 (resumo do `.active` + caixa `bash`) sem carregar `references/` ou `templates/`.
- Ler `[SKILL_DIR]/references/engineering-rules.md` (obrigatório antes de escrever código).
- Ler `[SKILL_DIR]/references/books-routing.md` se houver dilema de concorrência, legado ou resiliência.
- Ler `[SKILL_DIR]/references/testing-e2e.md` **somente** se `--e2e` estiver ativo ou a task exigir `E2E: obrigatório`.
- Ler `[SKILL_DIR]/integrations/trackers/jira-mcp.md` **somente** se `--allow-jira` estiver ativo na conclusão final.
- Usar `[SKILL_DIR]/templates/03-dev-log.tpl.md` para criar/atualizar `03-dev-log.md`.

---

## 0. Invocação Vazia (`/bc-dev` sem argumentos)

Quando invocado apenas como `/bc-dev` (sem `TASK-XX`, sem `--dry` e sem `--resume`):
1. Leia `[WORKSPACE_DIR]/.active` e `02-tasks.md`. Se não houver `.active`, oriente iniciar com `/bc-craft -s "<demanda>"` e pare.
2. Exiba o resumo compacto do progresso atual (`X/Y`), destacando a próxima task `[!]` ou `[ ]` (não altere nenhum arquivo).
3. Entregue no bloco `bash` final os comandos prontos para executar a próxima task no Modo Pessoa (`/bc-dev TASK-XX`) e para retomar no Modo Agêntico (`/bc-dev --auto --resume`).

---

## 1. Carregamento de Contexto Cirúrgico

1. Leia `[WORKSPACE_DIR]/.active` para localizar `[WORKSPACE_DIR]/YYYYMMDD-<slug>/`.
   - Se `.active` não existir, aborte com erro em linha única (`WORKSPACE | Nenhum slug ativo em .docs/brutal-crafter/.active | Execute /bc-craft -s "<demanda>" primeiro`).
2. Carregue de `01-plan.md` apenas o contexto mínimo necessário (Solução Recomendada, `IN/OUT SCOPE`, contratos/decisões relevantes) — não peça explicações já documentadas.
3. Em `02-tasks.md`, localize a task alvo:
   - Se `TASK-XX` foi informado explicitamente: carregue o bloco exato de `[TASK-XX]`.
   - Se `--resume` foi passado: selecione automaticamente a **primeira task `- [!]` ou `- [ ]`** respeitando a ordem das fases e **pulando todas as `- [x]`**.

---

## 2. Modo `--dry` (Somente Plano & Snippets — Sem Editar Disco)

Quando `--dry` estiver presente:
- **Não** altere nenhum arquivo do repositório nem execute migrations/commits.
- Entregue: plano cirúrgico de edição (arquivo por arquivo), snippets blindados aderentes a `references/engineering-rules.md` (zero leaks, timeouts, locks) e o esqueleto dos testes mapeando cada `EARS-XX`.
- Encerre com o bloco bash Zero-Placeholder pronto para executar de verdade (`/bc-dev TASK-XX`).

---

## 3. Protocolo de Execução Padrão (Hands-on Real)

Execute rigorosamente as 6 etapas abaixo:

1. **Pre-Flight Gate:**
   - Verifique as dependências da task em `02-tasks.md`. Se alguma antecessora ainda não estiver `- [x]`, **avise imediatamente** e peça confirmação antes de prosseguir (a menos que a dependência seja claramente independente).
   - Rode `git status -sb` e `git branch --show-current`. Note que `--allow-push` implica `--allow-git`: se `--allow-git` estiver ativo e a branch atual for protegida (`main`, `master`, `develop`, `prod`), crie automaticamente `feat/<slug>` antes do primeiro commit.
   - Verifique se a task exige alteração de banco/migration e valide o host e o SQL antes de executar: `--allow-db` libera apenas migrations idempotentes **aditivas/seguras** e seeds **estritamente em banco local** (`localhost`, `127.0.0.1` ou container local). Qualquer host remoto (`dev` compartilhado, `staging`, `prod`) exige confirmação digitada. Inspecione o script SQL gerado antes da aplicação: se detectar operação destrutiva (`DROP`, `TRUNCATE`, `DELETE` sem `WHERE`, `ALTER` com perda de dados) em `localhost` fora de um rollback explicitamente acionado pelo usuário, **pause e peça confirmação em linha única exibindo o trecho SQL exato**.
2. **Implementação Blindada:**
   - Implemente diretamente nos arquivos listados em `Arquivos & Alvos`, seguindo `references/engineering-rules.md` (Zero Resource Leaks, timeouts, locks, Good Taste, Never Break Userspace).
   - **Migrações de Banco:** Toda DDL DEVE ser idempotente (`IF NOT EXISTS`/`IF EXISTS`) e ter seu **script de rollback criado antes** de qualquer aplicação. Sem `--allow-db`, em host remoto ou diante de SQL destrutivo fora de rollback explícito, pause e exija confirmação explícita no chat exibindo o trecho SQL exato.
3. **Testes Automatizados Mapeados a EARS:**
   - Escreva/atualize testes automatizados vinculando explicitamente cada `EARS-01`, `EARS-02`... ao nome do teste (cobrindo `WHEN`, `WHILE` e `IF...THEN`).
4. **Execução Real no Terminal (Proibido Simular):**
   - Execute o comando de build e o comando de validação da task no terminal real.
   - Se `--e2e` estiver ativo **ou** a task exigir `E2E: obrigatório` e houver runner E2E no repositório, execute o **Pre-Flight de Ambiente** (`references/testing-e2e.md`) antes de rodar o E2E; falha de infra pausa como `- [!]` (`INFRA | Causa | Ação`) sem simular aprovação.
   - Capture a saída real (pass/fail, contagem de testes, mensagens de erro). **É terminantemente proibido** inventar ou resumir testes que não foram rodados.
5. **Atualização Determinística de Estado (Se 100% Verde):**
   - Edite `02-tasks.md`: altere `- [ ] [TASK-XX]` (ou `- [!] [TASK-XX]`) para `- [x] [TASK-XX]` e atualize `progress: "X/Y"` no YAML frontmatter.
   - Registre arquivos alterados, comandos executados e evidência real em `03-dev-log.md` e faça append de `task_passed` em `events.jsonl` (ISO-8601 UTC; `references/observability.md`).
   - Se `--allow-git` (ou `--allow-push`) estiver ativo e em branch de feature (`feat/<slug>`), faça stage **somente dos arquivos explícitos de código/migration/teste alterados** (**PROIBIDO** `git add .`, `git add -A` e **PROIBIDO** commitar `.docs/brutal-crafter/`, `jira.local.json` ou `.env`) e crie commit em Conventional Commits (ex: `feat(PROJ-123): ...` ou `feat(slug): ...`).
   - **Se `--allow-push` foi informado em uma task intermediária** (ainda restando tasks `[ ]` ou `[!]` na fase/wave atual): execute apenas o commit (`--allow-git`), **não** dê push prematuro e avise em 1 linha que o push só ocorre ao concluir a entrega com veredito `✅ FINALIZADO`.
6. **Tratamento de Falha (Se Build ou Testes Falharem):**
   - **Nunca** marque `- [x]`.
   - Atualize a task em `02-tasks.md` para `- [!]` com erro em linha única logo abaixo do título:
     `> Bloqueio: Localização | Causa-Raiz | Correção sugerida`
   - Registre o erro real em `03-dev-log.md` e faça append de `task_failed` em `events.jsonl` (ISO-8601 UTC).

---

## 4. Auditoria de Finalização (Ao Concluir a Última Task Pendente)

Assim que todas as tasks de `02-tasks.md` estiverem `- [x]`:
1. Execute a suíte completa de testes dos módulos afetados.
2. Inspecione `git diff --stat` e valide higiene (zero debug logs residuais, zero resource leaks, zero quebra de userspace / contratos públicos em OpenAPI, GraphQL, `.proto`, DTOs ou eventos — exigindo versionamento ou Expand-and-Contract se incompatível, `.docs/brutal-crafter/` + `jira.local.json` + `.env` fora do stage, checklist pré-merge de `references/engineering-rules.md`).
3. Preencha em `03-dev-log.md` a **Matriz de Rastreabilidade DoD** (`Origem | Critério EARS | Unit / Int | E2E | Contrato | Resultado`) e o **Resumo para PR**.
4. Emita o **Veredito Binário**:
   - **`✅ FINALIZADO`** — somente se 100% da matriz estiver verde com saída real de terminal e zero tasks em aberto.
   - **`⚠️ BLOQUEADO / PARCIAL`** — caso reste alguma falha, pendência ou Wave 2 não implementada.
5. Ações opt-in pós-veredito:
   - `--allow-push`: implica `--allow-git`; ao emitir veredito **`✅ FINALIZADO`** na Auditoria DoD da última task pendente, executa `git push -u origin <feature-branch>` (respeitando Hard-Blocks de branch protegida e proibição absoluta de `--force`).
   - `--allow-jira`: carrega `[SKILL_DIR]/integrations/trackers/jira-mcp.md` e posta o resumo de `03-dev-log.md` como comentário (sem transicionar para *Done*).

---

## 5. Rodapé Copy-Paste (Zero-Placeholder)

Encerre obrigatoriamente com bloco ```bash``` 100% hidratado:
- **Se houver próxima task pendente (`TASK-YY` real):**
  - Comando exato do Modo Pessoa (ex: `/bc-dev TASK-02` — adicionando `--allow-db` automaticamente se `TASK-02` contiver migration, e preservando flags opt-in úteis).
  - Comando pronto para alternar para Modo Agêntico: `/bc-dev --auto --resume` (com as mesmas flags de segurança pertinentes).
- **Se veredito for `✅ FINALIZADO`:**
  - `/bc-x --diff` (auditoria final de higiene/Proof-of-Failure no diff antes de abrir PR).
  - `/bc-craft --status` (revisão rápida do fechamento).
