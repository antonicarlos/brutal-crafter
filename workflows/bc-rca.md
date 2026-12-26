# Workflow `/bc-x --rca` — Debugging Científico & Análise de Causa-Raiz (5 Passos)

Carregado **sob demanda** quando o usuário invoca `/bc-x --rca <erro | log | teste | caminho>`.

**Princípio central:** Proibido aplicar correções no escuro ou alterar múltiplos arquivos em paralelo por tentativa e erro. Toda mudança nasce de reprodução real + evidência `arquivo:linha`.

---

## Pipeline Obrigatório (5 Passos)

### 1. Reproduzir
- Coletar erro exato, stack trace, log relevante ou payload mínimo que dispara o defeito.
- Reproduzir localmente com comando real no terminal.
- **Gate:** Se o bug **não** for reproduzível com os dados disponíveis, **pausar imediatamente** exibindo erro em linha única (`Localização | Causa-Raiz | Dados faltantes`) e pedir apenas o insumo mínimo faltante.

### 2. Teste Red
- Escrever o teste automatizado mínimo (unit, integração ou E2E conforme a fronteira afetada) que **falha exatamente pelo sintoma reportado**.
- Executar o teste no terminal e registrar a falha real antes de editar código de produção.

### 3. Isolar Causa-Raiz
- Rastrear o fluxo da entrada até o ponto exato da falha com leitura direta (`arquivo:linha`).
- Formular **uma hipótese testável por vez** e confirmá-la com evidência real (log, debugger, teste direcionado).
- Descartar explicitamente sintomas secundários que não explicam o mecanismo causal.

### 4. Correção Mínima (Green)
- Alterar **apenas** o necessário para eliminar a causa-raiz comprovada (sem refatoração estética oportunista nem *band-aid* com `try/catch` vazio).
- Reexecutar o Teste Red do Passo 2 e confirmar `PASS` real no terminal.

### 5. Regressão & Prevenção
- Executar a suíte afetada (+ E2E se a correção tocar fronteira crítica conforme `references/testing-e2e.md`).
- Registrar no `03-dev-log.md` (do workspace `.active`, se existir):
  - Sintoma original + comando de reprodução.
  - Causa-raiz (`arquivo:linha`).
  - Teste Red ➔ Green adicionado.
  - Estratégia de rollback / verificação pós-deploy (se aplicável).

---

## Rodapé Copy-Paste (Zero-Placeholder)
Encerrar com bloco `bash` pronto contendo:
- Comando real do teste de regressão criado.
- Sugestão de `/bc-x --diff` ou `/bc-dev --pr` após validação.
