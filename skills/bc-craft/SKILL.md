---
name: bc-craft
description: Brutal Crafter v3.0.0 — Planejamento arquitetural (4 Pilares + IN/OUT SCOPE + Mini-ADR + 6 Eixos no -d) e decomposição em tasks atômicas EARS em .docs/brutal-crafter/YYYYMMDD-<slug>/ com sync Jira idempotente (-j) e painel (--status). Acione via /bc-craft ou ao planejar e fatiar demandas.
license: Apache-2.0
metadata:
  version: 3.1.0
  delegates_to: brutal-crafter
---

# `/bc-craft` — Roteador de Planejamento & Decomposição

Wrapper fino de delegação para o núcleo `brutal-crafter` v3.0.0. **Proibido planejar ou decompor tasks de memória sem ler os arquivos abaixo.**

## Protocolo de Roteamento

1. **Resolver `[SKILL_DIR]` (diretório, nunca o arquivo):** a partir do diretório onde este arquivo reside (NÃO do `cwd` do projeto alvo), localizar a pasta raiz que contém `SKILL.md` testando nesta ordem:
   - `../brutal-crafter`
   - `../..` *(uso dentro do repositório fonte)*
   - Se nenhum existir, **abortar imediatamente** exibindo o erro em linha única (`Localização | Causa-Raiz | Correção`).
2. **Carregamento enxuto:** ler apenas `[SKILL_DIR]/SKILL.md` e `[SKILL_DIR]/workflows/bc-craft.md`.
3. **Delegação total:** executar o fluxo definido em `workflows/bc-craft.md`, deixando que ele carregue sob demanda `references/`, `integrations/` e `templates/` somente após validar os argumentos.

## Assinatura Aceita
`/bc-craft [-s | -d] [-j] [--status] [<demanda> | <PROJ-123>]`
- Sem argumentos: seguir a regra de invocação vazia do `[SKILL_DIR]/SKILL.md`.
- `--status`: exibe o painel de progresso do workspace ativo sem disparar planejamento.
