<#
.SYNOPSIS
    brutal-crafter v3.0.0 - Script de Instalação Universal para Windows (PowerShell)

.DESCRIPTION
    Instala a arquitetura modular (Progressive Disclosure):
    - SKILL.md, workflows/, integrations/, references/, templates/, agent-rules-books/
    - Comandos oficiais: /bc-x, /bc-craft, /bc-dev e /brutal-crafter
#>

[CmdletBinding()]
param(
    [switch]$All,
    [switch]$Gemini,
    [switch]$Antigravity,
    [switch]$Claude,
    [switch]$OpenCode,
    [switch]$Codex,
    [switch]$Project,
    [switch]$Local,
    [switch]$Cursor,
    [switch]$Windsurf,
    [switch]$Copilot,
    [switch]$Cline,
    [switch]$Roo,
    [switch]$Aider,
    [switch]$Continue,
    [string]$Target = "",
    [switch]$Symlink,
    [switch]$Copy,
    [switch]$Uninstall,
    [switch]$Doctor,
    [switch]$Help
)

$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
if (Test-Path (Join-Path $ScriptDir "SKILL.md")) {
    $RepoRoot = $ScriptDir
} else {
    $RepoRoot = Split-Path -Parent $ScriptDir
}

$SkillName = "brutal-crafter"
$SubCommands = @("bc-x", "bc-craft", "bc-dev")
$LegacyCommands = @("bc-plan", "bc-task")
$ModularDirs = @("workflows", "integrations", "references", "templates")

function Write-Info($msg)    { Write-Host "i [INFO] $msg" -ForegroundColor Cyan }
function Write-Success($msg) { Write-Host "[OK] $msg" -ForegroundColor Green }
function Write-Warn($msg)    { Write-Host "[AVISO] $msg" -ForegroundColor Yellow }
function Write-Err($msg)     { Write-Host "[ERRO] $msg" -ForegroundColor Red }

function Show-HelpMessage {
    Write-Host @"
==================================================================
 brutal-crafter v3.0.0 - Instalador Universal Windows (PowerShell)
==================================================================

Uso:
  powershell -ExecutionPolicy Bypass -File .\scripts\install.ps1 [OPÇÕES]

Comandos Oficiais (v3.0.0):
  /bc-x                  Auditoria Proof-of-Failure (P0-P3) com --diff e 00-audit.md
  /bc-craft              Plano 4 Pilares + Tasks EARS em disco + Jira idempotente (-j) + --status
  /bc-dev                Execução real com testes (padrão), --dry, Modo Agêntico (--auto) e --resume
  /brutal-crafter        Orquestrador principal (Progressive Disclosure)

Opções:
  -All, -Gemini/-Antigravity, -Claude, -OpenCode, -Codex, -Project/-Local,
  -Cursor, -Windsurf, -Copilot, -Cline/-Roo, -Aider, -Continue,
  -Target <Caminho>, -Symlink, -Copy, -Uninstall, -Help
"@ -ForegroundColor Yellow
}

if ($Help) { Show-HelpMessage; exit 0 }
if ($Doctor) {
    $fail = $false
    $skillPath = Join-Path $RepoRoot "SKILL.md"
    if (-not (Test-Path $skillPath)) {
        Write-Err "SKILL.md | Ausente em $RepoRoot | Restaurar SKILL.md na raiz"
        $fail = $true
    } else {
        $lineCount = (Get-Content $skillPath).Count
        if ($lineCount -ge 120) {
            Write-Err "SKILL.md | $lineCount linhas (limite < 120) | Enxugar SKILL.md delegando para workflows/references"
            $fail = $true
        } else {
            Write-Success "SKILL.md OK ($lineCount linhas)"
        }
    }
    foreach ($dir in $ModularDirs) {
        if (-not (Test-Path (Join-Path $RepoRoot $dir))) {
            Write-Err "$dir | Diretório obrigatório ausente | Restaurar $dir/"
            $fail = $true
        }
    }
    $gi = Join-Path $RepoRoot ".gitignore"
    if (Test-Path $gi) {
        $giContent = Get-Content $gi -Raw
        foreach ($pat in @(".docs/brutal-crafter/", "jira.local.json")) {
            if ($giContent -notmatch [regex]::Escape($pat)) {
                Write-Err ".gitignore | Padrão ausente: $pat | Adicionar $pat em .gitignore"
                $fail = $true
            }
        }
    } else {
        Write-Err ".gitignore | Arquivo ausente | Criar .gitignore"
        $fail = $true
    }
    if ($fail) { exit 1 }
    Write-Success "brutal-crafter -Doctor: OK"
    exit 0
}
if ($Antigravity) { $Gemini = $true }
if ($Roo) { $Cline = $true }
if ($Local) { $Project = $true }

