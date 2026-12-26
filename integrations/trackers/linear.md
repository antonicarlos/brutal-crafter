# Integração: Linear (`integrations/trackers/linear.md`)

Carregado **sob demanda** com `-t linear` / `--sync` (via MCP do Linear ou API configurada).

## 1. Intake
- Ler issue (`TEAM-123` ou URL): título, descrição, comentários recentes, labels e sub-issues antes de planejar.

## 2. Sync Idempotente (`-t linear`)
- Criar issues card a card a partir das tasks pendentes em `02-tasks.md`.
- Gravar a chave `TEAM-XXX` imediatamente em `02-tasks.md` após cada criação bem-sucedida (**checkpoint incremental** evitando duplicação em reexecuções).

## 3. Comentário Pós-Entrega (`--allow-tracker`)
- Postar resumo fiel de `03-dev-log.md` como comentário na issue.

## 4. Hard-Block
- **Nunca** mover o status da issue para *Done* / *Canceled* automaticamente sem pedido explícito do usuário.
