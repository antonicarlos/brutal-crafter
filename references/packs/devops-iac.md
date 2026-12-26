# Pack: DevOps & IaC (Sob Demanda)

Acionado em tasks que tocam Docker, Terraform, Kubernetes ou pipelines CI/CD.

- **Containers:** imagem enxuta, usuário não-root, `.dockerignore` configurado e zero segredo em build args ou layers.
- **Kubernetes Probes & Limites:** definir `requests`/`limits` de CPU e memória, `livenessProbe` (`/health/live`) e `readinessProbe` (`/health/ready`) separados.
- **Graceful Shutdown:** tratar `SIGTERM`, parar de aceitar novas conexões, drenar requisições/workers em andamento dentro do `terminationGracePeriodSeconds` e fechar pools.
- **Terraform / IaC:** state remoto com lock, variáveis sensíveis marcadas `sensitive = true`, tags mínimas e revisão de `plan` antes de `apply`.
- **CI/CD:** builds reprodutíveis (lockfiles), testes rápidos antes de deploy e rollback automatizado ou comando explícito documentado.
