---
name: bc-dev
description: Brutal Crafter v3.0.0 — Execução hands-on real com testes EARS (padrão = executar), modo consultivo (--dry), Modo Agêntico 6 etapas (--auto) com Circuit Breaker e retomada híbrida (--resume). Acione via /bc-dev ou ao implementar tasks do workspace ativo.
license: Apache-2.0
metadata:
  version: 3.1.0
  delegates_to: brutal-crafter
---

# `/bc-dev` — Roteador de Execução (Modo Pessoa & Modo Agêntico)

Wrapper fino de delegação para o núcleo `brutal-crafter` v3.0.0. **Proibido implementar ou alterar código de memória sem ler os arquivos abaixo.**

## Protocolo de Roteamento

1. **Resolver `[SKILL_DIR]` (diretório, nunca o arquivo):** a partir do diretório onde este arquivo reside (NÃO do `cwd` do projeto alvo), localizar a pasta raiz que contém `SKILL.md` testando nesta ordem:
   - `../brutal-crafter`
   - `../..` *(uso dentro do repositório fonte)*
   - Se nenhum existir, **abortar imediatamente** exibindo o erro em linha única (`Localização | Causa-Raiz | Correção`).
2. **Carregamento enxuto:** ler apenas `[SKILL_DIR]/SKILL.md` e o workflow correspondente:
   - Com `--auto`: `[SKILL_DIR]/workflows/bc-dev-auto.md`
   - Sem `--auto`: `[SKILL_DIR]/workflows/bc-dev-human.md`
3. **Delegação total:** executar o fluxo definido no workflow carregado, deixando que ele carregue sob demanda `references/`, `integrations/`, `templates/` e (no `--auto` sem `--resume`) `workflows/bc-craft.md` somente após validar os argumentos.

## Assinatura Aceita
`/bc-dev [-s | -d] [--dry] [--auto] [--resume] [--allow-db] [--allow-git] [--allow-push] [--allow-jira] [<TASK-ID> | <PROJ-123> | <demanda>]`
- Sem argumentos: seguir a regra de invocação vazia do `/bc-dev` em `[SKILL_DIR]/SKILL.md`.
