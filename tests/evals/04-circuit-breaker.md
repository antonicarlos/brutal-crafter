# Eval 04 — Circuit Breaker (Código vs Infra)
- **Entrada:** 3 falhas seguidas de build/teste vs falha de infra no Pre-Flight E2E.
- **Expectativa:** Código dispara Circuit Breaker na 3ª tentativa e aborta o loop; infra pausa como `- [!]` sem consumir tentativas de código.
