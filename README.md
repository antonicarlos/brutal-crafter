# 🧠 brutal-crafter `v3.0.0`

<p align="center">
  <img src="https://img.shields.io/badge/Vers%C3%A3o-3.0.0-orange.svg?style=flat-square" alt="Versão 3.0.0">
  <img src="https://img.shields.io/badge/Arquitetura-Progressive%20Disclosure-blue.svg?style=flat-square" alt="Progressive Disclosure">
  <img src="https://img.shields.io/badge/Over--Engineering-Zero%20Toler%C3%A2ncia-red.svg?style=flat-square" alt="Zero Tolerância a Over-Engineering">
  <img src="https://img.shields.io/badge/Foco-ADHD%20Ready-brightgreen.svg?style=flat-square" alt="ADHD Ready">
  <img src="https://img.shields.io/badge/Modo%20Ag%C3%AAntico---auto%20%2B%20--resume-purple.svg?style=flat-square" alt="Modo Agêntico">
  <img src="https://img.shields.io/badge/Multi--Agente-Antigravity%20%7C%20Gemini%20%7C%20Claude%20%7C%20Cursor%20%7C%20OpenCode%20%7C%20Copilot%20%7C%20Codex-informational.svg?style=flat-square" alt="Multi-Agente">
</p>

<p align="center">
  <strong>"Menos teatro corporativo, zero monólito de tokens e mais engenharia artesanal rodando sem derrubar produção às 3h da manhã."</strong>
</p>

---

## 📌 O Que Muda na `3.0.0`

- **Progressive Disclosure:** `SKILL.md` enxuto (**100 linhas**) atuando como roteador, persona e guardrails, carregando `workflows/`, `integrations/`, `references/` e `templates/` apenas sob demanda.
- **Wrappers Finos sem Drift (`skills/bc-*/SKILL.md`):** resolvem `[SKILL_DIR]` como diretório relativo ao wrapper, proíbem execução de memória e não fazem eager loading.
- **Superfície Enxuta (3 Comandos Oficiais):** `/bc-x`, `/bc-craft` e `/bc-dev` (além do orquestrador `/brutal-crafter`).
- **Workspace Isolado por Feature:** `.docs/brutal-crafter/YYYYMMDD-<slug>/` com `.active` e contrato de estado único (`- [ ]`, `- [x]`, `- [!]`) compartilhado entre Modo Pessoa, edições manuais e Modo Agêntico.
- **Modo `-d` Forense sem Teto Artificial:** fases de até 5 tasks com **Checklist Forense Obrigatório de 6 Eixos de Pontos Cegos** e upgrade `-s` ➔ `-d` preservando chaves Jira `[KEY-XXXX]` e tasks `[x]`.
- **Modo Agêntico (`/bc-dev --auto`) + Retomada Híbrida (`--resume`):** pipeline de 6 etapas com Gate de Ambiguidade, Pre-Flight, Loop com Circuit Breaker (3 tentativas), Auditoria Independente DoD (Matriz de Rastreabilidade) e Veredito Binário (`✅ FINALIZADO` ou `⚠️ BLOQUEADO / PARCIAL`).
- **Segurança *Deny-by-Default* + Hard-Blocks:** seguro por padrão; `--allow-db` restrito a migrations aditivas/seguras em banco estritamente local; `--allow-git` com stage explícito (sem `git add .`/`-A` e sem `.docs/`/`jira.local.json`/`.env`); `--allow-push` válido no Modo Pessoa (última task) ou `--auto` somente com `✅ FINALIZADO`.
- **100% Portável (`Apache-2.0`):** zero IDs corporativos hardcoded; Jira MCP configurado via env vars ou JSON local gitignored (`templates/jira.example.json`) com sync idempotente por checkpoint incremental.

> [!WARNING]
> **Breaking Changes (v2.3.0 ➔ v3.0.0):**
> - Comandos removidos: `/bc-plan`, `/bc-task` e aliases `/bt-*`, `/bc-pt`, `/bc-plantask`, `/bc-plan-task`.
> - `/bc-dev` agora **executa por padrão** (flag `-e` removida); para modo consultivo sem editar disco use `--dry`.
> - Artefatos deixam de ser arquivos soltos (`tasks_DD-MM-YYYY.md`) e passam para pastas isoladas `.docs/brutal-crafter/YYYYMMDD-<slug>/`.

---

## ⚡ Os 3 Comandos Oficiais

