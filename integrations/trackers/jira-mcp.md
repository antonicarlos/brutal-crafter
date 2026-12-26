# Integração Jira MCP Sob Demanda (`integrations/jira-mcp.md`)

Carregue este arquivo **SOMENTE** quando a invocação contiver `-j`, `--allow-jira` ou uma chave de card Jira (`[A-Z][A-Z0-9]+-\d+`, ex: `PROJ-123`).

---

## 1. Resolução de Configuração (Precedência Estrita — Zero Hardcoding)

Esta skill é `Apache-2.0` e 100% portável. **É estritamente proibido** assumir projetos, IDs de usuário, squads ou `customfield_*` hardcoded.

Para operações de escrita (`-j` ou `--allow-jira`), resolva os metadados seguindo **exatamente esta precedência**:

1. **Variáveis de Ambiente** (maior prioridade):
   - `JIRA_PROJECT` (obrigatório se não vier de JSON)
   - `JIRA_ISSUE_TYPE` (padrão: `Task`)
   - `JIRA_ASSIGNEE_ID` (opcional)
   - `JIRA_TEAM_ID` (opcional)
   - `JIRA_COMPONENTS` (opcional, separado por vírgula)
   - `JIRA_LABELS` (opcional, separado por vírgula)
   - `JIRA_CUSTOM_FIELDS_JSON` (opcional, objeto JSON de campos adicionais da organização)
2. **Configuração Local do Workspace:** `[WORKSPACE_DIR]/jira.local.json` (`.docs/brutal-crafter/jira.local.json`).
   - **Obrigatório orientar o usuário** a adicionar `.docs/brutal-crafter/jira.local.json` ao `.gitignore` do repositório alvo.
3. **Configuração Global do Usuário:** `~/.config/brutal-crafter/jira.json`.

### Aborto Limpo por Ausência de Configuração
Se **nenhuma** das 3 fontes existir (ou `project_key`/`JIRA_PROJECT` estiver ausente ou com placeholder `"PROJ"` sem confirmação) ao usar `-j` ou `--allow-jira`:
1. **NÃO** descarte nem reverta `01-plan.md`, `02-tasks.md` ou `03-dev-log.md` — todos os artefatos locais permanecem salvos e íntegros.
2. **Aborte apenas a etapa do Jira** reportando erro em linha única:
   `integrations/jira-mcp.md | Configuração Jira ausente | Crie jira.local.json a partir de templates/jira.example.json`
3. Exiba o passo exato copiável para configurar:
   ```bash
   mkdir -p .docs/brutal-crafter && cp "[SKILL_DIR]/templates/jira.example.json" .docs/brutal-crafter/jira.local.json
   grep -qxF '.docs/brutal-crafter/jira.local.json' .gitignore 2>/dev/null || echo '.docs/brutal-crafter/jira.local.json' >> .gitignore
   ```
   *(Edite `project_key`, `assignee_id` e `custom_fields` conforme seu Jira e reexecute o comando.)*

---

## 2. Intake (Leitura de Card Jira)

Acionado quando `/bc-craft` ou `/bc-dev --auto` recebe uma chave de card (ex: `PROJ-123`):

1. Consulte o card via ferramenta MCP do Jira disponível no ambiente.
2. Extraia e consolide:
   - **Título e Chave** (`jira_source: "PROJ-123"`).
   - **Descrição completa** e **Critérios de Aceite** explícitos.
   - **Comentários recentes** (decisões de negócio ou mudanças de escopo feitas após a abertura do card).
   - **Subtasks e links bloqueadores** vinculados ao card.
3. Se o MCP estiver indisponível ou retornar erro de autenticação/permissão:
   - Reporte o erro em linha única (`Jira MCP | Falha ao ler PROJ-123 (<motivo>) | Verifique credenciais MCP ou cole a descrição manualmente`).
   - Não invente requisitos ausentes.

---

## 3. Sync Idempotente de Tarefas (`-j`)

Acionado por `/bc-craft ... -j` (ou `/bc-craft -j` sobre o workspace `.active`):

1. **Pré-condição:** `02-tasks.md` DEVE já estar gravado completo em disco antes de qualquer chamada ao Jira MCP.
2. **Marcação Inicial:** Toda task recém-criada em `02-tasks.md` nasce com a tag `[JIRA: PENDENTE]` no título:
   `### - [ ] [TASK-01] [JIRA: PENDENTE] Título Claro`
3. **Idempotência Rigorosa (Zero Duplicação):**
   - Percorra as tasks de `02-tasks.md` na ordem sequencial.
   - **Pule automaticamente** qualquer task cujo título já contenha uma chave Jira válida (`[PROJ-1234]`) — nunca crie card duplicado.
   - Crie card **apenas** para tasks marcadas com `[JIRA: PENDENTE]`.
4. **Payload do Card:**
   - **Summary:** `[TASK-XX] Título Claro`
   - **Description:** Bloco completo da task em `02-tasks.md` (Problema, Detalhamento Técnico, Arquivos & Alvos, Critérios EARS, Dependências e Comando de Validação) + referência a `01-plan.md`.
   - **Metadados:** `project_key`, `issue_type`, `assignee_id` (se informado), `components`, `labels` e `custom_fields` resolvidos na Seção 1.
   - Se `jira_source` no frontmatter for uma chave válida (ex: `PROJ-123`), vincule o novo card como subtask ou issue link (`relates to` / `parent`) conforme o `issue_type`.
5. **Checkpoint Incremental em Disco (Resiliência contra Quedas):**
   - Atualize `jira_project` no YAML frontmatter de `02-tasks.md` com o projeto resolvido.
   - Imediatamente após **cada** card criado com sucesso, substitua `[JIRA: PENDENTE]` pela chave retornada (`[PROJ-456]`) na linha daquela task em `02-tasks.md` e **salve `02-tasks.md` em disco antes de criar o próximo card**.
   - Se o MCP falhar no card 3 de 6: pare com erro em linha única (`Jira MCP | Falha ao criar TASK-03 (<motivo>) | Reexecute "/bc-craft -j" para retomar a partir da TASK-03`). Os cards 1 e 2 já estão gravados e serão pulados na retomada.

---

## 4. Comentário de Encerramento (`--allow-jira`)

Acionado ao finalizar `/bc-dev` (Modo Pessoa na última task ou Modo Agêntico na Etapa 6) **somente** quando `--allow-jira` estiver ativo e houver `jira_source` válido no frontmatter:

1. Leia a seção **Resumo Pronto para Pull Request / Jira** em `03-dev-log.md`.
2. Publique o resumo como **comentário** no card `jira_source` via MCP, incluindo:
   - Veredito Binário (`✅ FINALIZADO` ou `⚠️ BLOQUEADO / PARCIAL`).
   - Lista de tasks concluídas (`- [x]`) e bloqueadas (`- [!]`).
   - Evidência resumida de build, suíte de testes e Matriz DoD.
3. **🚫 Hard-Block Absoluto:**
   - **NUNCA** transicione o status do card no Jira para *Done*, *Closed* ou *Resolved* automaticamente sem pedido explícito do usuário no chat.
   - Comentar o progresso/evidência é permitido com `--allow-jira`; encerrar o ticket no workflow do Jira é sempre decisão explícita do humano.
