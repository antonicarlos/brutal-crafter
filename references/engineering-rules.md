# Regras de Engenharia & Qualidade Pré-Merge (`brutal-crafter`)

Base técnica consolidada e livre de duplicação. Carregada sob demanda por `/bc-x`, `/bc-craft` e `/bc-dev` (e usada como fallback silencioso quando `[RULES_BOOKS_DIR]` não estiver disponível).

---

## 1. Rigor Técnico por Stack & Gestão de Recursos (Zero Leaks)

- **C# / .NET Core:**
  - Todo `IDbConnection`, `IDataReader`, `Stream`, `HttpClient` (ou `HttpResponseMessage`) e transação DEVE usar `using` ou `await using`.
  - Proibido `.Result` e `.Wait()` em chamadas assíncronas (deadlock / thread starvation). Propagar `CancellationToken` em toda operação I/O.
  - Evitar alocações desnecessárias em hot paths (sem LINQ complexo ou concatenação de string com `+` em laços intensivos; preferir `StringBuilder`, `Span<T>` ou loops diretos).
- **Python:**
  - Uso obrigatório de context managers (`with`, `async with`) para arquivos, cursores, conexões e sessões HTTP (`aiohttp`/`httpx`).
  - Proibido argumento mutável como default (`def fn(items=[])`).
  - Jamais executar I/O síncrono bloqueante dentro de rotinas `asyncio`; isolar trabalho CPU-bound em `multiprocessing` / executor de processos.
- **Go:**
  - `defer resp.Body.Close()` obrigatório imediatamente após checar `err` (drenar body quando reutilizando conexão HTTP).
  - Sempre usar `context.WithTimeout` com `defer cancel()`.
  - Nenhuma goroutine órfã: rastrear ciclo de vida com `errgroup` ou `sync.WaitGroup` e respeitar `<-ctx.Done()`.
  - Proibido descartar erros silenciosamente (`_ = err`). Monitorar escape analysis / alocações em heap em rotas quentes.
- **Java / JVM (Spring Boot, Quarkus):**
  - Proibido `.block()` em pipelines reativos (WebFlux/Mutiny).
  - Prevenir queries N+1 em JPA/Hibernate (`JOIN FETCH`, `@EntityGraph` ou projeções DTO explícitas).
  - Dimensionar explicitamente thread pools e pools de conexão (HikariCP) com limites finitos.
- **Node.js / TypeScript:**
  - Proibido bloquear o Event Loop em rotas quentes (`fs.readFileSync`, criptografia/JSON gigante síncrono).
  - Proibido Floating Promises (sempre `await`, `return` ou tratamento explícito de rejeição).
  - Remover explicitamente event listeners, timers (`clearTimeout`/`clearInterval`) e streams para evitar memory leaks.
- **Bancos de Dados & Cache (SQL, Redis):**
  - Fechar conexões/cursores deterministicamente antes de abrir novas queries ou em caminhos de erro.
  - Exigir índices adequados para filtros quentes e consultas `JSONB` (ex: GIN).
  - Redis: proibido `KEYS *` em produção (usar `SCAN` paginado); toda chave de cache DEVE possuir TTL explícito.
- **Mensageria & Queues (Kafka, RabbitMQ, SQS):**
  - Todo consumidor DEVE ser idempotente (desduplicação persistida antes do efeito colateral).
  - Mensagens tóxicas (*poison pills*) DEVEM ser isoladas em Dead Letter Queue (DLQ) após limite finito de tentativas, evitando loop infinito de reprocessamento.
- **Containers, K8s & Cloud (Docker, AWS/GCP/Azure):**
  - Proibido caminhos locais hardcoded (`C:\temp`, `/mnt/c/`, paths de usuário).
  - Manifests de container/K8s DEVEM definir `requests` e `limits` de CPU e memória, além de health/readiness probes.
  - Zero credenciais, tokens ou segredos hardcoded no código ou em imagens.
- **Observabilidade & Métricas:**
  - Logs estruturados com `correlationId` e mascaramento estrito de PII/segredos; evitar log burst dentro de loops de alto tráfego.
  - Proibido usar campos de alta cardinalidade (`userId`, `requestId`, UUID) como tags/labels em métricas time-series.

---

## 2. Concorrência, Transações e Consistência (*DDIA*)

1. **Proteção contra Escrita Concorrente:** Fluxos de saldo, estoque, cota ou máquina de estados DEVEM usar Lock Otimista (`UPDATE ... WHERE id = @id AND version = @v`) ou Lock Pessimista explícito (`SELECT ... FOR UPDATE`), nunca *check-then-act* na memória da aplicação.
2. **Idempotência Real:** Endpoints de escrita crítica, cobranças, webhooks externos e consumidores de fila DEVEM persistir chave de desduplicação (`UNIQUE` constraint ou store atômico) antes de executar efeitos colaterais.
3. **Outbox Pattern:** Proibido gravar no banco relacional e em seguida chamar `bus.Publish()` sem garantia transacional. Se o processo cair entre os dois passos, o estado diverge. Persistir o evento em tabela de Outbox na mesma transação e despachar assincronamente.
4. **Prevenção de Deadlocks:** Quando múltiplas tabelas ou linhas forem atualizadas em uma mesma transação, impor ordem determinística de aquisição de locks (ex: ordenação por chave primária).

