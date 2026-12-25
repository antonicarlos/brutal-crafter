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

## 🧭 Como Funciona em 30 Segundos

A `brutal-crafter` reduz todo o fluxo de engenharia — da auditoria até o código testado — a **3 comandos oficiais** que compartilham o mesmo workspace em `.docs/brutal-crafter/YYYYMMDD-<slug>/`:

```mermaid
flowchart LR
    A["/bc-x\nAuditoria Proof-of-Failure"] -->|00-audit.md| B["/bc-craft\nPlano + Tasks EARS"]
    B -->|01-plan.md + 02-tasks.md| C["/bc-dev\nModo Pessoa (1 task)\nou --auto (ponta a ponta)"]
    C -->|03-dev-log.md + Matriz DoD| D["✅ FINALIZADO\nPronto para PR"]
```

- **Sem rodeios (ADHD Ready):** toda resposta abre com uma ação executável imediata e fecha com um bloco `bash` **pronto para copiar e colar** (zero placeholders para preencher na mão).
- **Ritmo sob demanda (`-s` vs `-d`):** se você não informar flag, roda em `-s` (rápido). Se quiser aprofundar depois, basta responder `-d` no chat.
- **Invocação vazia:** chamar `/bc-x`, `/bc-craft` ou `/brutal-crafter` sem argumentos exibe um seletor rápido (`-s` vs `-d`); chamar `/bc-dev` vazio mostra o progresso da feature ativa e o comando exato da próxima task.

---

## ⚡ Guia Completo dos Comandos

### 1. `/bc-x` — Auditoria Técnica (*Proof-of-Failure*)

**Quando usar:** antes de mexer num legado perigoso, para caçar vazamento de conexão/timeout/race condition num módulo específico, ou para revisar suas próprias alterações antes de abrir PR.

**O que faz:**
1. Faz inspeção nativa focada (conexões de banco, configs, controllers, workers, consumers ou apenas o `git diff`).
2. Aplica o gate **Proof-of-Failure**: proibido inventar risco genérico — todo achado exige `arquivo:linha`, trecho real e mecanismo concreto de falha em produção.
3. Classifica cada risco de **`P0`** (queda/corrupção imediata) até **`P3`** (higiene).
4. Salva o relatório em `.docs/brutal-crafter/YYYYMMDD-<slug>/00-audit.md` e entrega no rodapé o comando pronto para corrigir o pior risco.

| Flag / Argumento | O Que Muda |
| :--- | :--- |
| **`-s`** *(padrão)* | Retorna apenas o **Top 5 riscos críticos** que podem derrubar produção. |
| **`-d`** | Mapa de dependências, inventário categorizado e plano sequenciado com estimativas. |
| **`--diff`** | Audita **somente** suas alterações locais (`git diff`) em vez do repositório inteiro. |
| **`[caminho]`** | Restringe a varredura a uma pasta ou arquivo *(combinável com `--diff`)*. |

```bash
# Auditar só o que você alterou antes de abrir PR
/bc-x --diff

# Auditar alterações locais apenas dentro do módulo de Billing
/bc-x -s --diff src/Billing

# Raio-X profundo de um serviço legado inteiro
/bc-x -d src/LegacyWorker
```

---

### 2. `/bc-craft` — Planejamento Arquitetural + Quebra em Tasks

**Quando usar:** você tem uma demanda em texto livre ou um card do Jira (`PROJ-123`) e quer sair com arquitetura validada e tarefas atômicas salvas em disco, prontas para codar.

**O que faz (em sequência):**
1. Se receber uma chave Jira (`PROJ-123`), lê título, descrição, comentários e critérios de aceite via Jira MCP.
2. Monta o **Planejamento Arquitetural**: 4 Pilares (*Problema Real, Solução Recomendada, Riscos, Evolução*) + tabela `✅ IN SCOPE` vs `❌ OUT OF SCOPE` + Mini-ADR (alternativas descartadas via YAGNI).
3. Grava **`01-plan.md`** em disco e atualiza `.active`.
4. Quebra o plano em tarefas atômicas com arquivos-alvo, dependências, comando de teste e critérios **EARS** (`WHEN / WHILE / IF...THEN`).
5. Grava **`02-tasks.md`** em disco e apresenta **Plano ➔ Tasks ➔ Bloco Copy-Paste** na tela.

