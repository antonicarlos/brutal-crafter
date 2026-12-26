#!/usr/bin/env bash
# ==============================================================================
# brutal-crafter v3.0.0 - Script de Instalação Universal (Linux / macOS)
# ==============================================================================
# Instala a arquitetura modular (Progressive Disclosure):
# - SKILL.md, workflows/, integrations/, references/, templates/, agent-rules-books/
# - Comandos oficiais: /bc-x, /bc-craft, /bc-dev e /brutal-crafter
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [[ -f "$SCRIPT_DIR/SKILL.md" ]]; then
  REPO_ROOT="$SCRIPT_DIR"
else
  REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
fi

SKILL_NAME="brutal-crafter"
SUB_COMMANDS=("bc-x" "bc-craft" "bc-dev")
LEGACY_COMMANDS=("bc-plan" "bc-task")
MODULAR_DIRS=("workflows" "integrations" "references" "templates")

C_RESET='\033[0m'
C_RED='\033[0;31m'
C_GREEN='\033[0;32m'
C_YELLOW='\033[1;33m'
C_CYAN='\033[0;36m'
C_BOLD='\033[1m'

info()    { echo -e "${C_CYAN}ℹ [INFO]${C_RESET} $*"; }
success() { echo -e "${C_GREEN}✔ [SUCESSO]${C_RESET} $*"; }
warn()    { echo -e "${C_YELLOW}⚠ [AVISO]${C_RESET} $*"; }
error()   { echo -e "${C_RED}✖ [ERRO]${C_RESET} $*" >&2; }

show_help() {
  echo -e "${C_BOLD}Uso:${C_RESET} ./scripts/install.sh [OPÇÕES]"
  echo ""
  echo -e "${C_BOLD}Comandos Oficiais Registrados (v3.0.0):${C_RESET}"
  echo -e "  /bc-x                  Auditoria Proof-of-Failure (P0-P3) com --diff e 00-audit.md"
  echo -e "  /bc-craft              Plano 4 Pilares + Tasks EARS em disco + Jira idempotente (-j) + --status"
  echo -e "  /bc-dev                Execução real com testes (padrão), --dry, Modo Agêntico (--auto) e --resume"
  echo -e "  /brutal-crafter        Orquestrador principal (Progressive Disclosure)"
  echo ""
  echo -e "${C_BOLD}Opções de Alvo (Agentes):${C_RESET}"
  echo -e "  -a, --all              Instala em todos os agentes suportados"
  echo -e "  -g, --gemini, --antigravity"
  echo -e "                         Instala no Google Antigravity e Gemini CLI (~/.antigravity, ~/.gemini)"
  echo -e "  -c, --claude           Instala no Claude Code (~/.claude/skills)"
  echo -e "  -o, --opencode         Instala no OpenCode (~/.config/opencode/skills e command)"
  echo -e "  --codex                Instala no OpenAI Codex / OpenDevin (~/.codex/skills)"
  echo -e "  -p, --project, --local Instala no projeto ativo (.cursorrules, CLAUDE.md, .github, .opencode)"
  echo -e "  --cursor               Configura regras para Cursor AI (.cursorrules e .cursor/rules)"
  echo -e "  --windsurf             Configura regras para Windsurf (.windsurfrules local)"
  echo -e "  --copilot              Configura instruções para GitHub Copilot (.github/copilot-instructions.md)"
  echo -e "  --cline, --roo         Configura regras para Cline / Roo Code (.clinerules local)"
  echo -e "  --aider                Configura diretrizes para Aider (CONVENTIONS.md local)"
  echo -e "  --continue             Configura prompt para Continue.dev (.continue/prompts local)"
  echo -e "  -t, --target <PATH>    Instala em diretório customizado"
  echo ""
  echo -e "${C_BOLD}Modos de Instalação:${C_RESET}"
  echo -e "  -s, --symlink          Cria links simbólicos (ideal para desenvolvimento da skill)"
  echo -e "  --copy                 Cópia física limpa dos módulos essenciais (padrão)"
  echo -e "  -u, --uninstall        Desinstala a skill e comandos dos agentes selecionados"
  echo -e "  --doctor               Valida integridade da skill, .gitignore, SKILL.md e trackers"
  echo -e "  -h, --help             Exibe esta ajuda"
}