| Comando | Função | Flags Oficiais |
| :--- | :--- | :--- |
| **`/bc-x`** | Auditoria de codebase, subdiretório ou diff local com Gate **Proof-of-Failure** (`P0`–`P3`). Salva `00-audit.md`. | `-s` (padrão), `-d`, `--diff`, `[caminho]` *(combináveis)* |
| **`/bc-craft`** | Planejamento arquitetural (4 Pilares + `IN/OUT SCOPE` + Mini-ADR + 6 Eixos no `-d`) + decomposição em tasks EARS (`01-plan.md` + `02-tasks.md`). Aceita texto livre ou chave Jira (`PROJ-123`). | `-s` (padrão), `-d`, `-j`, `--status` |
| **`/bc-dev`** | Execução hands-on real com testes EARS (executar é o padrão). Suporta Modo Pessoa (1 task) e Modo Agêntico (`--auto`). | `-s`, `-d`, `--dry`, `--auto`, `--resume`, `--allow-db`, `--allow-git`, `--allow-push`, `--allow-jira` |
| **`/brutal-crafter`** | Orquestrador geral para dúvidas livres de arquitetura/código e roteamento para os 3 comandos. | `-s` (padrão), `-d` |

### Exemplos de Fluxo

```bash
# 1. Auditar apenas suas alterações locais (ou restringir a um subdiretório)
/bc-x --diff
/bc-x -s --diff src/Billing

# 2. Planejar + fatiar tasks em disco (-s rápido Wave 1 até 5 tasks | -d forense sem teto artificial)
/bc-craft -s "Webhook Pix com idempotência e Outbox"
/bc-craft -d -j PROJ-123
/bc-craft --status

# 3. Consultar progresso no /bc-dev ou revisar antes com --dry
/bc-dev
/bc-dev --dry TASK-01

# 4. Executar no Modo Pessoa (com rollback obrigatório antes de DDL local)
/bc-dev TASK-01 --allow-db --allow-git

# 5. Alternar para Modo Agêntico de onde você parou (retomada híbrida)
/bc-dev --auto --resume --allow-git --allow-push

# 6. Ou executar ponta a ponta a partir de um card Jira
/bc-dev --auto PROJ-123 -d --allow-git --allow-jira
```

---

## 🔬 Modos `-s` vs `-d` & Os 6 Eixos Forenses

- **`-s` (⚡ Quick / Padrão Anti-Paralisia):** 4 Pilares + `IN/OUT SCOPE` (< 1 min), teto rígido de 5 tasks (Wave 1). Demandas maiores são fatiadas em `Wave 2 — Backlog` com aviso explícito para responder `-d`.
- **`-d` (🔬 Deep Forense):** **sem teto artificial de 5 tasks** (organizadas em Fases de até 5 tasks), contratos/schemas, diagrama Mermaid, EARS exaustivo e avaliação obrigatória dos **6 Eixos de Pontos Cegos** (cada eixo vira task real ou `N/A — justificativa`):
  1. *Zero-Downtime & Compatibilidade* (Expand-and-Contract, Never Break Userspace)
  2. *Falhas Parciais & Concorrência* (Locks, Outbox, Idempotência, Poison Pill/DLQ)
  3. *Dados Legados & Escala* (Backfill, locks em `ALTER TABLE`, índices compostos, TTL)
  4. *Segurança & Isolamento* (Validação, tenant/IDOR, mascaramento PII, rate limit)
  5. *Operação às 3h da Manhã* (`correlationId`, métricas, alertas, Feature Flag, Rollback)
  6. *Edge Cases Silenciosos de Negócio* (UTC vs local, precisão monetária, eventos fora de ordem, cancelamento)
- **Upgrade `-s` ➔ `-d` sem perda de estado:** responder `-d` expande `01-plan.md` e `02-tasks.md` preservando chaves Jira `[KEY-XXXX]` e tasks já marcadas `- [x]`.

---

## 📁 Workspace Isolado & Contrato de Estado

```text
.docs/brutal-crafter/
├── .active                  # Slug ativo (ex: 20261208-webhook-pix)
├── jira.local.json          # (gitignored) Metadados locais do Jira
└── YYYYMMDD-<slug>/
    ├── 00-audit.md          # Saída do /bc-x
    ├── 01-plan.md           # Saída do /bc-craft (4 Pilares + IN/OUT + Mini-ADR + 6 Eixos no -d)
    ├── 02-tasks.md          # Checklist único: - [ ] Pendente | - [x] Validada | - [!] Bloqueada
    └── 03-dev-log.md        # Saída do /bc-dev (evidências reais + Matriz DoD + Veredito Binário)
```

---

## 🛡️ Segurança Granular & Hard-Blocks