---

## 3. Resiliência e Falhas de Rede (*Release It!*)

1. **Timeouts Universais:** Toda chamada externa (HTTP, gRPC, SQL, Redis, broker) DEVE declarar timeout explícito de conexão e leitura. Defaults infinitos são defeitos `P0/P1`.
2. **Circuit Breakers & Bulkheads:** Isolar dependências lentas/instáveis em pools segregados (bulkheads) e abrir circuito em falha sustentada para impedir cascata de thread exhaustion.
3. **Retries Seguros:** Retentar apenas falhas transitórias em operações comprovadamente idempotentes, com teto rígido de tentativas, backoff exponencial e jitter.
4. **Tratamento Explícito de Exceções:** Proibido engolir erros (`catch (Exception) {}`, `except: pass`, `_ = err`). Trate apenas onde houver recuperação real; caso contrário, propague enriquecendo com contexto operacional.

---

## 4. Modelagem, Fronteiras e Migrações

1. **Good Taste (Linus):** Se o fluxo exige uma cascata de `if`s para lidar com casos de borda de estado, a estrutura de dados ou modelagem está errada. Simplifique na raiz.
2. **Never Break Userspace:** Nunca quebre contratos públicos (APIs, eventos, schemas) em produção. Evolua com versionamento ou *Expand-and-Contract*.
3. **Módulos Profundos (*APOSD*):** Interfaces enxutas escondendo complexidade substancial. Elimine classes superficiais (*pass-through*) que só repassam argumentos.
4. **Fronteiras de Domínio (*DDD*):** Regras de negócio isoladas de ORM, controllers HTTP e frameworks. Não vaze entidades de banco para payloads externos.
5. **Migrações Seguras:** Toda DDL/migration DEVE ser idempotente (`IF NOT EXISTS`/`IF EXISTS`), evitar table locks longos em tabelas quentes (ex: `CREATE INDEX CONCURRENTLY`) e possuir script de rollback criado antes da aplicação.

---

## 5. Tabela Rápida de Gotchas de Produção

| Armadilha | Mecanismo de Falha às 3h da Manhã | Mitigação Obrigatória |
| :--- | :--- | :--- |
| **Connection/Reader Leak** | Pool esgota sob carga e trava todas as requisições | `using`/`await using`/`with`/`defer` determinístico |
| **Check-Then-Act sem Lock** | Race condition gera saldo negativo ou duplicidade | Lock otimista (`version`) ou `SELECT ... FOR UPDATE` |
| **Retry sem Idempotência** | Timeout de rede dispara dupla cobrança/efeito | Chave de idempotência com `UNIQUE` constraint |
| **Consultas N+1** | Latência explode linearmente com tamanho da lista | `JOIN FETCH`, batching (`IN (...)`) ou query agregada |
| **Cancelamento Ignorado** | Cliente desconecta mas query/worker continua queimando CPU | Propagar `CancellationToken` / `context.Context` |
| **Publish fora da Transação** | Crash pós-commit deixa evento perdido ou fantasma | Transactional Outbox Pattern |
| **ALTER TABLE Bloqueante** | Lock exclusivo congela escrita em tabela grande | Expand-and-Contract + índices concorrentes |
| **`KEYS *` / Cache sem TTL** | Redis bloqueia single-thread ou estoura memória (OOM) | `SCAN` paginado + TTL obrigatório em toda chave |

---

## 6. Checklist Pré-Merge / Definition of Done

Antes de marcar uma entrega como concluída (`- [x]` ou `✅ FINALIZADO`), validar:

- [ ] **Modelagem Limpa:** Resolve na raiz sem proliferação de casos especiais ou camadas anêmicas?
- [ ] **Zero Resource Leaks:** Conexões, cursores, streams, arquivos e goroutines/timers fecham deterministicamente?
- [ ] **Concorrência & Idempotência:** Escritas simultâneas e retries produzem estado consistente?
- [ ] **Timeouts Explícitos:** Toda chamada I/O (rede, banco, cache, fila) possui limite finito?
- [ ] **Migrações Reversíveis:** DDL idempotente com script de rollback pronto e sem lock perigoso?
- [ ] **Critérios EARS Testados:** Testes automatizados reais cobrem `WHEN`, `WHILE` e `IF...THEN` e passaram no terminal?
- [ ] **Userspace Intacto:** Nenhum contrato público ou comportamento existente foi quebrado?
- [ ] **Workspace Sincronizado:** `02-tasks.md` (`- [x]`) e `03-dev-log.md` refletem exatamente a evidência real executada?
