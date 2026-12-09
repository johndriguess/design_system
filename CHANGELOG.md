# Changelog

Formato: [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/) · Versionamento: [SemVer](https://semver.org/lang/pt-BR/).
Enquanto a versão for `0.x`, versões menores podem conter mudanças incompatíveis. Elas sempre ficam listadas aqui.

**Como migrar:** toda versão que pede ação no produto abre com essa seção, na ordem em que se faz:
1. **Automático:** o que muda só ao trocar a tag (tokens e CSS do pacote).
2. **`brand.css`:** o que ajustar nos primitivos da marca.
3. **Componentes copiados:** as specs alteradas, com o que reaplicar na cópia do produto. Os componentes são copiados das specs, então nada aqui chega sozinho ao produto.
4. **Conferir:** o que olhar na tela depois.

Versões sem essa seção não pedem nada além de trocar a tag. Para ver a mudança exata nas specs: `git diff vA vB -- docs/components tokens templates` no repositório do DS.

## [Não lançado]

## [0.5.1] - 2026-12-09

### Adicionado

- Seção **Como migrar** no topo das versões que pedem ação no produto, começando pela 0.5.0, e o formato descrito no início deste arquivo. Nada muda em tokens ou specs.

## [0.5.0] - 2026-12-09

### Como migrar (de 0.4.x)

1. **Automático:** troque a tag para `#v0.5.0` (ou posterior). `--bg-canvas` e `--bg-muted` novos chegam pelo `index.css`.
2. **`brand.css`** (só se ele redefine a escala `--neutral-*`): troque `--neutral-100` e acrescente `--neutral-150`, com o croma e o matiz da sua marca:
   ```css
   --neutral-100: oklch(0.960 <croma> <matiz>);
   --neutral-150: oklch(0.945 <croma> <matiz>);
   ```
   Sem isso nada quebra, mas o canvas fica em 0.967 em vez de 0.960 e o `bg-muted` usa o `--neutral-150` padrão do DS (matiz 255), não o da marca.
3. **Componentes copiados** (`app-shell.md`, `sidebar.md`, `page-header.md`). Atualize **AppShell e Sidebar juntos**: só um dos dois dá borda dupla ou borda nenhuma.
   - **AppShell:** envolva `{sidebar}` na coluna da altura toda:
     ```tsx
     {sidebar && (
       <div className="contents lg:flex lg:shrink-0 lg:flex-col lg:border-r lg:border-line-subtle lg:bg-surface">
         {sidebar}
       </div>
     )}
     ```
   - **Sidebar:** na raiz, remova `lg:border-r lg:border-line-subtle` (fica `lg:border-b-0 lg:shadow-none`).
   - **PageHeader (opcional):** `data-page-header=""` na `div` raiz.
4. **Conferir:**
   - modo claro: página um pouco mais escura que os cards; cards com borda sutil e sem sombra;
   - ≥ 1024px: coluna lateral com fundo e borda até o rodapé, também em páginas curtas, e uma borda só;
   - < 1024px: o botão "Menu" abre a navegação como antes;
   - modo escuro igual ao da 0.4;
   - telas com fundo próprio que imitavam o canvas antigo (`neutral-50` direto no código) passam a destoar: troque por `bg-canvas`.

### Mudado

- **Fundo em camadas** (avaliado no Kitchen Sink): `--bg-canvas` no claro passa de `neutral-50` (L 0.985) para `neutral-100` (L 0.960), e a diferença entre página e card sobe de ΔL 0.01 para 0.035. `--neutral-100` passa de 0.967 para 0.960 e entra `--neutral-150` (0.945), agora usado por `--bg-muted`. O escuro não muda. **Marcas:** atualize `--neutral-100` e acrescente `--neutral-150` no `brand.css` (veja `templates/brand.css`).
- **AppShell / Sidebar:** em telas ≥ `lg`, a coluna da Sidebar (fundo e borda) vai até o rodapé, em qualquer altura de página. A borda direita saiu da Sidebar e foi para a coluna do AppShell.
- §3.1 e §6.2: página um degrau abaixo do card, card com borda sutil, nunca sombra nesse par.

### Adicionado

- Kitchen Sink: tela de produto **Faturas** (Telas de produto → Faturas), para avaliar o DS com conteúdo real: listagem com resumo (a receber, atrasado, recebido, prazo médio), filtros, seleção em lote, tabela com 48 faturas e paginação; detalhe com itens, multa e juros, histórico, cliente e pagamento. Entra na auditoria (`/faturas` e `/faturas/1237`).
- Kitchen Sink: telas **Visão geral** (o que exige ação no topo, números com contexto, receita por mês, vencimentos da semana) e **Nova fatura** (formulário em seções, itens repetíveis, validação no envio com resumo de erros, resumo ao lado). Também na auditoria.
- Kitchen Sink, em avaliação: **Fonte** (Sistema, Public Sans, IBM Plex Sans, Atkinson Hyperlegible Next; todas OFL e locais), **Espaçamento nos títulos** (0.06em ou 0) e **Cabeçalho em faixa** (PageHeader sobre `bg-surface` com borda inferior). A auditoria cobre três combinações.
- `PageHeader`: atributo `data-page-header` na raiz, para estilos de produto (como a faixa) sem alterar o componente.

## [0.4.0] - 2026-12-01

### Adicionado

- Specs do Lote E, com implementação de referência verificada:
  - DateField (texto `dd/mm/aaaa` normalizado ao sair, calendário opcional, sem `new Date` com ISO);
  - FileUpload (botão sempre presente, arraste como atalho, lista como fonte da verdade, validação igual para seleção e arraste);
  - Chart: ChartFrame (descrição + tabela de dados), ChartLegend, BarList em HTML;
  - SessionTimeoutDialog e `useSessionTimeout` (tempo derivado do horário de expiração).
- Tokens `--chart-1` a `--chart-8` (claro e escuro) e utilitários `bg-/fill-/stroke-chart-N`, validados: ≥ 3:1 sobre `bg-surface`, separação para protanopia/deuteranopia.
- **Kitchen Sink** (`kitchen-sink/`, fora do pacote npm): todos os componentes extraídos das specs, com o AppShell do próprio DS.
  - Ajustes de tema, marca de demonstração, densidade e espaçamento de texto.
  - Página Auditoria com o contraste da §3.3 calculado ao vivo.
  - `npm run audit` (Playwright + axe-core): 8 páginas × 6 combinações de tema, marca e largura, sobreposições abertas e roteiros de teclado.
- Tokens `--tracking-ui` (`text-xs`, `text-sm`), `--tracking-body` (`text-base` a `text-xl`) e `--word-spacing`, aplicados pelas classes de tamanho.
- `combobox.md`: nota sobre o `aria-hidden` que o React Aria aplica ao resto da página com a lista aberta (o axe acusa nesse estado; é esperado).

### Corrigido (encontrado no Kitchen Sink)

- **Radio:** num grupo sem opção marcada, todas as opções pareciam marcadas. Em CSS, esses radios casam com `:indeterminate`, e o estilo de indeterminado era compartilhado com o Checkbox.
- **Tooltip / IconButton:** `IconButton` dentro de `<Pressable>` (botão do calendário do DateField) não abria o popover. O `OmitDescription` substituía os handlers do filho; agora os encadeia.
- **Table:** a 320px, os textos `sr-only` escapavam da região com rolagem e criavam rolagem horizontal na página. A região agora é `relative`.
- **BarList e FileUpload:** rótulos e nomes de arquivo longos eram cortados com `truncate` (perda de conteúdo com espaçamento do usuário, NBR 5.1.7). Agora quebram linha.
- **DateField:** o título do calendário saía "Dezembro De 2026" (`capitalize`). Agora só a primeira letra é maiúscula.

### Alterado

- §11.2: DateField sem máscara durante a digitação (normaliza no `blur`).
- §10.7 e `dialog.md`: o aviso de sessão é a única interrupção espontânea e o único dialog sobre dialog permitidos.
- README: `@internationalized/date` nas dependências do código de referência.
- **Sombras duras** (padrão): `shadow-raised` e `shadow-overlay` passam a ser sem desfoque, deslocadas na diagonal (2px e 6px), na cor do novo token `--border-floating` (`border-line-floating`): quase preto no claro, cinza médio no escuro. Painéis flutuantes (menu, popover, combobox, calendário, dialog, drawer, toast, aviso de sessão, painéis móveis da Topbar e da Sidebar) usam essa borda, da mesma cor da sombra. Os valores das sombras saíram de `semantic.css` para `primitives.css`, e a marca pode trocá-los no `brand.css` (§6.3).
- **Alert:** sem borda colorida (`border-transparent`, visível em alto contraste); o tom fica no fundo `{tom}-subtle` e no ícone. Antes, a borda `{tom}` saturada repetia o tom e no escuro ficava quase branca.
- Fundos de status (`--{red,amber,green,blue}-50` e `-950`, usados pelo Alert): no claro um pouco mais presentes (L 0,955), no escuro bem menos saturados (croma ~0,04).
- **Espaçamento de letras aberto como identidade:** letras +0.06em em todo o texto, inclusive títulos (antes: 0 no texto e −0.02em nos títulos), e palavras +0.08em. É metade do teste de espaçamento da NBR 5.1.7; o espaçamento do usuário continua funcionando por cima. `--tracking-caps` sobe para 0.1em. A marca B do Kitchen Sink deixa de zerar o tracking de título.
- **Checkbox, Radio e RadioCard:** estado de hover (só com mouse, nunca desabilitado): halo `bg-muted` atrás da caixa, borda `line-strong` (marcado: `accent-hover`) e cursor de mão, tanto sobre o controle quanto sobre o rótulo. No RadioCard, o cartão inteiro.
- **Badge:** sem ícone; status com fundo sólido do tom (`bg-{tom} text-on-{tom}`). O texto é sempre preto ou branco, nunca colorido.

## [0.3.0] - 2026-11-30

### Adicionado

- Specs do Lote D, com implementação de referência verificada:
  - Tooltip (React Aria; persistente no hover, Esc fecha; modo `redundant` sem nome duplicado);
  - Popover; Dialog, AlertDialog e Drawer (Modal do React Aria);
  - DropdownMenu (item ativo com anel interno); Combobox (filtro sem acento, pt-BR); Tabs (ativação manual opcional);
  - Table nativa (caption, ordenação anunciada, seleção, rolagem em região focável);
  - Breadcrumb, Pagination (URL por página), TagList (foco à tag vizinha ao remover);
  - Sidebar: modo recolhido (≥ lg) com rótulos em tooltip.
- Contrato §3.3: anel `focus-ring` sobre `accent-subtle` (item destacado em lista).

### Alterado

- **Biblioteca headless única: `react-aria-components`** (§10.1). Nova dependência do código de referência.
- IconButton mostra o Tooltip automaticamente; Button exporta `buttonClasses`/`iconButtonClasses`.
- Região de status e toasts preservados sob modais (`data-live-announcer`, `data-react-aria-top-layer`).
- AppShell envolve a aplicação com `I18nProvider locale="pt-BR"`.
- §5.5: `--z-popover` para tudo que o React Aria renderiza em portal.

## [0.2.0] - 2026-11-30

### Adicionado

- Specs do Lote B em `docs/components/`, com implementação de referência verificada (TypeScript strict + Tailwind 4.3):
  - AppShell, SkipLink, PageContainer, AppFooter, `useDocumentTitle`;
  - Topbar (busca mobile sem perda de função);
  - Sidebar (item atual com barra de borda, visível em alto contraste);
  - PageHeader (foco no `h1` após navegação em SPA);
  - Heading e Section (nível de título calculado pelo contexto);
  - Card (variante clicável com link único);
  - Prose.
- Specs do Lote C, também verificadas:
  - região de status única (`AnnouncerProvider`, `useAnnounce`), montada pelo `AppShell`;
  - Toast (`ToastProvider`, `useToast`): some sozinho só se for informativo, pausa no hover/foco, atalho F8, `--sticky-bottom`;
  - Alert, Badge (status com ícone; contagem com rótulo oculto obrigatório);
  - Spinner, Skeleton estático, Loadable e `useDelayedFlag` (espera de 300ms);
  - ProgressBar (sem modo indeterminado);
  - EmptyState;
  - ErrorSummary e `focusFormTarget`.
- Contratos de contraste (§3.3): ícone `status-*` sobre `status-*-subtle` e preenchimento `accent` sobre `bg-muted`, ≥ 3:1.
- Tokens `--space-card` (sensível à densidade) e `--viewport-below-header`.
- `base.css`: estilos completos de `[data-prose]`; alvos de foco programático (`main`, `h1`, `[data-focus-target]` com `tabindex="-1"`) sem anel.

### Alterado

- §4.2: tamanhos padrão dos títulos (`h1` 3xl em apps, 4xl em conteúdo; `h2` 2xl; `h3` xl).
- §8.1: ícones permitidos nos itens de primeiro nível da navegação principal (todos ou nenhum).
- `Button`: prop `loadingText`, anunciada quando o loading começa.
- `Fieldset`: prop `id`, para ser alvo do `ErrorSummary`.
- `AppShell`: monta a região de status e os toasts.
- §10.4: anúncios sempre via `announce()`; §11.3: `Tag` movida para o Lote D.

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
