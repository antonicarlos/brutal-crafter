# Integração: GitHub Issues (`integrations/trackers/github-issues.md`)

Carregado **sob demanda** com `-t github` / `--sync` (via `gh` CLI ou MCP do GitHub).

## 1. Intake
- Ler issue (`gh issue view <num> --comments` ou MCP): título, corpo, labels, comentários recentes e checklist de critérios de aceite antes de planejar.

## 2. Sync Idempotente (`-t github`)
- Criar issues card a card a partir das tasks `- [ ]` em `02-tasks.md` que tenham `[JIRA: PENDENTE]` ou `[TRACKER: PENDENTE]`.
- Gravar a referência `#<num>` imediatamente em `02-tasks.md` após cada criação bem-sucedida (**checkpoint incremental** — se falhar na task N, `1..N-1` nunca são duplicadas na reexecução).

## 3. Comentário Pós-Entrega (`--allow-tracker`)
- Postar resumo fiel de `03-dev-log.md` (o que foi feito, evidências reais, E2E e rollback) como comentário na issue.

## 4. Hard-Block
- **Nunca** fechar a issue (`gh issue close`) automaticamente sem pedido explícito do usuário.
