# 📦 Estrutura da Skill `brutal-crafter` (v3.0.0 — Progressive Disclosure)

Arquitetura modular sob demanda: o núcleo (`SKILL.md`, < 120 linhas) atua como roteador, guardrails e contrato central, carregando workflows, integrações, referências e templates apenas quando acionados.

---

## 🗂️ Árvore de Arquivos

```text
brutal-crafter/
├── SKILL.md                         # Core enxuto (100 linhas): Persona, Paths, Topo Determinístico,
│                                    # Roteador dos 3 Comandos, Segurança/Hard-Blocks e Rodapé Zero-Placeholder
├── workflows/                       # Carregados sob demanda por comando
│   ├── bc-x.md                      # /bc-x (Auditoria Proof-of-Failure, P0-P3, --diff)
│   ├── bc-craft.md                  # /bc-craft (4 Pilares + IN/OUT + Mini-ADR + 6 Eixos no -d + Tasks EARS)
│   ├── bc-dev-human.md              # /bc-dev (Modo Pessoa, --dry, --resume)
│   └── bc-dev-auto.md               # /bc-dev --auto (Modo Agêntico 6 etapas + Circuit Breaker + DoD)
├── integrations/
│   └── jira-mcp.md                  # Carregado SOMENTE com -j, --allow-jira ou chave Jira (PROJ-123)
├── references/
│   ├── engineering-rules.md         # Regras por stack + concorrência + resiliência + gotchas + checklist pré-merge
│   └── books-routing.md             # Roteamento sob demanda para [RULES_BOOKS_DIR]/*.nano.md com fallback
├── templates/
│   ├── 00-audit.tpl.md
│   ├── 01-plan.tpl.md
│   ├── 02-tasks.tpl.md
│   ├── 03-dev-log.tpl.md
│   └── jira.example.json            # Esquema portável sem segredos/IDs corporativos
├── skills/                          # Wrappers enxutos para autocomplete (/bc-x, /bc-craft, /bc-dev)
│   ├── bc-x/SKILL.md
│   ├── bc-craft/SKILL.md
│   └── bc-dev/SKILL.md
├── commands/                        # Comandos .toml para Gemini CLI / Antigravity CLI
│   ├── bc-x.toml
│   ├── bc-craft.toml
│   ├── bc-dev.toml
│   └── brutal-crafter.toml
├── .opencode/command/               # Comandos slash nativos para OpenCode
│   ├── bc-x.md
│   ├── bc-craft.md
│   ├── bc-dev.md
│   └── brutal-crafter.md
├── agent-rules-books/               # Base opcional de 14 livros (.nano.md) com fallback silencioso
├── scripts/
│   ├── install.sh                   # Instalador Linux / macOS / WSL
│   └── install.ps1                  # Instalador Windows (PowerShell)
├── README.md
└── ESTRUTURA.md
```

---

## 📁 Workspace Gerado no Repositório Alvo

```text
.docs/brutal-crafter/
├── .active                          # Apenas o slug ativo (ex: 20261208-webhook-pix)
├── jira.local.json                  # (gitignored) Metadados locais do Jira
└── YYYYMMDD-<slug>/
    ├── 00-audit.md                  # Saída do /bc-x
    ├── 01-plan.md                   # Saída do /bc-craft
    ├── 02-tasks.md                  # Checklist único: [ ], [x], [!]
    └── 03-dev-log.md                # Saída do /bc-dev (evidências reais + Matriz DoD + Veredito Binário)
```
