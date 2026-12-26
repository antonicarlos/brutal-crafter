# Pack: Frontend & UI (Sob Demanda)

Acionado por tasks de interface, componentes web ou `/bc-dev --e2e` em apps frontend.

- **Estados Assíncronos:** toda view/mutação trata explicitamente `loading`, `empty`, `error` (com retry seguro) e `success` — sem tela branca nem spinner eterno.
- **Acessibilidade (a11y):** HTML semântico, labels em inputs, foco visível, navegação por teclado (`Tab`/`Enter`/`Esc`) e contraste legível.
- **Core Web Vitals:** evitar re-renders em cascata, payloads gigantes no bundle inicial, layout shift (`CLS`) sem dimensões de mídia/skeleton e requests duplicadas.
- **Responsividade:** testar ao menos viewport mobile e desktop em fluxos críticos (sem overflow horizontal nem botão inacessível).
- **i18n & Formatação:** não concatenar frases rígidas com pluralização manual; datas em UTC na API e formatadas no locale do usuário apenas na exibição.
