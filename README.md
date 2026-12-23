# design_system

Design system genérico para os produtos web (TypeScript + React + Tailwind CSS 4), com marca trocável por produto e conformidade com a **ABNT NBR 17225:2025** (Acessibilidade em conteúdo e aplicações web).

| Arquivo | Para quê |
|---|---|
| [`DESIGN_SYSTEM.md`](DESIGN_SYSTEM.md) | As regras. É o arquivo que a IA lê em cada projeto |
| [`docs/NBR17225_CONFORMIDADE.md`](docs/NBR17225_CONFORMIDADE.md) | Os 146 itens da norma e onde cada um é atendido |
| [`tokens/`](tokens) | Primitivos, semânticos, ponte Tailwind 4 e base global |
| [`templates/`](templates) | `BRAND.md` + `brand.css` que cada produto copia e preenche |
| [`flutter/`](flutter) | O pacote para apps Flutter, com regras próprias da **ABNT NBR 17060:2022**. Versões e tags separadas (`flutter-vX.Y.Z`) |

## Uso num produto

1. Instale a versão desejada direto do GitHub (requer `tailwindcss@^4.1` no projeto):

   ```bash
   npm install github:<usuario>/design_system#v0.5.1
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

Para atualizar: troque a tag (ex.: `#v0.6.0`) e siga a seção **Como migrar** de cada versão entre a sua e a nova, no `CHANGELOG.md`. Com IA, no repositório do produto:

```md
Atualizei o design_system de vX para vY. Siga as seções "Como migrar" de
node_modules/design_system/CHANGELOG.md entre essas versões: ajuste o brand.css e
reaplique nas nossas cópias as mudanças das specs citadas, comparando com
node_modules/design_system/docs/components/. No fim, liste o que conferir na tela.
```

### Dependências do código de referência

As specs em `docs/components/` trazem implementações de referência que o produto copia e adapta. Elas usam:

```bash
npm install react-aria-components @internationalized/date lucide-react clsx
```

`react-aria-components` é a única biblioteca headless do sistema (menus, combobox, tabs, tooltip, popover, modais).

## Kitchen Sink

Página de teste com todos os componentes, montada **a partir das specs**: `npm run extract` copia o primeiro bloco `tsx` de cada `docs/components/*.md` para `kitchen-sink/src/ds/` (pasta gerada). Um defeito encontrado ali é corrigido na spec, nunca na cópia. A pasta `kitchen-sink/` não entra no pacote npm.

```bash
cd kitchen-sink
npm install
npx playwright install chromium   # só para a auditoria
npm run dev                       # abre em http://localhost:5173
npm run audit                     # com o dev rodando, em outro terminal
```

- **Ajustes** (botão na barra superior ou página Auditoria): tema, marca (padrão ou a marca B de demonstração), densidade, fonte, espaçamento nos títulos e cabeçalho em faixa (os três em avaliação) e espaçamento de texto do usuário. Também valem pela URL: `?theme=dark&brand=b&density=compact&font=public&htrack=0&band=1&spacing=1`.
- **Auditoria:** contraste dos pares da §3.3 calculado ao vivo no tema e na marca ativos.
- **`npm run audit`:** Playwright + axe-core em todas as páginas, nos temas claro e escuro, nas duas marcas, a 1280px e a 320px. Verifica WCAG 2.2 A/AA (axe), rolagem horizontal, ordem dos títulos, contraste, texto cortado com espaçamento do usuário, opções desmarcadas com cara de marcadas e erros e avisos de console. Também abre cada sobreposição (menu, popover, tooltip, combobox, calendário, dialogs, drawer, aviso de sessão) e roda o axe com ela aberta. Também roda roteiros de teclado: skip link, foco na troca de rota, gatilhos de menu e popover, foco preso e devolvido nos dialogs, aviso de sessão sobre dialog, resumo de erros, menu a 320px, calendário a 320px e pilha de toasts. As capturas ficam em `kitchen-sink/audit-out/`.
- **Testar a marca de um produto:** cole os primitivos do `brand.css` do produto em `kitchen-sink/src/brand-b.css`, escolha "Marca B" e rode a auditoria.
- **Fora do alcance do script:** leitor de tela, alto contraste real do Windows (a emulação do Chromium só liga a media query) e zoom do navegador. Esses ficam para teste manual.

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
- [x] **Kitchen Sink**: página de teste com todos os componentes, estados, temas, densidades, verificação de contraste ao vivo e teste de espaçamento de texto/reflow (`kitchen-sink/`)
