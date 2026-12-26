# Pack: Dados & Performance (Sob Demanda)

Acionado por `/bc-x --focus perf` ou tasks envolvendo SQL, ORM, filas, relatórios ou backfill.

- **N+1 Queries:** eliminar loops que disparam query por item; preferir `JOIN FETCH`, `IN (...)` em lote ou agregação no banco.
- **Índices & Planos de Execução:** checar índices compostos para filtros/ordenações quentes e GIN para `JSONB`; criar índices com `CONCURRENTLY` em tabelas grandes.
- **Paginação Obrigatória:** proibido endpoint de listagem sem limite (`LIMIT` máximo rígido; preferir cursor/keyset em tabelas grandes).
- **Backfill Seguro:** processar em lotes finitos com throttling, idempotência e checkpoint retomável — nunca `UPDATE` global em transação única.
- **Limites de Payload & Memória:** aplicar streaming/paginação em exports grandes e teto explícito de body size em APIs.
