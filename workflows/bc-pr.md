# Workflow `/bc-dev --pr` — Abertura de PR/MR & Ciclo de Code Review

Carregado **sob demanda** quando o usuário invoca `/bc-dev --pr` (ou aciona revisão de PR/MR existente).

**Hard-Blocks:**
- Nunca fazer merge automático nem push direto em `main`, `master`, `develop` ou `prod`.
- Nunca usar `git push --force`.
- Nunca abrir PR marcado como "pronto para review" se `03-dev-log.md` não estiver com veredito **`✅ FINALIZADO`** (salvo como Draft explicitamente solicitado).

---

## 1. Abertura ou Atualização de PR / MR

1. **Pre-Flight:**
   - Ler `01-plan.md` e `03-dev-log.md` do workspace ativo (`.docs/brutal-crafter/.active`).
   - Confirmar branch atual ≠ branch protegida e validar `git status -sb`.
2. **Corpo Padrão do PR/MR (preenchido automaticamente dos artefatos reais):**
   - **Problema:** resumo direto de `🎯 1. Problema Real` (`01-plan.md`).
   - **Solução & Mini-ADR:** decisão adotada + alternativas descartadas (`01-plan.md`).
   - **Riscos & Rollback:** riscos reais e comando/estratégia de reversão.
   - **Matriz DoD & E2E:** copiada fielmente de `03-dev-log.md` (com saídas reais).
   - **Como Testar:** comandos exatos executados localmente.
3. **Execução:**
   - Usar `gh pr create`/`gh pr edit` (GitHub), `glab mr create`/`glab mr update` (GitLab) ou MCP disponível.
   - Se a CLI/MCP não estiver autenticada ou disponível, entregar o título + corpo markdown prontos para copiar e colar.

---

## 2. Ciclo de Code Review

Quando houver comentários de review no PR/MR:

1. Ler todos os comentários abertos (por arquivo/linha e gerais).
2. **Classificar cada comentário antes de alterar código:**
   - **`🔴 Bug/Risco real`:** defeito funcional, vazamento, falha de concorrência, segurança ou quebra de contrato → **corrigir com teste real**.
   - **`🟡 Melhoria válida`:** ganho objetivo de clareza, observabilidade ou cobertura sem over-engineering → **aplicar se estiver no escopo da entrega**.
   - **`⚪ Nitpick`:** preferência estética sem impacto operacional → **avaliar rapidamente; não gerar churn nem reescrita desnecessária**.
3. Para cada alteração aplicada, rodar a suíte afetada, registrar evidência em `03-dev-log.md` e redigir resposta objetiva (o que mudou + commit/teste ou justificativa técnica curta).

---

## Rodapé Copy-Paste (Zero-Placeholder)
Encerrar com bloco `bash` hidratado contendo o comando exato de push/PR/teste ou `/bc-x --diff`.