run_doctor() {
  local fail=0
  if [[ ! -f "$REPO_ROOT/SKILL.md" ]]; then
    error "SKILL.md | Ausente em $REPO_ROOT | Restaurar SKILL.md na raiz"
    fail=1
  else
    local lines
    lines=$(wc -l < "$REPO_ROOT/SKILL.md")
    if (( lines >= 120 )); then
      error "SKILL.md | $lines linhas (limite < 120) | Enxugar SKILL.md delegando para workflows/references"
      fail=1
    else
      success "SKILL.md OK ($lines linhas)"
    fi
  fi

  for dir in "${MODULAR_DIRS[@]}"; do
    if [[ ! -d "$REPO_ROOT/$dir" ]]; then
      error "$dir | Diretório obrigatório ausente | Restaurar $dir/"
      fail=1
    fi
  done

  if [[ -f "$REPO_ROOT/.gitignore" ]]; then
    for pat in ".docs/brutal-crafter/" "jira.local.json"; do
      if ! grep -qF "$pat" "$REPO_ROOT/.gitignore"; then
        error ".gitignore | Padrão obrigatório ausente: $pat | Adicionar $pat em .gitignore"
        fail=1
      fi
    done
  else
    error ".gitignore | Arquivo ausente | Criar .gitignore protegendo .docs/brutal-crafter/ e jira.local.json"
    fail=1
  fi

  local extra_skills
  extra_skills=$(find "$REPO_ROOT" -mindepth 2 -name 'SKILL.md' | grep -Ev "$REPO_ROOT/skills/bc-(x|craft|dev)/SKILL\.md$" || true)
  if [[ -n "$extra_skills" ]]; then
    error "SKILL.md | Arquivos duplicados encontrados: $extra_skills | Remover ou renomear para INDEX.md"
    fail=1
  fi

  if (( fail != 0 )); then
    exit 1
  fi
  success "brutal-crafter --doctor: OK (arquitetura, .gitignore e escopo de SKILL.md saudáveis)"
  exit 0
}

validate_source() {
  if [[ ! -f "$REPO_ROOT/SKILL.md" ]]; then
    error "SKILL.md não encontrado em $REPO_ROOT!"
    exit 1
  fi
  for dir in "${MODULAR_DIRS[@]}"; do
    if [[ ! -d "$REPO_ROOT/$dir" ]]; then
      error "Diretório modular obrigatório ausente: $REPO_ROOT/$dir"
      exit 1
    fi
  done
  if [[ ! -d "$REPO_ROOT/agent-rules-books" ]]; then
    warn "agent-rules-books/ não encontrado. A skill usará fallback silencioso para references/engineering-rules.md."
  fi
}

copy_modular_payload() {
  local dest="$1"
  mkdir -p "$dest"
  cp "$REPO_ROOT/SKILL.md" "$dest/"
  for dir in "${MODULAR_DIRS[@]}"; do
    mkdir -p "$dest/$dir"
    cp -R "$REPO_ROOT/$dir/." "$dest/$dir/"
  done
  if [[ -d "$REPO_ROOT/agent-rules-books" ]]; then
    mkdir -p "$dest/agent-rules-books"
    cp -R "$REPO_ROOT/agent-rules-books/." "$dest/agent-rules-books/"
  fi
}