if (-not (Test-Path (Join-Path $RepoRoot "SKILL.md"))) {
    Write-Err "SKILL.md não encontrado em $RepoRoot!"
    exit 1
}
foreach ($dir in $ModularDirs) {
    if (-not (Test-Path (Join-Path $RepoRoot $dir))) {
        Write-Err "Diretório modular obrigatório ausente: $(Join-Path $RepoRoot $dir)"
        exit 1
    }
}

$BooksDir = Join-Path $RepoRoot "agent-rules-books"
if (-not (Test-Path $BooksDir)) {
    Write-Warn "agent-rules-books\ não encontrado. A skill usará fallback silencioso para references\engineering-rules.md."
}

function Copy-ModularPayload($destDir) {
    if (-not (Test-Path $destDir)) { New-Item -ItemType Directory -Path $destDir -Force | Out-Null }
    Copy-Item -Path (Join-Path $RepoRoot "SKILL.md") -Destination $destDir -Force
    foreach ($dir in $ModularDirs) {
        $src = Join-Path $RepoRoot $dir
        $dst = Join-Path $destDir $dir
        New-Item -ItemType Directory -Path $dst -Force | Out-Null
        Copy-Item -Path (Join-Path $src "*") -Destination $dst -Recurse -Force
    }
    if (Test-Path $BooksDir) {
        $dstBooks = Join-Path $destDir "agent-rules-books"
        New-Item -ItemType Directory -Path $dstBooks -Force | Out-Null
        Copy-Item -Path (Join-Path $BooksDir "*") -Destination $dstBooks -Recurse -Force
    }
}

function Deploy-SkillSuite($baseDir, [bool]$asSymlink) {
    if (-not (Test-Path $baseDir)) { New-Item -ItemType Directory -Path $baseDir -Force | Out-Null }

    foreach ($legacy in $LegacyCommands) {
        $legacyTarget = Join-Path $baseDir $legacy
        if (Test-Path $legacyTarget) {
            Remove-Item -Path $legacyTarget -Recurse -Force | Out-Null
            Write-Info "Comando legado removido: $legacyTarget"
        }
    }

    $mainTarget = Join-Path $baseDir $SkillName
    if (Test-Path $mainTarget) { Remove-Item -Path $mainTarget -Recurse -Force | Out-Null }

    if ($asSymlink) {
        try {
            New-Item -ItemType Junction -Path $mainTarget -Target $RepoRoot -ErrorAction Stop | Out-Null
            Write-Success "Skill principal vinculada via Junction: $mainTarget"
        } catch {
            Copy-ModularPayload $mainTarget
            Write-Success "Skill principal copiada (modular v3.0.0): $mainTarget"
        }
    } else {
        Copy-ModularPayload $mainTarget
        if (Test-Path (Join-Path $RepoRoot "README.md")) { Copy-Item -Path (Join-Path $RepoRoot "README.md") -Destination $mainTarget -Force }
        if (Test-Path (Join-Path $RepoRoot "LICENSE")) { Copy-Item -Path (Join-Path $RepoRoot "LICENSE") -Destination $mainTarget -Force }
        Copy-Item -Path (Join-Path $mainTarget "SKILL.md") -Destination (Join-Path $mainTarget "CLAUDE.md") -Force
        Copy-Item -Path (Join-Path $mainTarget "SKILL.md") -Destination (Join-Path $mainTarget ".cursorrules") -Force
        Write-Success "Skill principal copiada (modular v3.0.0): $mainTarget"
    }

    foreach ($cmd in $SubCommands) {
        $cmdTarget = Join-Path $baseDir $cmd
        if (Test-Path $cmdTarget) { Remove-Item -Path $cmdTarget -Recurse -Force | Out-Null }
        $sourceCmdDir = Join-Path (Join-Path $RepoRoot "skills") $cmd

        if ($asSymlink -and (Test-Path $sourceCmdDir)) {
            try {
                New-Item -ItemType Junction -Path $cmdTarget -Target $sourceCmdDir -ErrorAction Stop | Out-Null
                Write-Success "Comando /$cmd registrado via Junction: $cmdTarget"
                continue
            } catch {}
        }

        New-Item -ItemType Directory -Path $cmdTarget -Force | Out-Null
        Copy-Item -Path (Join-Path $sourceCmdDir "SKILL.md") -Destination $cmdTarget -Force
        Write-Success "Comando /$cmd registrado: $cmdTarget"
    }
}