| Flag | O Que Muda |
| :--- | :--- |
| **`-s`** *(padrão)* | **Modo Quick (< 1 min):** plano enxuto + **teto rígido de 5 tasks** (Wave 1). Se a demanda for maior, joga o restante em `Wave 2 — Backlog` e avisa para responder `-d`. |
| **`-d`** | **Modo Deep Forense:** **sem teto artificial de 5 tasks** (organizado em Fases de até 5 tasks), com contratos, Mermaid, EARS exaustivo e avaliação obrigatória dos **6 Eixos de Pontos Cegos** *(Zero-Downtime, Concorrência/Outbox, Dados Legados, Segurança/PII, Observabilidade/Rollback, Edge Cases)*. Cada eixo vira task real ou `N/A — justificativa`. |
| **`-j`** | Cria os cards no Jira MCP de forma **100% idempotente**: pula tasks que já possuem `[PROJ-XXXX]` e salva `02-tasks.md` a cada card criado (*checkpoint incremental*). |
| **`--status`** | Exibe o painel compacto de progresso (`X/Y`), estado de cada task e o próximo comando pronto. |

> **Upgrade sem retrabalho:** rodou `-s` e viu que o buraco é mais fundo? Responda apenas `-d`. A skill evolui `01-plan.md` e `02-tasks.md` **preservando chaves Jira `[PROJ-XXXX]` e tasks já marcadas `- [x]`**.

```bash
# Planejar rápido + gerar tasks em disco
/bc-craft -s "Webhook Pix com idempotência e Outbox"

# Ler card do Jira, fazer análise forense (-d) e já sincronizar subtasks (-j)
/bc-craft -d -j PROJ-123

# Ver progresso da feature ativa
/bc-craft --status
```

---

### 3. `/bc-dev` — Execução Real (Modo Pessoa ou Modo Agêntico)

**Quando usar:** para implementar código, migrations seguras e testes automatizados guiados pelo `02-tasks.md`. **Executar é o padrão** (não precisa de flag `-e`).

O `/bc-dev` opera em **3 modos** usando o mesmo checklist em `02-tasks.md` (`[ ]` Pendente | `[x]` Validada | `[!]` Travada):

#### A. Modo Pessoa (1 task por vez — padrão)
1. Lê `01-plan.md` e o bloco da `TASK-XX` em `02-tasks.md`.
2. Roda o **Pre-Flight Gate** (verifica dependências, `git status` e travas de segurança).
3. Implementa código, gera script de rollback antes de qualquer migration e escreve testes mapeados 1-para-1 aos critérios `EARS-XX`.
4. Roda build e testes **de verdade** no terminal. Só marca `- [x]` e registra em `03-dev-log.md` se passar 100%; se falhar, marca `- [!]` com erro em linha única.

#### B. Modo Agêntico (`--auto` — ponta a ponta com freio de mão)
Executa automaticamente um pipeline de **6 etapas**:
1. **Ingestão & Gate de Ambiguidade:** lê o card Jira ou texto; se faltar regra crítica de negócio, **pausa** com no máximo 3 perguntas bloqueantes (nunca inventa regra).
2. **Reconhecimento & Pre-Flight:** lê apenas os módulos impactados e verifica se o `git status` está limpo.
3. **Craft Automático:** gera `01-plan.md` e `02-tasks.md` em disco (respeitando `-s` ou `-d`).
4. **Loop com Circuit Breaker:** executa task por task com testes reais. Se a mesma task falhar **3 vezes seguidas**, aborta o loop, marca `- [!]` e devolve o controle ao humano.
5. **Auditoria Independente (DoD):** roda a suíte afetada, audita `git diff --stat` e preenche a **Matriz de Rastreabilidade** (*Card ➔ EARS ➔ Teste PASS*) em `03-dev-log.md`.
6. **Veredito Binário:** declara **`✅ FINALIZADO`** (100% verde) ou **`⚠️ BLOQUEADO / PARCIAL`** com resumo pronto para o PR.

