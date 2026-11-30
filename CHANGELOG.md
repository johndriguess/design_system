# Changelog

Formato: [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/) · Versionamento: [SemVer](https://semver.org/lang/pt-BR/).
Enquanto a versão for `0.x`, versões menores podem conter mudanças incompatíveis. Elas sempre ficam listadas aqui.

## [0.1.0] - 2026-11-30

### Adicionado

- `DESIGN_SYSTEM.md`:
  - precedência (acessibilidade é trava absoluta; exceções de estilo só por pedido explícito, registradas no `BRAND.md`);
  - tokens, contratos de contraste, tipografia, espaçamento, forma, movimento;
  - matriz de estados, regras de acessibilidade, catálogo de componentes;
  - 42 anti-padrões e checklist da IA.
- Tokens em 2 camadas (`primitives.css`, `semantic.css`) com dark mode por `data-theme`, densidade `compact` e `data-target-size="large"`.
- Ponte Tailwind 4 (`theme.css`): remove os namespaces padrão de cor, raio, sombra, blur, animação e tamanhos de fonte; gera utilitários semânticos.
- `base.css`:
  - foco por outline (compatível com alto contraste);
  - `data-surface="inverse"`;
  - links sublinhados;
  - `data-prose` com 2em entre parágrafos;
  - movimento reduzido.
- `docs/NBR17225_CONFORMIDADE.md`: os 146 itens da ABNT NBR 17225:2025 (96 requisitos, 50 recomendações), com C.S. WCAG citados pela norma e onde cada item é atendido.
- Templates `BRAND.md` e `brand.css`.
- Specs do Lote A em `docs/components/`, com implementação de referência verificada (TypeScript strict + Tailwind 4.3):
  - Button, IconButton, ButtonLink;
  - FormField, Fieldset;
  - Input, Textarea;
  - Select;
  - Checkbox, Radio, RadioCard;
  - Switch.
- `package.json` para instalação via `npm install github:<usuario>/design_system#v0.1.0`.