install_skill_suite() {
  local base_dir="$1"
  local use_symlink="$2"

  mkdir -p "$base_dir"

  # Remove comandos legados da v2.x se presentes
  for legacy in "${LEGACY_COMMANDS[@]}"; do
    if [[ -L "$base_dir/$legacy" ]] || [[ -e "$base_dir/$legacy" ]]; then
      rm -rf "${base_dir:?}/${legacy:?}"
      info "Comando legado removido: $base_dir/$legacy"
    fi
  done

  # 1. Skill principal: brutal-crafter
  local main_target="$base_dir/$SKILL_NAME"
  if [[ -L "$main_target" ]] || [[ -e "$main_target" ]]; then
    rm -rf "$main_target"
  fi

  if [[ "$use_symlink" == "true" ]]; then
    ln -sfn "$REPO_ROOT" "$main_target"
    success "Skill principal vinculada via symlink: $main_target"
  else
    copy_modular_payload "$main_target"
    [[ -d "$REPO_ROOT/commands" ]] && cp -R "$REPO_ROOT/commands" "$main_target/"
    [[ -f "$REPO_ROOT/README.md" ]] && cp "$REPO_ROOT/README.md" "$main_target/"
    [[ -f "$REPO_ROOT/LICENSE" ]] && cp "$REPO_ROOT/LICENSE" "$main_target/"
    ln -sfn "SKILL.md" "$main_target/CLAUDE.md" 2>/dev/null || cp "$main_target/SKILL.md" "$main_target/CLAUDE.md"
    ln -sfn "SKILL.md" "$main_target/.cursorrules" 2>/dev/null || cp "$main_target/SKILL.md" "$main_target/.cursorrules"
    success "Skill principal copiada (modular v3.0.0): $main_target"
  fi

  # 2. Wrappers dedicados dos 3 comandos oficiais (/bc-x, /bc-craft, /bc-dev)
  for cmd in "${SUB_COMMANDS[@]}"; do
    local cmd_target="$base_dir/$cmd"
    if [[ -L "$cmd_target" ]] || [[ -e "$cmd_target" ]]; then
      rm -rf "$cmd_target"
    fi

    if [[ "$use_symlink" == "true" ]]; then
      ln -sfn "$REPO_ROOT/skills/$cmd" "$cmd_target"
      success "Comando /$cmd registrado via symlink: $cmd_target"
    else
      mkdir -p "$cmd_target"
      cp "$REPO_ROOT/skills/$cmd/SKILL.md" "$cmd_target/"
      success "Comando /$cmd registrado: $cmd_target"
    fi
  done
}

uninstall_skill_suite() {
  local base_dir="$1"
  for item in "$SKILL_NAME" "${SUB_COMMANDS[@]}" "${LEGACY_COMMANDS[@]}"; do
    local target="$base_dir/$item"
    if [[ -L "$target" ]] || [[ -e "$target" ]]; then
      rm -rf "$target"
      success "Removido: $target"
    fi
  done
}

