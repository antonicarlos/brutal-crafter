# Workflow `/bc-x` — Auditoria de Codebase com Proof-of-Failure

Carregado **sob demanda** quando o usuário invoca `/bc-x [-s | -d] [--diff] [--base <branch>] [--pr <numero>] [--focus obs|security|perf|arch] [--rca] [caminho]`.

**Dependências sob demanda (carregar somente após validar argumentos):**
- Se chamado sem argumentos: interrompa no seletor de 2 linhas de `[SKILL_DIR]/SKILL.md` sem carregar arquivos extras.
- Se `--rca`: delegue imediatamente para `[SKILL_DIR]/workflows/bc-rca.md` (pipeline científico em 5 passos).
- Ler `[SKILL_DIR]/references/engineering-rules.md` (critérios de varredura).
- Ler `[SKILL_DIR]/references/books-routing.md` (carregar 1–2 `.nano.md` pertinentes se `[RULES_BOOKS_DIR]` existir).
- Usar `[SKILL_DIR]/templates/00-audit.tpl.md` ao gravar `00-audit.md`.

---

## 1. Resolução de Escopo e Ingestão Segura

Priorize sempre **inspeção nativa rápida e cirúrgica**. **É proibido** executar `npx repomix` cego (trava em VPN/proxy, baixa pacotes não auditados e estoura contexto).

1. **Modo `--diff` (combinável com `[caminho]`, ex: `/bc-x -s --diff src/Billing`):**
   - Inspecione exclusivamente alterações locais via `git status -sb`, `git diff` (unstaged) e `git diff --cached` (staged) — restringindo com `-- <caminho>` sempre que um `[caminho]` for informado. Se não houver diff no working tree, compare contra a branch base (`git diff origin/HEAD...HEAD [-- <caminho>]` ou `git diff HEAD~1 [-- <caminho>]`).
   - Leia o contexto imediato ao redor dos hunks modificados para validar locks, fechamento de recursos e contratos afetados.
   - **Flags adicionais de escopo:**
     - `--base <branch>`: compara contra `<branch>...HEAD` em vez de `origin/HEAD...HEAD`.
     - `--pr <numero>`: coleta diff do PR/MR via `gh pr diff <numero>` / `glab mr diff <numero>` (read-only).
     - `--focus obs|security|perf|arch`: prioriza o eixo solicitado sem descartar `P0` críticos encontrados no caminho.
   - **Checagem de Contrato & Schema (*Never Break Userspace*):** se o diff tocar OpenAPI/Swagger, GraphQL, `.proto`, DTOs públicos ou eventos de mensageria, sinalize remoção de campo, mudança de tipo ou novo campo obrigatório sem default como **`P0`** (ou `P1` se houver mitigation parcial), exigindo versionamento ou *Expand-and-Contract*.
2. **Modo `[caminho]` ou Repositório Completo:**
   - Mapeie a estrutura com comandos nativos (`find`, `rg`/`grep`, leitura direta) ignorando `node_modules`, `.git`, `dist`, `build`, `bin`, `obj`, `vendor`, `.venv`, lockfiles e binários.
   - Foque os pontos nevrálgicos primeiro: conexões/pools de banco, transações, migrations, arquivos de configuração, controllers/handlers HTTP, clientes externos (HTTP/gRPC/Redis), workers e consumers de fila.
   - **Uso opcional de `repomix`:** Só acione se o binário já estiver instalado localmente (`command -v repomix`). Sempre passe `--ignore` para lockfiles/build/`node_modules`/`bin`/`obj` e **verifique o tamanho do output antes de ler** (se exceder o orçamento de contexto, descarte e volte à inspeção nativa cirúrgica).

---

## 2. Gate Proof-of-Failure (Tolerância Zero a Achismo)

Nenhum risco ou crítica pode constar no relatório sem cumprir os **3 requisitos cumulativos**:

1. **Localização exata:** `arquivo:linha` real lido na sessão.
2. **Evidência verificável:** trecho curto ou símbolo concreto do código.
3. **Mecanismo concreto de falha em produção:** cadeia causal clara (ex: *"Sob 50 req/s, `DataReader` fora de `using` esgota o pool em ~2s causando timeout 503 em cascata"*).

Críticas genéricas ("poderia ser mais limpo", "considere refatorar") sem mecanismo de falha real são **descartadas**.

---

## 3. Classificação de Severidade Obrigatória

| Severidade | Critério Objetivo |
| :---: | :--- |
| **`P0`** | Queda imediata, corrupção de dados, vazamento de conexão/memória garantido, vulnerabilidade crítica/exposição de segredo ou quebra de userspace. |
| **`P1`** | Risco alto sob carga/concorrência: race condition, deadlock, ausência de timeout, falta de idempotência em escrita/consumer, N+1 em rota quente. |
| **`P2`** | Acoplamento caro, vazamento de domínio para infraestrutura, classes superficiais ou dívida técnica que trava evolução segura. |
| **`P3`** | Higiene técnica objetiva com evidência concreta (sem bikeshedding de formatação). |

---

## 4. Comportamento por Modo (`-s` vs `-d`)

- **Modo `-s` (Padrão / Quick):**
  - Apresente os **4 Pilares** + **Top 5 riscos mais críticos** ordenados por severidade (`P0` -> `P3`), todos aprovados no Gate Proof-of-Failure.
  - Leitura direta em menos de 1 minuto.
- **Modo `-d` (Deep / Forense):**
  - Inclua tudo do `-s` sem teto de 5 achados + **Mapa de Dependências** (Mermaid), **Inventário Completo Categorizado** e **Plano de Remediação Sequenciado em Ondas** com estimativas concretas de tempo (`30 min`, `2 horas`, `1 dia`).
- **Upgrade `-s` -> `-d`:** Se o usuário responder apenas `-d` logo após `/bc-x -s`, expanda a mesma auditoria atualizando o `00-audit.md` do workspace `.active`.

---

## 5. Persistência em Workspace

1. Defina `<slug>` limpo (ex: `20261208-audit-billing` ou `20261208-audit-diff`). Se já houver um workspace `.active` da mesma feature (ex: `/bc-x --diff` pós `/bc-dev`), grave `00-audit.md` dentro do workspace ativo sem sobrescrever `01-plan.md`/`02-tasks.md`.
2. Caso seja uma auditoria nova, crie `[WORKSPACE_DIR]/YYYYMMDD-<slug>/`, atualize `[WORKSPACE_DIR]/.active` com o slug e grave **`00-audit.md` completo** seguindo `[SKILL_DIR]/templates/00-audit.tpl.md`.

---

## 6. Rodapé Copy-Paste (Zero-Placeholder)

Encerre obrigatoriamente com bloco ```bash``` 100% hidratado usando os achados reais desta auditoria (nunca colchetes genéricos):
- **Modo Pessoa (planejar correção do achado `P0`/`P1` real):** `/bc-craft -s "<título concreto do saneamento P0>"` (ou `/bc-craft -d ...` se complexo).
- **Alternar para Modo Agêntico:** `/bc-dev --auto "<título concreto da correção P0>"` (ou `/bc-x -d <caminho real>` se rodou em `-s`).