#### C. Retomada Híbrida (`--auto --resume`)
Permite misturar os dois mundos livremente: faça a `TASK-01` crítica no **Modo Pessoa** (ou na mão, marcando `[x]` no `.md`) e rode `/bc-dev --auto --resume` — o agente pula tudo que está `[x]` e conclui o restante até a Auditoria DoD.

| Flag | Categoria | O Que Faz |
| :--- | :--- | :--- |
| *(sem flags)* | Execução | Executa a task alterando apenas arquivos locais. Pede OK antes de DDL/migration. Nunca commita, dá push ou escreve no Jira. |
| **`--dry`** | Consultivo | Mostra plano de edição e snippets blindados **sem editar nenhum arquivo**. |
| **`--auto`** | Agêntico | Liga o pipeline autônomo de 6 etapas (aceita `-s` ou `-d`). |
| **`--resume`** | Retomada | Retoma do `.active` pulando tasks `[x]` e priorizando `[!]` ou `[ ]`. |
| **`--allow-db`** | Permissão | Libera migrations **aditivas/seguras** e seeds **apenas em banco estritamente local** (`localhost`/`127.0.0.1`/container; rollback gerado antes). |
| **`--allow-git`** | Permissão | Cria `feat/<slug>` se estiver em branch protegida, faz stage explícito **só** dos arquivos alterados (nunca `git add .` nem `.docs/`/`jira.local.json`/`.env`) e commita em Conventional Commits a cada task verde. |
| **`--allow-push`** | Permissão | Implica `--allow-git`. Libera `git push -u origin <feature-branch>` ao concluir a entrega (**última task no Modo Pessoa ou `--auto`**) **somente** com veredito `✅ FINALIZADO`. |
| **`--allow-jira`** | Permissão | Posta o resumo do `03-dev-log.md` como comentário no card do Jira ao finalizar. |

```bash
# Ver progresso atual e qual task executar agora
/bc-dev

# Só ver o plano e snippets antes de mexer no código
/bc-dev --dry TASK-01

# Modo Pessoa: executar TASK-01 liberando migration local e commit da task
/bc-dev TASK-01 --allow-db --allow-git

# Retomada Híbrida: deixar o agente terminar as tasks restantes e dar push se tudo ficar verde
/bc-dev --auto --resume --allow-git --allow-push

# Modo Agêntico completo direto de um card Jira (modo forense + comentário final no Jira)
/bc-dev --auto PROJ-123 -d --allow-git --allow-jira
```

---

### 4. `/brutal-crafter` — Orquestrador Livre

**Quando usar:** dúvidas rápidas de arquitetura, trade-offs ou modelagem sem abrir workspace em disco. Aplica as regras de `references/engineering-rules.md` (em `-s` ou `-d`) e roteia para `/bc-x`, `/bc-craft` ou `/bc-dev` quando virar ação.

```bash
/brutal-crafter -s "Outbox Pattern com Postgres ou fila direta para este webhook?"
```

---

## 📁 Workspace Isolado & Estado Compartilhado

Todo comando grava e lê da pasta da iniciativa ativa (sem misturar features diferentes do mesmo dia):

```text
.docs/brutal-crafter/
├── .active                  # Aponta o slug ativo (ex: 20261208-webhook-pix)
├── jira.local.json          # (gitignored) Metadados locais do Jira
└── YYYYMMDD-<slug>/
    ├── 00-audit.md          # Saída do /bc-x
    ├── 01-plan.md           # Saída do /bc-craft (4 Pilares + IN/OUT + Mini-ADR + 6 Eixos no -d)
    ├── 02-tasks.md          # Checklist único: - [ ] Pendente | - [x] Validada | - [!] Bloqueada
    └── 03-dev-log.md        # Saída do /bc-dev (evidências reais + Matriz DoD + Veredito Binário)
```