function Remove-SkillSuite($baseDir) {
    foreach ($item in (@($SkillName) + $SubCommands + $LegacyCommands)) {
        $target = Join-Path $baseDir $item
        if (Test-Path $target) {
            Remove-Item -Path $target -Recurse -Force | Out-Null
            Write-Success "Removido: $target"
        }
    }
}

function Deploy-ProjectLocal([bool]$asSymlink) {
    $currentDir = (Get-Location).Path
    Write-Info "Instalando v3.0.0 no projeto ativo ($currentDir)..."
    $githubDir = Join-Path $currentDir ".github"
    $localOpenCodeDir = Join-Path $currentDir ".opencode\skills\$SkillName"
    $localCommandsDir = Join-Path $currentDir ".opencode\command"

    if (-not (Test-Path $githubDir)) { New-Item -ItemType Directory -Path $githubDir -Force | Out-Null }
    Copy-Item -Path (Join-Path $RepoRoot "SKILL.md") -Destination (Join-Path $currentDir ".cursorrules") -Force
    Copy-Item -Path (Join-Path $RepoRoot "SKILL.md") -Destination (Join-Path $currentDir "CLAUDE.md") -Force
    Copy-Item -Path (Join-Path $RepoRoot "SKILL.md") -Destination (Join-Path $githubDir "copilot-instructions.md") -Force
    Copy-ModularPayload $localOpenCodeDir

    $sourceOpenCodeCommands = Join-Path $RepoRoot ".opencode\command"
    if (Test-Path $sourceOpenCodeCommands) {
        if (-not (Test-Path $localCommandsDir)) { New-Item -ItemType Directory -Path $localCommandsDir -Force | Out-Null }
        Copy-Item -Path (Join-Path $sourceOpenCodeCommands "*") -Destination $localCommandsDir -Recurse -Force
    }
    Write-Success "Cópia limpa v3.0.0 concluída no projeto ativo."
}

function Configure-CursorRule([bool]$asSymlink) {
    $currentDir = (Get-Location).Path
    Copy-Item -Path (Join-Path $RepoRoot "SKILL.md") -Destination (Join-Path $currentDir ".cursorrules") -Force
    $userProfile = [System.Environment]::GetFolderPath('UserProfile')
    $globalDir = Join-Path $userProfile ".cursor\rules"
    $localDir = Join-Path $currentDir ".cursor\rules"
    if (Test-Path $globalDir) {
        $destFile = Join-Path $globalDir "brutal-crafter.mdc"
    } else {
        if (-not (Test-Path $localDir)) { New-Item -ItemType Directory -Path $localDir -Force | Out-Null }
        $destFile = Join-Path $localDir "brutal-crafter.mdc"
    }
    $content = @"
---
description: brutal-crafter v3.0.0 - Engenharia pragmática (Progressive Disclosure), Proof-of-Failure e Modo Agêntico
globs: *
alwaysApply: true
---

# Brutal Crafter v3.0.0

- Comandos oficiais: ``/bc-x``, ``/bc-craft``, ``/bc-dev`` (``--dry``, ``--auto``, ``--resume``, ``--allow-*``).
- Diretório da skill (``[SKILL_DIR]``): ``$RepoRoot``
"@
    Set-Content -Path $destFile -Value $content -Encoding UTF8
    Write-Success "Regra Cursor v3.0.0 gerada: $destFile"
}