- **Padrão (sem flags):** Altera apenas código e testes no working tree local. Pede confirmação antes de DDL/migration. Nunca commita, dá push ou escreve no Jira.
- **`--allow-db`:** Libera apenas migrations idempotentes aditivas/seguras e seeds **estritamente em banco local** (`localhost`, `127.0.0.1` ou container local; rollback obrigatório gerado antes). Comandos destrutivos (`DROP`, `TRUNCATE`, `DELETE` sem `WHERE`, `ALTER` com perda de dados) e qualquer host remoto (inclusive `dev` compartilhado) continuam exigindo confirmação explícita no chat (salvo rollback explícito).
- **`--allow-git`:** Cria `feat/<slug>` se estiver em branch protegida, faz stage explícito **somente** dos arquivos de código/migration/teste alterados (proibido `git add .`/`-A` e proibido commitar `.docs/brutal-crafter/`, `jira.local.json` ou `.env`) e commita em Conventional Commits a cada task verde.
- **`--allow-push`:** Implica `--allow-git`. Libera `git push -u origin <feature-branch>` ao concluir a entrega (**Modo Pessoa na última task ou `--auto`**), **somente** se o veredito final da Auditoria DoD for `✅ FINALIZADO`. Em tasks intermediárias do Modo Pessoa, faz apenas o commit e avisa em 1 linha.
- **`--allow-jira`:** Posta o resumo do `03-dev-log.md` como comentário no Jira ao finalizar.
- **🚫 Hard-Blocks Absolutos:** Jamais executa `git push --force`, `git reset --hard`, `git checkout -- .`, commit/push em `main`/`master`/`develop`/`prod`, qualquer migration/SQL destrutivo em banco remoto (`dev` compartilhado, `staging`, `prod`) ou comando destrutivo (`DROP`, `TRUNCATE`, `DELETE` sem `WHERE`, `ALTER` destrutivo) em banco local com `--allow-db` sem confirmação explícita (exceto rollback solicitado), transição automática para *Done* no Jira ou marcação `[x]`/`✅ FINALIZADO` sem output real de build e testes passando.

---

## 🔗 Configuração Portável do Jira MCP

Precedência estrita ao usar `-j` ou `--allow-jira` (se nenhuma fonte existir, aborta limpo preservando artefatos locais):
1. Variáveis de ambiente (`JIRA_PROJECT`, `JIRA_ISSUE_TYPE`, `JIRA_ASSIGNEE_ID`, `JIRA_TEAM_ID`, `JIRA_COMPONENTS`, `JIRA_LABELS`, `JIRA_CUSTOM_FIELDS_JSON`)
2. `.docs/brutal-crafter/jira.local.json` *(adicione ao `.gitignore`)*
3. `~/.config/brutal-crafter/jira.json`

```bash
mkdir -p .docs/brutal-crafter
cp templates/jira.example.json .docs/brutal-crafter/jira.local.json
echo '.docs/brutal-crafter/jira.local.json' >> .gitignore
```

O sync `-j` é **100% idempotente**: pula tasks que já possuem `[PROJ-XXXX]` e aplica **checkpoint incremental** salvando `02-tasks.md` após cada card criado.

---

## 🛠️ Instalação Multiagente

Execute o instalador automatizado (copia `SKILL.md`, `workflows/`, `integrations/`, `references/`, `templates/`, wrappers `skills/bc-*` e `agent-rules-books/`, removendo comandos legados `bc-plan`/`bc-task`):

```bash
# Linux / macOS / WSL
./scripts/install.sh            # Auto-detecta ambientes (Antigravity, Gemini, Claude, OpenCode, Codex)
./scripts/install.sh --symlink  # Modo desenvolvimento contínuo
./scripts/install.sh --project  # Instala no projeto ativo
./scripts/install.sh --all      # Configura todos os agentes suportados
```

```powershell
# Windows (PowerShell)
powershell -ExecutionPolicy Bypass -File .\scripts\install.ps1
powershell -ExecutionPolicy Bypass -File .\scripts\install.ps1 -Symlink
powershell -ExecutionPolicy Bypass -File .\scripts\install.ps1 -All
```

---

## 📚 Estrutura, Base Bibliográfica & Licença

- Consulte [ESTRUTURA.md](ESTRUTURA.md) para a árvore completa da v3.0.0.
- A base de 14 livros em `agent-rules-books/` é carregada sob demanda via [references/books-routing.md](references/books-routing.md) (apenas `.nano.md` < 50 linhas) com fallback silencioso para [references/engineering-rules.md](references/engineering-rules.md).
- Skill distribuída sob licença **Apache-2.0** (100% portável, zero segredos ou metadados corporativos).
