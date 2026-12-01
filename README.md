# design_system

Design system genérico para os produtos web (TypeScript + React + Tailwind CSS 4), com marca trocável por produto e conformidade com a **ABNT NBR 17225:2025** (Acessibilidade em conteúdo e aplicações web).

| Arquivo | Para quê |
|---|---|
| [`DESIGN_SYSTEM.md`](DESIGN_SYSTEM.md) | As regras. É o arquivo que a IA lê em cada projeto |
| [`docs/NBR17225_CONFORMIDADE.md`](docs/NBR17225_CONFORMIDADE.md) | Os 146 itens da norma e onde cada um é atendido |
| [`tokens/`](tokens) | Primitivos, semânticos, ponte Tailwind 4 e base global |
| [`templates/`](templates) | `BRAND.md` + `brand.css` que cada produto copia e preenche |

## Uso num produto

1. Instale a versão desejada direto do GitHub (requer `tailwindcss@^4.1` no projeto):

   ```bash
   npm install github:<usuario>/design_system#v0.3.0
   ```

2. Copie `node_modules/design_system/templates/BRAND.md` e `brand.css` para o projeto e preencha.
3. No CSS de entrada:

   ```css
   @import "design_system/index.css";
   @import "./brand.css";
   ```

4. No `CLAUDE.md` (ou equivalente) do projeto:

   ```md
   Toda interface segue `node_modules/design_system/DESIGN_SYSTEM.md` e `BRAND.md`.
   Leia ambos antes de criar ou alterar qualquer componente ou tela, e a spec do
   componente em `node_modules/design_system/docs/components/` antes de mexer nele.
   ```

Para atualizar: troque a tag (ex.: `#v0.4.0`) e leia o `CHANGELOG.md`.

### Dependências do código de referência

As specs em `docs/components/` trazem implementações de referência que o produto copia e adapta. Elas usam:

```bash
npm install react-aria-components @internationalized/date lucide-react clsx
```

`react-aria-components` é a única biblioteca headless do sistema (menus, combobox, tabs, tooltip, popover, modais).

## Roadmap

- [x] Estrutura, arquitetura de tokens, contratos de contraste
- [x] Matriz de conformidade NBR 17225
- [x] Anti-padrões e matriz de estados
- [x] Specs do Lote A: Button, IconButton, ButtonLink, FormField, Fieldset, Input, Textarea, Select, Checkbox, Radio, RadioCard, Switch
- [x] Lote B: AppShell, SkipLink, PageContainer, Sidebar, Topbar, PageHeader, Heading, Section, Card, Prose
- [x] Lote C: Alert, Toast, Badge, Skeleton, Spinner, EmptyState, ErrorSummary, ProgressBar, região de status
- [x] Lote D: Table, Dialog, AlertDialog, Drawer, Tooltip, Popover, DropdownMenu, Tabs, Breadcrumb, Pagination, Combobox, TagList, Sidebar recolhida
- [x] Lote E: DateField, FileUpload, Chart, SessionTimeoutDialog
- [ ] Padrões (§12) detalhados
- [x] Paleta categórica para gráficos (≥ 3:1, validada para daltonismo)
- [ ] Script de verificação de contraste dos tokens (CI)
- [ ] **Kitchen Sink**: página de teste com todos os componentes, estados, temas, densidades, verificação de contraste ao vivo e teste de espaçamento de texto/zoom