function Configure-WindsurfRule {
    $destFile = Join-Path (Get-Location) ".windsurfrules"
    $snippet = "`n# --- brutal-crafter v3.0.0 ---`n# Comandos: /bc-x, /bc-craft, /bc-dev (--dry, --auto, --resume, --allow-*)`n# Skill dir: $RepoRoot"
    if ((Test-Path $destFile) -and ((Get-Content $destFile -Raw) -match "brutal-crafter")) {
        Write-Info "Regra Windsurf já presente em $destFile"
    } else {
        Add-Content -Path $destFile -Value $snippet -Encoding UTF8
        Write-Success "Regra Windsurf adicionada a: $destFile"
    }
}

function Configure-CopilotRule([bool]$asSymlink) {
    $githubDir = Join-Path (Get-Location).Path ".github"
    if (-not (Test-Path $githubDir)) { New-Item -ItemType Directory -Path $githubDir -Force | Out-Null }
    Copy-Item -Path (Join-Path $RepoRoot "SKILL.md") -Destination (Join-Path $githubDir "copilot-instructions.md") -Force
    Write-Success "Instruções Copilot v3.0.0 copiadas."
}

function Configure-ClineRule {
    $destFile = Join-Path (Get-Location) ".clinerules"
    $snippet = "`n# --- brutal-crafter v3.0.0 ---`n# Comandos: /bc-x, /bc-craft, /bc-dev (--dry, --auto, --resume, --allow-*)`n# Workspace: .docs/brutal-crafter/YYYYMMDD-<slug>/"
    if ((Test-Path $destFile) -and ((Get-Content $destFile -Raw) -match "brutal-crafter")) {
        Write-Info "Regra Cline/Roo já presente em $destFile"
    } else {
        Add-Content -Path $destFile -Value $snippet -Encoding UTF8
        Write-Success "Regra Cline/Roo adicionada a: $destFile"
    }
}

function Configure-AiderRule {
    $destFile = Join-Path (Get-Location) "CONVENTIONS.md"
    $snippet = "`n# brutal-crafter v3.0.0 - Diretrizes de Engenharia (Aider)`n- Comandos oficiais: /bc-x, /bc-craft, /bc-dev (--dry, --auto, --resume).`n- Princípios: Good Taste, Never Break Userspace, YAGNI, APOSD, DDIA, Release It! e DDD."
    if ((Test-Path $destFile) -and ((Get-Content $destFile -Raw) -match "brutal-crafter")) {
        Write-Info "Diretrizes Aider já presentes em $destFile"
    } else {
        Add-Content -Path $destFile -Value $snippet -Encoding UTF8
        Write-Success "Diretrizes Aider adicionadas a: $destFile"
    }
}

function Configure-ContinueRule {
    $continueDir = Join-Path (Get-Location) ".continue\prompts"
    if (-not (Test-Path $continueDir)) { New-Item -ItemType Directory -Path $continueDir -Force | Out-Null }
    $destFile = Join-Path $continueDir "brutal-crafter.prompt"
    $content = @"
---
name: brutal-crafter
description: Engenharia pragmática ponta a ponta v3.0.0 (Progressive Disclosure)
---
<system>
Você é o Brutal Crafter v3.0.0: Arquiteto de Software e Engenheiro Principal Sênior.
Comandos oficiais: /bc-x, /bc-craft, /bc-dev (--dry, --auto, --resume, --allow-db, --allow-git, --allow-push, --allow-jira).
</system>

{{{ input }}}
"@
    Set-Content -Path $destFile -Value $content -Encoding UTF8
    Write-Success "Prompt Continue.dev v3.0.0 gerado: $destFile"
}

$userProfile = [System.Environment]::GetFolderPath('UserProfile')
if (-not $All -and -not $Gemini -and -not $Claude -and -not $OpenCode -and -not $Codex -and -not $Project -and -not $Cursor -and -not $Windsurf -and -not $Copilot -and -not $Cline -and -not $Aider -and -not $Continue -and ($Target -eq "")) {
    if ((Test-Path (Join-Path $userProfile ".antigravity")) -or (Test-Path (Join-Path $userProfile ".gemini"))) { $Gemini = $true }
    if (Test-Path (Join-Path $userProfile ".claude")) { $Claude = $true }
    if ((Test-Path (Join-Path $userProfile ".config\opencode")) -or (Test-Path (Join-Path $userProfile ".opencode"))) { $OpenCode = $true }
    if (Test-Path (Join-Path $userProfile ".codex")) { $Codex = $true }
    if (-not $Gemini -and -not $Claude -and -not $OpenCode) { $Gemini = $true; $Claude = $true; $OpenCode = $true }
}