install_project_local() {
  local use_symlink="$1"
  local target_pwd
  target_pwd="$(pwd)"

  info "Instalando no projeto ativo ($target_pwd)..."
  mkdir -p "$target_pwd/.github" "$target_pwd/.opencode/skills" "$target_pwd/.opencode/command"

  if [[ "$use_symlink" == "true" ]]; then
    ln -sfn "$REPO_ROOT/SKILL.md" "$target_pwd/.cursorrules"
    ln -sfn "$REPO_ROOT/SKILL.md" "$target_pwd/CLAUDE.md"
    ln -sfn "$REPO_ROOT/SKILL.md" "$target_pwd/.github/copilot-instructions.md"
    ln -sfn "$REPO_ROOT" "$target_pwd/.opencode/skills/$SKILL_NAME"
    for f in "$REPO_ROOT/.opencode/command"/*.md; do
      [[ -f "$f" ]] && ln -sfn "$f" "$target_pwd/.opencode/command/$(basename "$f")"
    done
    success "Symlinks v3.0.0 criados no projeto ativo (.cursorrules, CLAUDE.md, .github, .opencode)."
  else
    cp "$REPO_ROOT/SKILL.md" "$target_pwd/.cursorrules"
    cp "$REPO_ROOT/SKILL.md" "$target_pwd/CLAUDE.md"
    cp "$REPO_ROOT/SKILL.md" "$target_pwd/.github/copilot-instructions.md"
    copy_modular_payload "$target_pwd/.opencode/skills/$SKILL_NAME"
    cp -R "$REPO_ROOT/.opencode/command/." "$target_pwd/.opencode/command/"
    success "Cópia limpa v3.0.0 realizada no projeto ativo."
  fi
}

install_cursor_rule() {
  local use_symlink="$1"
  local target_pwd
  target_pwd="$(pwd)"

  if [[ "$use_symlink" == "true" ]]; then
    ln -sfn "$REPO_ROOT/SKILL.md" "$target_pwd/.cursorrules"
  else
    cp "$REPO_ROOT/SKILL.md" "$target_pwd/.cursorrules"
  fi

  local cursor_global_dir="$HOME/.cursor/rules"
  local cursor_local_dir="$target_pwd/.cursor/rules"
  local target_file=""

  if [[ -d "$cursor_global_dir" ]] || [[ ! -d "$target_pwd/.cursor" ]]; then
    mkdir -p "$cursor_global_dir"
    target_file="$cursor_global_dir/brutal-crafter.mdc"
  else
    mkdir -p "$cursor_local_dir"
    target_file="$cursor_local_dir/brutal-crafter.mdc"
  fi

  cat > "$target_file" << EOF
---
description: brutal-crafter v3.0.0 - Engenharia pragmática (Progressive Disclosure), Proof-of-Failure e Modo Agêntico
globs: *
alwaysApply: true
---

# Brutal Crafter v3.0.0

- Comandos oficiais: \`/bc-x\` (Auditoria), \`/bc-craft\` (Plano 4 Pilares + Tasks EARS + Jira), \`/bc-dev\` (Execução real, \`--dry\`, \`--auto\`, \`--resume\`).
- Flags de segurança: \`--allow-db\`, \`--allow-git\`, \`--allow-push\`, \`--allow-jira\` (seguro por padrão).
- Diretório da skill (\`[SKILL_DIR]\`): \`$REPO_ROOT\`
EOF
  success "Regra Cursor v3.0.0 gerada: $target_file"
}

install_windsurf_rule() {
  local target_file
  target_file="$(pwd)/.windsurfrules"
  if [[ -f "$target_file" ]] && grep -q "brutal-crafter" "$target_file"; then
    info "Regra Windsurf já presente em $target_file"
  else
    cat >> "$target_file" << EOF

# --- brutal-crafter v3.0.0 ---
# Comandos: /bc-x, /bc-craft, /bc-dev (--dry, --auto, --resume, --allow-*)
# Skill dir: $REPO_ROOT
EOF
    success "Regra Windsurf adicionada a: $target_file"
  fi
}

install_copilot_rule() {
  local use_symlink="$1"
  local target_pwd
  target_pwd="$(pwd)"
  mkdir -p "$target_pwd/.github"
  if [[ "$use_symlink" == "true" ]]; then
    ln -sfn "$REPO_ROOT/SKILL.md" "$target_pwd/.github/copilot-instructions.md"
  else
    cp "$REPO_ROOT/SKILL.md" "$target_pwd/.github/copilot-instructions.md"
  fi
  success "Instruções Copilot v3.0.0 configuradas (.github/copilot-instructions.md)"
}

install_cline_rule() {
  local target_file
  target_file="$(pwd)/.clinerules"
  if [[ -f "$target_file" ]] && grep -q "brutal-crafter" "$target_file"; then
    info "Regra Cline/Roo já presente em $target_file"
  else
    cat >> "$target_file" << EOF

# --- brutal-crafter v3.0.0 ---
# Comandos: /bc-x, /bc-craft, /bc-dev (--dry, --auto, --resume, --allow-*)
# Workspace: .docs/brutal-crafter/YYYYMMDD-<slug>/
EOF
    success "Regra Cline/Roo adicionada a: $target_file"
  fi
}

install_aider_rule() {
  local target_file
  target_file="$(pwd)/CONVENTIONS.md"
  if [[ -f "$target_file" ]] && grep -q "brutal-crafter" "$target_file"; then
    info "Diretrizes Aider já presentes em $target_file"
  else
    cat >> "$target_file" << 'EOF'

# brutal-crafter v3.0.0 - Diretrizes de Engenharia (Aider)
- Comandos oficiais: /bc-x (auditoria Proof-of-Failure), /bc-craft (plano + tasks EARS), /bc-dev (execução real, --dry, --auto, --resume).
- Princípios: Good Taste, Never Break Userspace, YAGNI, APOSD, DDIA, Release It! e DDD.
EOF
    success "Diretrizes Aider adicionadas a: $target_file"
  fi
}

install_continue_rule() {
  local target_dir
  target_dir="$(pwd)/.continue/prompts"
  mkdir -p "$target_dir"
  local target_file="$target_dir/brutal-crafter.prompt"
  cat > "$target_file" << 'EOF'
---
name: brutal-crafter
description: Engenharia pragmática ponta a ponta v3.0.0 (Progressive Disclosure)
---
<system>
Você é o Brutal Crafter v3.0.0: Arquiteto de Software e Engenheiro Principal Sênior (30+ anos de trincheira).
Aplique Topo Determinístico, 4 Pilares, estilo ADHD e segurança granular.
Comandos oficiais: /bc-x, /bc-craft, /bc-dev (--dry, --auto, --resume, --allow-db, --allow-git, --allow-push, --allow-jira).
</system>

{{{ input }}}
EOF
  success "Prompt Continue.dev v3.0.0 gerado: $target_file"
}

OPT_ALL=false
OPT_GEMINI=false
OPT_CLAUDE=false
OPT_OPENCODE=false
OPT_CODEX=false
OPT_PROJECT=false
OPT_CURSOR=false
OPT_WINDSURF=false
OPT_COPILOT=false
OPT_CLINE=false
OPT_AIDER=false
OPT_CONTINUE=false
OPT_SYMLINK=false
OPT_UNINSTALL=false
OPT_TARGET=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    -a|--all) OPT_ALL=true; shift ;;
    -g|--gemini|--antigravity) OPT_GEMINI=true; shift ;;
    -c|--claude) OPT_CLAUDE=true; shift ;;
    -o|--opencode) OPT_OPENCODE=true; shift ;;
    --codex) OPT_CODEX=true; shift ;;
    -p|--project|--local) OPT_PROJECT=true; shift ;;
    --cursor) OPT_CURSOR=true; shift ;;
    --windsurf) OPT_WINDSURF=true; shift ;;
    --copilot) OPT_COPILOT=true; shift ;;
    --cline|--roo) OPT_CLINE=true; shift ;;
    --aider) OPT_AIDER=true; shift ;;
    --continue) OPT_CONTINUE=true; shift ;;
    -s|--symlink) OPT_SYMLINK=true; shift ;;
    --copy) OPT_SYMLINK=false; shift ;;
    -t|--target) OPT_TARGET="$2"; shift 2 ;;
    -u|--uninstall) OPT_UNINSTALL=true; shift ;;
    --doctor) run_doctor ;;
    -h|--help) show_help; exit 0 ;;
    *) error "Opção desconhecida: $1"; show_help; exit 1 ;;
  esac
done

if [[ "$OPT_ALL" == "false" && "$OPT_GEMINI" == "false" && "$OPT_CLAUDE" == "false" && "$OPT_OPENCODE" == "false" && "$OPT_CODEX" == "false" && "$OPT_PROJECT" == "false" && "$OPT_CURSOR" == "false" && "$OPT_WINDSURF" == "false" && "$OPT_COPILOT" == "false" && "$OPT_CLINE" == "false" && "$OPT_AIDER" == "false" && "$OPT_CONTINUE" == "false" && -z "$OPT_TARGET" ]]; then
  { [[ -d "$HOME/.antigravity" ]] || [[ -d "$HOME/.gemini" ]]; } && OPT_GEMINI=true
  [[ -d "$HOME/.claude" ]] && OPT_CLAUDE=true
  { [[ -d "$HOME/.config/opencode" ]] || [[ -d "$HOME/.opencode" ]]; } && OPT_OPENCODE=true
  [[ -d "$HOME/.codex" ]] && OPT_CODEX=true

  if [[ "$OPT_GEMINI" == "false" && "$OPT_CLAUDE" == "false" && "$OPT_OPENCODE" == "false" ]]; then
    OPT_GEMINI=true
    OPT_CLAUDE=true
    OPT_OPENCODE=true
  fi
fi

if [[ "$OPT_ALL" == "true" ]]; then
  OPT_GEMINI=true; OPT_CLAUDE=true; OPT_OPENCODE=true; OPT_CODEX=true
  OPT_PROJECT=true; OPT_CURSOR=true; OPT_WINDSURF=true; OPT_COPILOT=true
  OPT_CLINE=true; OPT_AIDER=true; OPT_CONTINUE=true
fi

echo -e "${C_BOLD}🧠 brutal-crafter v3.0.0 - Instalador Universal (Linux / macOS)${C_RESET}"
echo -e "=================================================================="
validate_source

if [[ "$OPT_UNINSTALL" == "true" ]]; then
  warn "Iniciando desinstalação do brutal-crafter..."
  if [[ "$OPT_GEMINI" == "true" ]]; then
    uninstall_skill_suite "$HOME/.antigravity/skills"
    uninstall_skill_suite "$HOME/.gemini/skills"
    uninstall_skill_suite "$HOME/.gemini/antigravity-cli/skills"
  fi
  [[ "$OPT_CLAUDE" == "true" ]] && uninstall_skill_suite "$HOME/.claude/skills"
  if [[ "$OPT_OPENCODE" == "true" ]]; then
    uninstall_skill_suite "$HOME/.config/opencode/skills"
    uninstall_skill_suite "$HOME/.opencode/skills"
  fi
  [[ "$OPT_CODEX" == "true" ]] && uninstall_skill_suite "$HOME/.codex/skills"
  [[ -n "$OPT_TARGET" ]] && uninstall_skill_suite "$OPT_TARGET"
  success "Desinstalação concluída."
  exit 0
fi

info "Modo de deploy: $(if [[ "$OPT_SYMLINK" == "true" ]]; then echo "Symlink (Desenvolvimento)"; else echo "Cópia Limpa Modular"; fi)"

if [[ "$OPT_GEMINI" == "true" ]]; then
  info "Instalando para Google Antigravity & Gemini CLI..."
  install_skill_suite "$HOME/.antigravity/skills" "$OPT_SYMLINK"
  install_skill_suite "$HOME/.gemini/skills" "$OPT_SYMLINK"
  install_skill_suite "$HOME/.gemini/antigravity-cli/skills" "$OPT_SYMLINK"
  if [[ -d "$HOME/.gemini/commands" ]]; then
    rm -f "$HOME/.gemini/commands/bc-plan.toml" "$HOME/.gemini/commands/bc-task.toml"
    cp -R "$REPO_ROOT/commands/." "$HOME/.gemini/commands/"
  fi
fi

if [[ "$OPT_CLAUDE" == "true" ]]; then
  info "Instalando para Claude Code..."
  install_skill_suite "$HOME/.claude/skills" "$OPT_SYMLINK"
fi

if [[ "$OPT_OPENCODE" == "true" ]]; then
  info "Instalando para OpenCode..."
  install_skill_suite "$HOME/.config/opencode/skills" "$OPT_SYMLINK"
  if [[ -d "$REPO_ROOT/.opencode/command" ]]; then
    mkdir -p "$HOME/.config/opencode/command"
    rm -f "$HOME/.config/opencode/command/bc-plan.md" "$HOME/.config/opencode/command/bc-task.md"
    cp -R "$REPO_ROOT/.opencode/command/." "$HOME/.config/opencode/command/"
  fi
  [[ -d "$HOME/.opencode" ]] && install_skill_suite "$HOME/.opencode/skills" "$OPT_SYMLINK"
fi

if [[ "$OPT_CODEX" == "true" ]]; then
  info "Instalando para OpenAI Codex / OpenDevin..."
  install_skill_suite "$HOME/.codex/skills" "$OPT_SYMLINK"
fi

[[ "$OPT_PROJECT" == "true" ]] && install_project_local "$OPT_SYMLINK"
[[ "$OPT_CURSOR" == "true" ]] && install_cursor_rule "$OPT_SYMLINK"
[[ "$OPT_WINDSURF" == "true" ]] && install_windsurf_rule
[[ "$OPT_COPILOT" == "true" ]] && install_copilot_rule "$OPT_SYMLINK"
[[ "$OPT_CLINE" == "true" ]] && install_cline_rule
[[ "$OPT_AIDER" == "true" ]] && install_aider_rule
[[ "$OPT_CONTINUE" == "true" ]] && install_continue_rule
[[ -n "$OPT_TARGET" ]] && install_skill_suite "$OPT_TARGET" "$OPT_SYMLINK"

echo -e "=================================================================="
success "brutal-crafter v3.0.0 instalado com sucesso."
echo -e "${C_BOLD}Comandos oficiais:${C_RESET}"
echo -e "  ${C_CYAN}/bc-x${C_RESET} [-s|-d] [--diff] [caminho]          (Auditoria Proof-of-Failure)"
echo -e "  ${C_CYAN}/bc-craft${C_RESET} [-s|-d] [-j] [--status]         (Plano + Tasks EARS + Jira idempotente)"
echo -e "  ${C_CYAN}/bc-dev${C_RESET} [--dry|--auto|--resume] [--allow-*] (Execução real com testes e Matriz DoD)"
echo -e "  ${C_CYAN}/brutal-crafter${C_RESET}                           (Orquestrador principal)"
