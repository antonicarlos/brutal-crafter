# Integração: GitLab Issues (`integrations/trackers/gitlab-issues.md`)

Carregado **sob demanda** com `-t gitlab` / `--sync` (via `glab` CLI ou MCP do GitLab).

## 1. Intake
- Ler issue (`glab issue view <num> --comments` ou MCP): título, descrição, labels e comentários recentes antes de planejar.

## 2. Sync Idempotente (`-t gitlab`)
- Criar issues card a card a partir das tasks pendentes em `02-tasks.md`.
- Gravar a referência `#<num>` imediatamente em `02-tasks.md` após cada criação (**checkpoint incremental** evitando duplicação em reexecuções).

## 3. Comentário Pós-Entrega (`--allow-tracker`)
- Postar resumo fiel de `03-dev-log.md` como nota na issue.

## 4. Hard-Block
- **Nunca** fechar a issue (`glab issue close`) automaticamente sem pedido explícito do usuário.