if ($All) {
    $Gemini = $true; $Claude = $true; $OpenCode = $true; $Codex = $true
    $Project = $true; $Cursor = $true; $Windsurf = $true; $Copilot = $true
    $Cline = $true; $Aider = $true; $Continue = $true
}

Write-Host "==================================================================" -ForegroundColor Cyan
Write-Host " brutal-crafter v3.0.0 - Instalador Universal Windows (PowerShell)" -ForegroundColor Cyan
Write-Host "==================================================================" -ForegroundColor Cyan

if ($Uninstall) {
    Write-Warn "Iniciando desinstalação do brutal-crafter..."
    if ($Gemini) {
        Remove-SkillSuite (Join-Path $userProfile ".antigravity\skills")
        Remove-SkillSuite (Join-Path $userProfile ".gemini\skills")
        Remove-SkillSuite (Join-Path $userProfile ".gemini\antigravity-cli\skills")
    }
    if ($Claude)   { Remove-SkillSuite (Join-Path $userProfile ".claude\skills") }
    if ($OpenCode) {
        Remove-SkillSuite (Join-Path $userProfile ".config\opencode\skills")
        Remove-SkillSuite (Join-Path $userProfile ".opencode\skills")
    }
    if ($Codex)    { Remove-SkillSuite (Join-Path $userProfile ".codex\skills") }
    if ($Target -ne "") { Remove-SkillSuite $Target }
    Write-Success "Desinstalação concluída."
    exit 0
}

if ($Gemini) {
    Deploy-SkillSuite (Join-Path $userProfile ".antigravity\skills") $Symlink
    Deploy-SkillSuite (Join-Path $userProfile ".gemini\skills") $Symlink
    Deploy-SkillSuite (Join-Path $userProfile ".gemini\antigravity-cli\skills") $Symlink
    $geminiCmdDir = Join-Path $userProfile ".gemini\commands"
    if (Test-Path $geminiCmdDir) {
        Remove-Item -Path (Join-Path $geminiCmdDir "bc-plan.toml"), (Join-Path $geminiCmdDir "bc-task.toml") -Force -ErrorAction SilentlyContinue
        Copy-Item -Path (Join-Path $RepoRoot "commands\*") -Destination $geminiCmdDir -Recurse -Force
    }
}
if ($Claude) { Deploy-SkillSuite (Join-Path $userProfile ".claude\skills") $Symlink }
if ($OpenCode) {
    Deploy-SkillSuite (Join-Path $userProfile ".config\opencode\skills") $Symlink
    $destOpenCodeCommands = Join-Path $userProfile ".config\opencode\command"
    if (-not (Test-Path $destOpenCodeCommands)) { New-Item -ItemType Directory -Path $destOpenCodeCommands -Force | Out-Null }
    Remove-Item -Path (Join-Path $destOpenCodeCommands "bc-plan.md"), (Join-Path $destOpenCodeCommands "bc-task.md") -Force -ErrorAction SilentlyContinue
    Copy-Item -Path (Join-Path $RepoRoot ".opencode\command\*") -Destination $destOpenCodeCommands -Recurse -Force
    if (Test-Path (Join-Path $userProfile ".opencode")) { Deploy-SkillSuite (Join-Path $userProfile ".opencode\skills") $Symlink }
}
if ($Codex)      { Deploy-SkillSuite (Join-Path $userProfile ".codex\skills") $Symlink }
if ($Project)    { Deploy-ProjectLocal $Symlink }
if ($Cursor)     { Configure-CursorRule $Symlink }
if ($Windsurf)   { Configure-WindsurfRule }
if ($Copilot)    { Configure-CopilotRule $Symlink }
if ($Cline)      { Configure-ClineRule }
if ($Aider)      { Configure-AiderRule }
if ($Continue)   { Configure-ContinueRule }
if ($Target -ne "") { Deploy-SkillSuite $Target $Symlink }

Write-Host "==================================================================" -ForegroundColor Green
Write-Success "brutal-crafter v3.0.0 instalado com sucesso."
Write-Host "Comandos oficiais: /bc-x | /bc-craft | /bc-dev | /brutal-crafter" -ForegroundColor Cyan
