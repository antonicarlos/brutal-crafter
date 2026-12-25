---
name: bc-x
description: Brutal Crafter v3.0.0 — Auditoria Proof-of-Failure de codebase, subdiretório ou diff local (--diff) com severidade P0-P3 e persistência em .docs/brutal-crafter/YYYYMMDD-<slug>/00-audit.md. Acione via /bc-x ou ao solicitar auditoria técnica de riscos.
license: Apache-2.0
metadata:
  version: 3.0.1
  delegates_to: brutal-crafter
---

# `/bc-x` — Roteador de Auditoria Proof-of-Failure

Wrapper fino de delegação para o núcleo `brutal-crafter` v3.0.0. **Proibido executar auditoria de memória sem ler os arquivos abaixo.**

## Protocolo de Roteamento

1. **Resolver `[SKILL_DIR]` (diretório, nunca o arquivo):** a partir do diretório onde este arquivo reside (NÃO do `cwd` do projeto alvo), localizar a pasta raiz que contém `SKILL.md` testando nesta ordem:
   - `../brutal-crafter`
   - `../..` *(uso dentro do repositório fonte)*
   - Se nenhum existir, **abortar imediatamente** exibindo o erro em linha única (`Localização | Causa-Raiz | Correção`).
2. **Carregamento enxuto:** ler apenas `[SKILL_DIR]/SKILL.md` e `[SKILL_DIR]/workflows/bc-x.md`.
3. **Delegação total:** executar o fluxo definido em `workflows/bc-x.md`, deixando que ele carregue sob demanda `references/` e `templates/` somente após validar os argumentos.

## Assinatura Aceita
`/bc-x [-s | -d] [--diff] [caminho]`
- Sem argumentos: seguir a regra de invocação vazia do `[SKILL_DIR]/SKILL.md`.
- `--diff` e `[caminho]` são combináveis (ex: `/bc-x -s --diff src/Billing`).
