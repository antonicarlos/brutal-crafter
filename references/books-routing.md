# Roteamento Sob Demanda da Base Bibliográfica (`[RULES_BOOKS_DIR]`)

Carregue resumos clássicos **apenas quando o problema exigir aprofundamento conceitual**. Nunca carregue todos os livros de uma vez.

---

## 1. Resolução de `[RULES_BOOKS_DIR]` e Fallback Silencioso

Resolva o caminho base na ordem abaixo — **nunca** assuma que `agent-rules-books/` existe na raiz do repositório alvo e **nunca** duplique o prefixo `agent-rules-books/`:

1. Variável de ambiente `BRUTAL_CRAFTER_BOOKS_DIR` (se definida e o diretório existir).
2. `[SKILL_DIR]/agent-rules-books` (se o diretório existir ao lado do `SKILL.md`).
3. **Fallback Silencioso:** Se nenhum dos diretórios acima existir no ambiente, não emita erro nem interrompa o fluxo — utilize `[SKILL_DIR]/references/engineering-rules.md` como referência principal e siga normalmente.

---

## 2. Política de Leitura em 3 Níveis (Progressive Disclosure)

1. **Tier 1 — `*.nano.md` (incluído no repositório):** Carregado em `-s` (Quick), `/bc-dev` padrão e checklists rápidos.
2. **Tier 2 — `*.mini.md` (opcional via `BRUTAL_CRAFTER_BOOKS_DIR`):** Carregado em `-d` (Deep) no `/bc-x`, `/bc-craft` e Mini-ADR quando o acervo externo estiver configurado.
3. **Tier 3 — `*.md` completo (opcional via `BRUTAL_CRAFTER_BOOKS_DIR`):** Consulta cirúrgica por seção (`grep '^#'` antes de ler) apenas em decisões arquiteturais complexas ou solicitação explícita.
4. **Teto por Rodada:** Máximo **1–2 livros** no modo `-s` e **2–3 livros** no modo `-d`. Nunca carregue todos os 14 livros simultaneamente.
5. **Hierarquia Explícita de Conflito:**
   - **APOSD** e **YAGNI** vencem fragmentação prematura / excesso de camadas.
   - **Never Break Userspace** e **Release It!** vencem refatoração estética em código legado.

---

## 3. Mapa Temático Sob Demanda (14 Obras)

Todos os caminhos abaixo são relativos a `[RULES_BOOKS_DIR]/`:

| Gatilho Técnico / Problema | Arquivo `.nano.md` a Carregar |
| :--- | :--- |
| Timeouts, Circuit Breakers, Bulkheads, falhas em cascata, operação em produção | `release-it/release-it.nano.md` |
| Concorrência, consistência, idempotência, replicação, transações, mensageria, evolução de schema | `designing-data-intensive-applications/designing-data-intensive-applications.nano.md` |
| Padrões corporativos de persistência, Unit of Work, lock otimista/pessimista, mapeamento relacional | `patterns-of-enterprise-application-architecture/patterns-of-enterprise-application-architecture.nano.md` |
| Complexidade acidental, módulos profundos vs. classes superficiais, design de interfaces | `a-philosophy-of-software-design/a-philosophy-of-software-design.nano.md` |
| Limites arquiteturais, inversão de dependência, isolamento de domínio vs. infraestrutura | `clean-architecture/clean-architecture.nano.md` |
| Legibilidade, funções coesas, nomes claros, tratamento limpo de erros | `clean-code/clean-code.nano.md` |
| Construção defensiva, pré/pós-condições, complexidade de rotinas e qualidade estrutural | `code-complete/code-complete.nano.md` |
| Modelagem estratégica, Bounded Contexts, linguagem ubíqua, agregados | `domain-driven-design/domain-driven-design.nano.md` |
| Resumo rápido de Bounded Contexts, Context Mapping e subdomínios | `domain-driven-design-distilled/domain-driven-design-distilled.nano.md` |
| Implementação tática de DDD (Aggregates, Domain Events, Repositories, CQRS pragmático) | `implementing-domain-driven-design/implementing-domain-driven-design.nano.md` |
| Código legado sem testes, seams, testes de caracterização, quebra segura de dependências | `working-effectively-with-legacy-code/working-effectively-with-legacy-code.nano.md` |
| Refatoração incremental segura, remoção de code smells sem mudar comportamento | `refactoring/refactoring.nano.md` |
| Catálogo rápido de code smells e padrões de projeto aplicáveis sem over-engineering | `refactoring-guru/refactoring-guru.nano.md` |
| Pragmatismo, ortogonalidade, reversibilidade, tracer bullets, automação | `the-pragmatic-programmer/the-pragmatic-programmer.nano.md` |