---

## 🚫 Hard-Blocks Absolutos (Nenhuma Flag Libera)

1. **Git destrutivo/branch protegida:** jamais executa `git push --force`, `git reset --hard`, `git checkout -- .`, nem commita/dá push direto em `main`, `master`, `develop` ou `prod`.
2. **Banco remoto & DDL destrutivo:** **nenhuma** migration ou comando destrutivo em banco remoto (`dev` compartilhado, `staging`, `prod`) sem confirmação digitada no chat. Mesmo em `localhost` com `--allow-db`, `DROP`, `TRUNCATE`, `DELETE` sem `WHERE` ou `ALTER` com perda de dados exigem confirmação explícita *(exceto rollback explicitamente solicitado)*.
3. **Jira:** nunca move card para *Done* automaticamente sem pedido explícito.
4. **Falso positivo:** nunca marca `- [x]` nem declara `✅ FINALIZADO` sem saída real de build e testes passando no terminal.

---

## 🔗 Configuração Portável do Jira MCP

Precedência estrita ao usar `-j` ou `--allow-jira` (se nenhuma fonte existir, aborta limpo preservando os arquivos locais):
1. Variáveis de ambiente (`JIRA_PROJECT`, `JIRA_ISSUE_TYPE`, `JIRA_ASSIGNEE_ID`, `JIRA_TEAM_ID`, `JIRA_COMPONENTS`, `JIRA_LABELS`, `JIRA_CUSTOM_FIELDS_JSON`)
2. `.docs/brutal-crafter/jira.local.json` *(adicione ao `.gitignore`)*
3. `~/.config/brutal-crafter/jira.json`

```bash
mkdir -p .docs/brutal-crafter
cp templates/jira.example.json .docs/brutal-crafter/jira.local.json
echo '.docs/brutal-crafter/jira.local.json' >> .gitignore
```

---

## 🛠️ Instalação Multiagente

O instalador copia núcleo, workflows, templates, wrappers `skills/bc-*` e `agent-rules-books/`, removendo comandos legados (`bc-plan`/`bc-task`):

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

<details>
<summary><strong>📌 Notas da Versão 3.0.0 & Breaking Changes (v2.3.0 ➔ v3.0.0)</strong></summary>

- **Progressive Disclosure:** `SKILL.md` reduzido para ~100 linhas carregando `workflows/`, `integrations/`, `references/` e `templates/` apenas sob demanda.
- **Wrappers Finos sem Drift (`skills/bc-*/SKILL.md`):** resolvem `[SKILL_DIR]` como diretório relativo ao wrapper, sem eager loading e sem execução de memória.
- **Breaking Changes:**
  - Removidos `/bc-plan`, `/bc-task` e aliases `/bt-*`, `/bc-pt`, `/bc-plantask`, `/bc-plan-task`.
  - `/bc-dev` agora executa por padrão (flag `-e` removida; use `--dry` para modo consultivo).
  - Arquivos soltos `tasks_DD-MM-YYYY.md` substituídos por workspaces isolados `.docs/brutal-crafter/YYYYMMDD-<slug>/`.
  - Removidos 100% dos IDs corporativos hardcoded (skill 100% portável sob `CC-BY-4.0`).

</details>

---

## 📚 Estrutura, Base Bibliográfica & Licença

- Consulte [ESTRUTURA.md](ESTRUTURA.md) para a árvore completa da v3.0.0.
- A base de 14 livros em `agent-rules-books/` é carregada sob demanda via [references/books-routing.md](references/books-routing.md) (apenas `.nano.md` < 50 linhas) com fallback silencioso para [references/engineering-rules.md](references/engineering-rules.md).
- Distribuída sob licença **CC-BY-4.0** (100% portável, zero segredos ou metadados corporativos).