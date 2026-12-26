# Pack: Segurança & OWASP (Sob Demanda)

Acionado por `/bc-x --focus security` ou tasks que tocam auth, entrada pública, webhooks ou segredos.

- **Validação de Entrada:** rejeitar payloads inesperados (allowlist de campos, limites de tamanho e tipo) antes da camada de domínio.
- **AuthN / AuthZ / IDOR:** validar permissão e ownership/tenant no servidor em todo recurso por ID; nunca confiar em claims enviados pelo cliente fora do token assinado.
- **Segredos:** zero tokens, chaves, senhas ou connection strings hardcoded no código, testes ou logs; usar vault/env seguro.
- **SSRF & Injection:** queries parametrizadas obrigatórias; bloquear URLs arbitrárias para IPs internos/metadata (`169.254.169.254`, `127.0.0.1`) em HTTP de saída.
- **Webhooks & Assinatura:** validar HMAC em tempo constante e timestamp anti-replay antes de processar.
- **SAST / SCA:** quando o repo já tiver linter/scanner (Semgrep, Bandit, `npm audit`, `govulncheck`), executar nos arquivos/pacotes alterados.
