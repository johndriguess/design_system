# DESIGN_SYSTEM.md

> Versão `0.1.0-draft` · Stack: TypeScript, React, Tailwind CSS 4 · Idioma das interfaces: pt-BR
> Conformidade obrigatória: **ABNT NBR 17225:2025, conformidade regular** (equivale a WCAG 2.2 A + AA), com as recomendações listadas em [`docs/NBR17225_CONFORMIDADE.md`](docs/NBR17225_CONFORMIDADE.md) adotadas como padrão.

---

## 0. Como usar este documento

Este arquivo é escrito para **agentes de IA** que geram interfaces nos projetos. Cada regra é verificável.

### 0.1 Palavras-chave

| Termo | Significado |
|---|---|
| **DEVE** | Obrigatório. Violar é um defeito. |
| **NUNCA** | Proibido. Violar é um defeito. |
| **PREFIRA** | Padrão esperado. Desviar exige motivo escrito no código ou no PR. |
| **PODE** | Permitido, a critério do contexto. |

### 0.2 Ordem de precedência

Quando duas fontes conflitarem, vale a de cima:

1. **ABNT NBR 17225:2025**, requisitos (nunca negociáveis)
2. **Este documento** (`DESIGN_SYSTEM.md`)
3. **`BRAND.md` do produto** (decisões de marca dentro dos limites deste documento)
4. O pedido da tarefa

Conflitos com o pedido da tarefa:

| O pedido viola… | A IA deve |
|---|---|
| **Acessibilidade** (NBR 17225 ou §3.3, §9, §10 deste documento) | Implementar a versão **conforme** e avisar o desvio na resposta. Nem um pedido explícito libera. Não existe exceção de acessibilidade |
| **Regra de estilo** (tokens, raios, sombras, anti-padrões da §14, etc.) | Só aceitar se o pedido for **explícito** ("use um gradiente aqui"). Nesse caso: implementar, dizer qual regra foi quebrada e registrar a exceção no `BRAND.md` §7 (data, regra, exceção, motivo). Sem pedido explícito, a IA **NUNCA** conclui sozinha que "aqui cabe uma exceção" |

### 0.3 Arquivos

```
design_system/
├── DESIGN_SYSTEM.md              ← este arquivo (regras)
├── index.css                     ← entrada: importa Tailwind + tokens
├── tokens/
│   ├── primitives.css            ← camada 1: paleta bruta (sobrescrita pela marca)
│   ├── semantic.css              ← camada 2: intenção de uso + dark mode
│   ├── theme.css                 ← ponte Tailwind 4 (@theme): gera os utilitários
│   └── base.css                  ← foco, links, movimento reduzido, etc.
├── templates/
│   ├── BRAND.md                  ← brief de marca que cada produto preenche
│   └── brand.css                 ← sobrescrita de primitivos por produto
└── docs/
    └── NBR17225_CONFORMIDADE.md  ← matriz: os 146 itens da norma × onde são atendidos
```

No projeto:

```css
/* src/app.css */
@import "<caminho>/design_system/index.css";
@import "./brand.css";
```

---

## 1. Princípios

Use-os para desempatar decisões que este documento não cobre.

1. **Acessível antes de bonito.** Uma escolha visual que reduz contraste, área de toque ou clareza perde, sempre.
2. **Conteúdo antes de decoração.** Todo elemento visual precisa transmitir informação ou estrutura. Se pode ser removido sem perda, remova.
3. **Contenção.** Uma cor de destaque, poucos pesos, poucos níveis de elevação. A ênfase só funciona quando é rara.
4. **Previsibilidade.** O mesmo problema tem sempre a mesma solução visual e de interação, em todos os produtos.

---

## 2. Arquitetura de tokens

### 2.1 Duas camadas e uma regra

| Camada | Arquivo | Exemplo | Quem altera |
|---|---|---|---|
| **Primitivos** | `primitives.css` | `--neutral-900`, `--brand-600`, `--radius-control-value` | Design system (padrão) e `brand.css` (marca) |
| **Semânticos** | `semantic.css` | `--text-primary`, `--bg-surface`, `--border-control` | Somente o design system |

**Regra de ouro:** componentes consomem **exclusivamente tokens semânticos**, por meio dos utilitários Tailwind gerados em `theme.css`.

- **NUNCA** use cor literal (`#3b82f6`, `rgb()`, `oklch()`) em componente.
- **NUNCA** use valor arbitrário de design (`bg-[#fff]`, `p-[13px]`, `rounded-[10px]`, `text-[15px]`).
- **NUNCA** referencie primitivos em componentes (`bg-(--brand-600)`).
- **Exceção registrada:** os tokens `--chart-*` são semânticos com valores hex diretos (sem primitivo), porque foram validados como conjunto para daltonismo. Não são tematizáveis pela marca.
- A paleta padrão do Tailwind (`bg-blue-500`, `rounded-2xl`, `shadow-lg`, `backdrop-blur`) **foi removida** em `theme.css` e não compila. Isso é intencional.

### 2.2 Troca de marca

- O produto sobrescreve **apenas primitivos**, em `:root`, no seu `brand.css` (veja `templates/brand.css`).
- Os semânticos referenciam primitivos via `var()`, e o Tailwind usa `@theme inline`. Por isso a troca vale em tempo de execução, sem recompilar.
- A sobrescrita **DEVE** ser feita em `:root`. Sobrescrever primitivos num elemento interno não propaga para os semânticos já resolvidos no `:root`.

### 2.3 Dark mode

- É controlado por `data-theme="light|dark"` no `<html>` (script em `base.css`), com o padrão vindo de `prefers-color-scheme`.
- Só a camada semântica muda. Componentes **NUNCA** usam a variante `dark:` para cor. Se precisar de `dark:`, falta um token semântico: proponha o token em vez de fazer o ajuste local.

---

## 3. Cor

### 3.1 Tokens semânticos → utilitários

| Papel | Token CSS | Utilitário | Uso |
|---|---|---|---|
| Fundo da página | `--bg-canvas` | `bg-canvas` | `<body>`, área atrás de cards. Um degrau abaixo do surface (ΔL 0.035 no claro), para o card se destacar da página |
| Superfície | `--bg-surface` | `bg-surface` | Cards, painéis, tabelas, inputs |
| Elevado | `--bg-raised` | `bg-raised` | Menus, popovers, dialogs |
| Apoio | `--bg-muted` | `bg-muted` | Hover de linha, blocos de código, trilhas |
| Inverso | `--bg-inverse` | `bg-inverse` | Tooltip, snackbar |
| Scrim | `--bg-scrim` | `bg-scrim` | Fundo atrás de modal/drawer |
| Texto principal | `--text-primary` | `text-fg` | Títulos, corpo, valores |
| Texto secundário | `--text-secondary` | `text-fg-secondary` | Descrições, metadados, helper text |
| Placeholder | `--text-placeholder` | `placeholder:text-fg-placeholder` | Exemplo de formato, nunca rótulo |
| Desabilitado | `--text-disabled` | `text-fg-disabled` | Somente componentes inativos |
| Texto inverso | `--text-inverse` | `text-fg-inverse` | Sobre `bg-inverse` |
| Link | `--text-link` | `text-link` | Links (sempre com sublinhado em texto corrido) |
| Borda sutil | `--border-subtle` | `border-line-subtle` | Divisórias, contorno de card |
| Borda padrão | `--border-default` | `border-line` | Grade de tabela, separação forte |
| Borda de controle | `--border-control` | `border-line-control` | **Inputs, selects, checkbox, radio, switch** |
| Borda forte | `--border-strong` | `border-line-strong` | Item selecionado, aba ativa |
| Borda flutuante | `--border-floating` | `border-line-floating` | Borda **e** cor da sombra do que flutua (menu, popover, dialog, toast). Quase preta no claro, cinza médio no escuro |
| Destaque | `--accent` | `bg-accent` | Botão primário, estado ativo, indicadores |
| Destaque hover/ativo | `--accent-hover/active` | `hover:bg-accent-hover` | Estados do botão primário |
| Destaque suave | `--accent-subtle` | `bg-accent-subtle` | Item selecionado em lista/menu |
| Texto na cor da marca | `--accent-text` | `text-accent-fg` | Texto colorido sobre fundos claros |
| Texto sobre destaque | `--on-accent` | `text-on-accent` | Rótulo do botão primário |
| Status (×4) | `--status-{danger,warning,success,info}` | `bg-danger`, `text-danger-fg`, `bg-danger-subtle`, `text-on-danger` | Feedback |
| Perigo hover | `--status-danger-hover` | `hover:bg-danger-hover` | Somente hover do `Button danger` |
| Gráficos (×8) | `--chart-1` … `--chart-8` | `bg-chart-1`, `fill-chart-1`, `stroke-chart-1` | **Somente marcas de dados** em gráficos ([`chart.md`](docs/components/chart.md)). Nunca texto, nunca status, nunca decoração |
| Foco | `--focus-ring` | `outline-focus` | Já aplicado globalmente em `base.css` |

### 3.2 Regras de cor

- **DEVE** haver no máximo **uma** cor de destaque (`accent`) por tela. Ela marca a ação primária, o item ativo e os links. Não é decoração.
  - As cores `chart-*` dentro de um gráfico codificam séries de dados e não contam como cor de destaque.
- **NUNCA** comunique informação só por cor (NBR 5.11.1):
  - status leva **ícone e texto** além da cor;
  - links em texto corrido levam **sublinhado**;
  - erro de campo leva **mensagem em texto**;
  - séries de gráfico levam **rótulo direto ou padrão**, não só legenda colorida;
  - estados selecionado/ativo levam **diferença de forma** (borda, check, peso), não só troca de cor.
- **NUNCA** use texto cinza sobre fundo colorido. Sobre `accent`/`status`, use o `on-*` correspondente.
- **NUNCA** use `#000`/`#fff` puros em superfícies grandes. Os neutros do sistema já são levemente tingidos.

### 3.3 Contratos de contraste (NBR 5.11.3 a 5.11.6)

Os valores padrão passam em todos os pares abaixo, nos dois temas (verificado por cálculo OKLCH → sRGB → luminância relativa). **Toda alteração de primitivos no `brand.css` DEVE ser revalidada nos dois temas.** Um contrato quebrado é defeito de acessibilidade. A página Auditoria do Kitchen Sink calcula estes pares ao vivo no tema e na marca ativos (`kitchen-sink/src/contrast.ts`, que espelha esta tabela). `npm run audit` confere as quatro combinações de tema e marca. O script de CI continua **planejado**.

| Primeiro plano | Sobre | Mínimo | Item NBR |
|---|---|---|---|
| `text-primary` | canvas, surface, raised, muted, `accent-subtle`, `status-*-subtle` | **7:1** | 5.11.2 (recomendação adotada) |
| `text-secondary`, `text-placeholder` | canvas, surface, raised, muted, `accent-subtle`, `status-*-subtle` | **4.5:1** | 5.11.3 |
| `text-link`, `accent-text` | canvas, surface, raised, muted | **4.5:1** | 5.11.3 |
| `accent-text` | `accent-subtle` (item atual de navegação, IconButton pressionado) | **4.5:1** | 5.11.3 |
| `accent`, `line-strong` (indicadores de estado) | `accent-subtle` (barra do item atual, borda do RadioCard marcado) | **3:1** | 5.11.4 |
| `focus-ring` (anel interno do item destacado em menu e combobox) | `accent-subtle` | **3:1** | 5.1.1 / 5.11.6 |
| `status-danger-text` (item destrutivo destacado em menu) | `accent-subtle` | **4.5:1** | 5.11.3 |
| `line-strong` (borda da página atual na paginação) | canvas, surface | **3:1** | 5.11.4 |
| `status-*-text` | canvas, surface, raised, `status-*-subtle` | **4.5:1** | 5.11.3 |
| `on-accent` | accent, accent-hover, accent-active | **4.5:1** | 5.11.3 |
| `on-status-*` | `status-*` | **4.5:1** | 5.11.3 |
| `on-status-danger` | `status-danger-hover` | **4.5:1** | 5.11.3 |
| `text-inverse` | `bg-inverse` | **4.5:1** | 5.11.3 |
| `border-control` | canvas, surface, raised | **3:1** | 5.11.4 |
| `accent`, `status-*` (ícones, indicadores, preenchimentos) | canvas, surface, raised | **3:1** | 5.11.4 / 5.11.5 |
| `chart-1` a `chart-8` (marcas de gráfico) | `bg-surface` (única superfície permitida para gráficos) | **3:1** | 5.11.5 |
| `status-*` (ícone de Alert) | `status-*-subtle` | **3:1** | 5.11.5 |
| `accent` (preenchimento do ProgressBar) | `bg-muted` (trilha) | **3:1** | 5.11.5 |
| `focus-ring` | canvas, surface, raised, muted | **3:1** | 5.11.6 |
| `focus-ring-inverse` | `bg-inverse`, `bg-accent`, `bg-{status}` sólidos | **3:1** | 5.11.6 |
| `text-disabled` | — | isento | 5.11.3 (componente inativo) |
| `border-subtle`, `border-default`, `border-floating` | — | isento (decorativo) | — |

Consequências práticas:

- **`border-subtle` NUNCA é a borda de um controle.** Inputs, selects, checkbox, radio e switch usam `border-line-control`.
- **Contêiner com fundo preenchido** (`bg-inverse`, `bg-accent`, `bg-{status}` sólido) **DEVE** ter `data-surface="inverse"`. Isso troca o anel de foco para `--focus-ring-inverse`. Sem o atributo, o anel padrão fica 1:1 sobre `bg-inverse` (claro) e 2.6:1 sobre `bg-accent` (escuro). Vale para Toast/snackbar escuro, Tooltip com conteúdo focável, sidebar inversa e banners da marca.
- **Estados com significado** (marcado/desmarcado, ligado/desligado, aba ativa, página atual) **DEVEM** ter um indicador visual (check, preenchimento, borda, sublinhado) com **≥ 3:1 contra a aparência do estado oposto**, além de não depender só de cor (5.11.1). **Peso de fonte sozinho não conta como indicador.**
- **Item destacado em lista** (DropdownMenu, Combobox, Tabs) usa **anel `focus-ring` interno**, não só fundo. No tema escuro `bg-muted` e `bg-raised` são o mesmo tom (1:1).
- **Tailwind 4:** `outline-none` define `--tw-outline-style: none`, e `outline-2` herda esse estilo. Num elemento com `outline-none`, o anel em variante precisa de `outline-solid` junto: `data-focus-visible:outline-2 data-focus-visible:outline-solid`.
- *Interpretação do sistema:* hover e pressed são feedback transitório e ficam fora da exigência de 3:1 "entre seus estados" do item 5.11.4. A norma não define quais estados contam; essa leitura segue a WCAG 1.4.11.
- Texto "grande" para a norma (NBR 3.57) é **≥ 24px normal ou ≥ 18.66px negrito**. Só nesse caso o mínimo de texto cai para 3:1. Na dúvida, aplique 4.5:1.

---

## 4. Tipografia

### 4.1 Famílias

| Token | Utilitário | Uso |
|---|---|---|
| `--font-family-sans` | `font-sans` | Todo texto de interface (padrão) |
| `--font-family-display` | `font-display` | Títulos H1/H2 e display. Pode ser igual a sans |
| `--font-family-mono` | `font-mono` | Código, IDs, hashes |

- **No máximo 2 famílias** por produto, mais a mono.
- O produto escolhe as fontes no `BRAND.md`. **PREFIRA** fontes com personalidade e boa legibilidade (veja §14) em vez dos padrões genéricos.

### 4.2 Escala fechada

| Utilitário | Tamanho | Entrelinha | Papel |
|---|---|---|---|
| `text-xs` | 12px | 1.5 | Metadados, timestamps, contadores. **NUNCA** corpo, rótulo de campo ou botão |
| `text-sm` | 14px | 1.5 | UI densa: tabelas, menus, helper text, rótulos em `compact` |
| `text-base` | 16px | 1.5 | Corpo padrão, inputs, botões em interfaces públicas |
| `text-lg` | 18px | 1.5 | Corpo de leitura longa, lead |
| `text-xl` | 20px | 1.4 | Padrão do H3 / subseção |
| `text-2xl` | 24px | 1.3 | Padrão do H2 / seção da página |
| `text-3xl` | 30px | 1.25 | Padrão do H1 em páginas de app |
| `text-4xl` | 36px | 1.2 | H1 em páginas de conteúdo/marketing |
| `text-5xl` | 48px | 1.1 | Display (somente páginas de marketing) |

- **NUNCA** use tamanhos fora da escala. `text-6xl`+ não compila; valores arbitrários (`text-[15px]`) são proibidos.
- **Todos os tamanhos em `rem`** (NBR 5.12.7). **NUNCA** `px` para fonte.
- O nível do heading (`h1`–`h6`) é **semântico** e o tamanho é **visual**. Eles são independentes: o componente `Heading` recebe `level` e `size` separados (NBR 5.3.1).

### 4.3 Pesos

Use só `font-normal` (400), `font-medium` (500), `font-semibold` (600) e, em display, `font-bold` (700).

- Corpo: 400. Rótulos, botões, cabeçalhos de tabela: 500. Títulos: 600.
- **PREFIRA** criar hierarquia com **cor (`fg` vs `fg-secondary`) e peso** antes de aumentar tamanho.

### 4.4 Espaçamento de texto (NBR 5.12.1 a 5.12.4)

A norma aceita duas proposições para cada item: (1) o texto já tem o espaçamento, ou (2) existe um mecanismo, que pode ser do navegador ou de tecnologia assistiva (NBR 3.36), e nada se perde quando ele é aplicado.

| Item | Proposição adotada | Regra |
|---|---|---|
| 5.12.1 Entrelinha ≥ 1.5× | **(1)** em todo bloco de texto | `leading-normal` (1.5) em parágrafos, listas, células, helper text. Títulos usam 1.1–1.4 pela proposição (2) |
| 5.12.2 Parágrafos ≥ 2× | **(1)** em texto longo (`Prose`) · **(2)** no restante da interface | `Prose` (termos, artigos, ajuda, qualquer sequência de parágrafos) aplica `2em` entre parágrafos por padrão. Fora dele, o layout DEVE suportar o espaçamento aumentado sem perda |
| 5.12.3 Letras ≥ 0.12× | **(2)** | Idem. O DS já parte de 0.06em em todo o texto (identidade); 0.12em do usuário DEVE funcionar por cima |
| 5.12.4 Palavras ≥ 0.16× | **(2)** | Idem |

Para a proposição (2) valer, todo componente **DEVE**:

- **NUNCA** ter altura fixa em contêiner de texto (`h-*` em elementos com texto). Use `min-h-*` e padding.
- **NUNCA** truncar texto essencial com `truncate`/`line-clamp` sem oferecer o texto completo (expandir, título visível ou página de detalhe).
- Continuar legível, sem sobreposição nem corte, com entrelinha 1.5, parágrafo 2em, letras 0.12em e palavras 0.16em aplicados por estilo do usuário. O `npm run audit` do Kitchen Sink aplica esse estilo em todas as páginas e procura texto cortado e rolagem horizontal.

> *Interpretação do sistema:* a norma não define "bloco de texto". Títulos, rótulos de botão e badges são tratados como não-blocos e atendem pela proposição (2). A proposição (2) é permitida pela norma, já que "mecanismo" pode ser do navegador ou de tecnologia assistiva (NBR 3.36), mas a norma indica preferência pela (1). Por isso a (1) é usada onde o texto é de fato um bloco de leitura (`Prose`), e a (2) nos textos curtos de interface.

### 4.5 Medida e alinhamento

- Blocos de texto corrido: **`max-w-reading` (60ch ≈ 65–75 caracteres reais em fonte proporcional)**. **NUNCA** ultrapassar 80 caracteres por linha (NBR 5.12.6, requisito). Ao trocar a fonte da marca, confira uma linha cheia. **NUNCA** `max-w-prose`: é um valor fixo do Tailwind (65ch) que ignora o token.
- Texto alinhado à **esquerda** (NBR 5.12.5). **NUNCA** `text-justify`. Centralizado só em blocos de até 2 linhas (título de empty state, por exemplo).

### 4.6 Números e formatos pt-BR

- `tabular-nums` em tabelas, preços, métricas, contadores e datas em coluna (já aplicado em `<table>` e `[data-numeric]`).
- Números em tabela alinhados à **direita**. Texto à esquerda.
- Formatos: `R$ 1.234,56` · `30/11/2026` · `14:05` · `1.234` · `12,5%`. Use `Intl.NumberFormat("pt-BR")` e `Intl.DateTimeFormat("pt-BR")`. **NUNCA** formate na mão.

---

## 5. Espaçamento e layout

### 5.1 Escala de espaçamento (base 4px)

Multiplicadores permitidos em `p-*`, `m-*`, `gap-*`, `space-*`, `inset-*`:

| Utilitário | 0 | 1 | 2 | 3 | 4 | 6 | 8 | 12 | 16 | 24 |
|---|---|---|---|---|---|---|---|---|---|---|
| px | 0 | 4 | 8 | 12 | 16 | 24 | 32 | 48 | 64 | 96 |

- **NUNCA** use `5`, `7`, `9`, `10`, `11`, frações (`0.5`, `1.5`, `2.5`) ou valores arbitrários. Única exceção: `px` (1px) para bordas.
- Esta lista vale para **espaçamento** (`p`, `m`, `gap`, `space`, `inset`). **Dimensões internas** de componentes (`w-*`, `h-*`, `size-*`, `translate-*`) podem usar qualquer múltiplo inteiro de 4px, mas devem estar definidas na spec do componente, nunca escolhidas na hora.
- Ritmo padrão:
  - dentro de um componente: `gap-2`/`gap-3`;
  - entre campos de formulário: `gap-6`;
  - entre seções de uma página: `gap-12`;
  - padding de card: `p-4` (compact) ou `p-6` (comfortable).

### 5.2 Breakpoints e reflow

Use os breakpoints padrão do Tailwind, em rem: `sm` 40rem (640px), `md` 48rem (768px), `lg` 64rem (1024px), `xl` 80rem (1280px), `2xl` 96rem (1536px).

- **Mobile-first.** O layout **DEVE** funcionar a partir de **320px de largura** sem rolagem horizontal e sem perda de conteúdo ou função (NBR 5.10.4). Isso equivale a 1280px com 400% de zoom.
- Exceção permitida: tabelas de dados, gráficos e mapas podem rolar horizontalmente **dentro do próprio contêiner**. Esse contêiner **DEVE** ter `tabIndex={0}`, `role="region"` e `aria-label` para ser rolável pelo teclado.
- **NUNCA** bloqueie orientação (NBR 5.10.3).

### 5.3 Contêineres

| Utilitário | Largura | Uso |
|---|---|---|
| `max-w-reading` | 60ch | Texto corrido, artigos, termos |
| `max-w-form` | 40rem | Formulários de coluna única, páginas de configuração |
| `max-w-page` | 80rem | Páginas de app e dashboards (ou 100% em telas de dados) |

### 5.4 Densidade

- `comfortable` (padrão): interfaces públicas e SaaS de uso eventual.
- `compact`: tabelas e telas administrativas de uso intenso. Ative com `data-density="compact"` no contêiner.
- A densidade **nunca** reduz alvos abaixo do mínimo (§9.1) nem fontes abaixo de `text-sm` para conteúdo.

### 5.5 Camadas (z-index)

Use **somente** estes tokens, com a sintaxe `z-(--z-modal)`. **NUNCA** use `z-10`, `z-50`, `z-[999]`.

| Token | Valor | Uso |
|---|---|---|
| `--z-base` | 0 | Conteúdo |
| `--z-sticky` | 10 | Header fixo, colunas fixas |
| `--z-dropdown` | 20 | Menus e painéis **sem portal**, fora de modais |
| `--z-drawer` | 30 | Drawer + scrim |
| `--z-modal` | 40 | Dialog + scrim |
| `--z-popover` | 50 | Tudo o que o React Aria renderiza em portal (Tooltip, Popover, DropdownMenu, lista do Combobox): sempre acima de modais |
| `--z-toast` | 60 | Notificações |
| `--z-skiplink` | 70 | Link "Pular para o conteúdo" |

---

## 6. Forma: raio, borda e elevação

### 6.1 Raios

| Utilitário | Padrão | Teto | Uso |
|---|---|---|---|
| `rounded-indicator` | 4px | 4px | Checkbox, badge, tag, tooltip |
| `rounded-control` | 6px | 6px | Botão, input, select, item de menu |
| `rounded-container` | 8px | 8px | Card, dialog, popover, drawer, alert |
| `rounded-full` | — | — | **Somente** avatar, switch, radio, indicador de status (ponto) |
| `rounded-none` | 0 | — | Tabelas, áreas full-bleed |

A marca pode **diminuir** os raios (até 0), **nunca** aumentar. **NUNCA** use `rounded-full` em botões ou inputs.

### 6.2 Bordas e separação

- **Superfícies são planas.** A página (`bg-canvas`) fica um degrau abaixo do card (`bg-surface`), e o card leva borda `1px` (`border-line-subtle`). **Nunca** acrescente sombra a esse par: sombra é só do que flutua (§6.3).
- Agrupe informação dentro de um card com **espaçamento e divisórias** (`divide-y divide-line-subtle`), nunca com outro card.

### 6.3 Elevação (3 níveis)

| Nível | Implementação | Uso |
|---|---|---|
| **Flat** | `bg-surface border border-line-subtle` | Cards, painéis, tabelas (99% dos casos) |
| **Raised** | `bg-raised shadow-raised border border-line-floating` | Dropdown, popover, combobox, tooltip rico |
| **Overlay** | `bg-raised shadow-overlay border border-line-floating` + scrim | Dialog, drawer, toast |

- **Sombra dura** (padrão): sem desfoque, deslocada na diagonal (2px no Raised, 6px no Overlay), na cor de `--border-floating`. Todo elemento com sombra tem borda `border-line-floating`, da mesma cor da sombra: sem ela, o bloco de sombra fica solto do painel. No escuro o token é cinza médio, para a sombra não virar um bloco branco.
- A marca pode trocar o estilo sobrescrevendo `--shadow-raised-value` e `--shadow-overlay-value` no `brand.css`. Continua proibido sombra colorida, glow e blur (§14).
- A sombra é só reforço visual. Em alto contraste (`forced-colors`) o navegador a remove; o que separa o painel é a borda.

**NUNCA** use sombra em card estático, botão ou input.

---

## 7. Movimento

| Token | Duração | Uso |
|---|---|---|
| `--duration-fast` | 120ms | Hover, mudança de cor/opacidade |
| `--duration-base` | 200ms | Abrir menu/popover, expandir accordion |
| `--duration-slow` | 280ms | Drawer, dialog |

Curvas: `ease-standard` (padrão), `ease-out` (entrada), `ease-in` (saída). Uso: `transition-colors duration-(--duration-fast) ease-standard`.

Regras:

- Animação existe para **explicar mudança de estado** (de onde veio, para onde foi). **NUNCA** para decorar.
- **NUNCA** use animação que comece sozinha, dure mais de 5s e rode em paralelo ao conteúdo (NBR 5.15.1). Isso proíbe:
  - carrossel automático;
  - shimmer infinito em skeleton;
  - ícones pulsando;
  - fundos animados;
  - contadores animados em loop.
- O spinner (`animate-spin`) é o único loop permitido, e só enquanto a ação bloqueia a interação.
- `prefers-reduced-motion` é tratado globalmente em `base.css` (NBR 5.15.2): movimento é removido, cor e opacidade continuam.
- **NUNCA** algo piscar mais de 3 vezes por segundo (NBR 5.15.3 e 5.15.4).
- **NUNCA** parallax, scroll-jacking ou `scroll-behavior: smooth` forçado.

---

## 8. Ícones e imagens

### 8.1 Ícones

- **Uma** biblioteca por produto (definida no `BRAND.md`; padrão: Lucide), traço consistente.
- Tamanho atrelado ao texto: 16px com `text-sm`, 20px com `text-base`/`text-lg`.
- Ícones servem para **ação** (botão) e **status** (alert, badge de status, validação). **NUNCA** para decorar títulos, itens de lista, badges neutros ou cards de feature.
- **Exceção:** os itens de primeiro nível da navegação principal (`Sidebar`) podem ter ícones, em **todos** os itens ou em **nenhum**.
- Ícone ao lado de texto: `aria-hidden="true"` (NBR 5.2.3).
- Ícone sozinho em botão: o botão **DEVE** ter nome acessível (`aria-label`) e tooltip visível com o mesmo texto (NBR 5.2.2, 5.8.3, 5.13.7).
- Mesma ação = mesmo ícone e mesmo rótulo em todo o produto (NBR 5.8.4, 5.8.5). Mantenha uma tabela "ação → ícone → rótulo" no `BRAND.md` quando houver mais de 10 ações.

### 8.2 Imagens

- O componente `Image` **exige** a prop `alt`: string descritiva, ou `""` explícito quando decorativa (NBR 5.2.1, 5.2.3).
- Imagem complexa (gráfico, diagrama, infográfico) **DEVE** ter descrição detalhada adjacente ou link para ela. Para gráficos: "Ver dados em tabela" (NBR 5.2.4).
- **NUNCA** use imagem de texto. Logotipo é a exceção (NBR 5.2.5).

---

## 9. Matriz de estados interativos

Todo componente interativo **DEVE** implementar os estados aplicáveis:

| Estado | Regra visual | Regra técnica |
|---|---|---|
| **Default** | Contorno do controle ≥ 3:1 (`border-line-control`) ou fundo sólido (`bg-accent`) | — |
| **Hover** | Troca de fundo/borda um passo na escala (`accent` → `accent-hover`; transparente → `bg-muted`) | Só em `@media (hover: hover)` (o Tailwind 4 já faz isso). Hover **nunca** revela conteúdo ou ação exclusivos |
| **Focus-visible** | Outline 2px `--focus-ring` com offset 2px (global). Dentro de contêiner preenchido: `data-surface="inverse"` no contêiner (§3.3) | **NUNCA** `outline-none` sem substituto. **NUNCA** `ring-*` para foco (some em alto contraste) |
| **Active/Pressed** | `accent-active` / `bg-muted` mais escuro. Toggles: `aria-pressed` + indicador de forma | A ação dispara no **soltar** (`click`), nunca em `pointerdown`/`mousedown` (NBR 5.8.11) |
| **Selected/Checked** | Indicador de forma (check, preenchimento, borda `line-strong`, sublinhado de 2px) com ≥ 3:1 contra o estado oposto, além da cor. Peso 600 pode acompanhar, nunca sozinho | `aria-selected` / `aria-checked` / `aria-current` |
| **Disabled** | `opacity-50`, cursor padrão, sem efeito de hover | Ação que pode ficar disponível: **PREFIRA** manter habilitada e explicar o erro ao acionar. Se desabilitar, o motivo **DEVE** estar em texto visível próximo, nunca só em tooltip. `disabled` nativo para itens de formulário; `aria-disabled="true"` quando o elemento precisa continuar focável |
| **Loading** | Botões: spinner centralizado sobre o conteúdo; o rótulo continua no DOM com `opacity-0` (**largura preservada**, nome acessível mantido, rótulo nunca trocado). Áreas de conteúdo: skeleton estático ou spinner com texto ("Carregando relatório…") | Botão: `aria-disabled="true"`, continua focável, clique repetido ignorado. Contêiner: `aria-busy="true"`. Início e conclusão anunciados na região de status (NBR 5.13.8) |
| **Error** | Borda `border-danger`, ícone + mensagem `text-danger-fg` | `aria-invalid="true"` + `aria-describedby` apontando para a mensagem (NBR 5.9.9) |
| **Empty** | Componente `EmptyState`: o que é, por que está vazio, próxima ação | — |
| **Read-only** | Sem borda de controle, fundo `bg-muted`, texto `text-fg` | `readOnly`, continua focável e copiável |

### 9.1 Alvos de toque (NBR 5.8.6 e 5.8.7)

| Contexto | Mínimo |
|---|---|
| Ponteiro fino (mouse) | **36px** de altura (`h-control-sm`); padrão 40px (`h-control-md`) |
| Ponteiro grosso (touch) | **44 × 44px** (automático via `@media (pointer: coarse)`) |
| Piso absoluto (requisito) | **24 × 24px**, ou espaçamento que complete 24px. Ex.: ícone de ação em linha de tabela densa |
| Exceção | Links dentro de frases (NBR 5.8.7) |

---

## 10. Acessibilidade: regras operacionais

> A matriz completa (146 itens, um a um) está em [`docs/NBR17225_CONFORMIDADE.md`](docs/NBR17225_CONFORMIDADE.md). Esta seção resume o que a IA aplica em todo código.

### 10.1 Estrutura e semântica

- `<html lang="pt-BR">`. Trechos em outro idioma levam `lang` (NBR 5.13.2, 5.13.3).
- `<title>` único por rota: `"Página — Produto"` (NBR 5.13.1).
- Regiões nativas: `<header>`, `<nav>`, `<main>`, `<aside>`, `<footer>`.
  - Um único `header`, `main` e `footer` de página.
  - Vários `nav`/`aside` levam `aria-label` distintos (NBR 5.4.1 a 5.4.5).
  - Todo conteúdo fica dentro de alguma região.
- Um único `h1` por página. Hierarquia sem pular níveis. Toda seção tem heading, que pode ser `sr-only` (NBR 5.3).
- Listas reais (`ul`/`ol`/`dl`). Lista sem marcador visual leva `role="list"` (Safari remove a semântica).
- Tabela de dados usa `<table>` com `<caption>` (visível ou `sr-only`) e `<th scope>`. **NUNCA** tabela para layout. **NUNCA** grid de `div` para dados tabulares (NBR 5.6).
- **Elementos nativos primeiro** (NBR 5.13.11): `<button>`, `<a href>`, `<input>`, `<select>`, `<dialog>`, `<details>`.
  - Componentes sem equivalente nativo (combobox, menu, tabs, tooltip, popover, date picker) usam **React Aria Components** (`react-aria-components`), a única biblioteca headless do sistema. Ela implementa o ARIA APG e cobre todos esses casos (o Radix não tem Combobox).
  - **Modais** (`Dialog`, `AlertDialog`, `Drawer`) também usam o `Modal` do React Aria, e não `<dialog>` com `showModal()`, que deixaria inertes os menus, tooltips e listas renderizados em portal. Exceção justificada em [`dialog.md`](docs/components/dialog.md).
  - **NUNCA** escreva ARIA à mão para recriar o que existe nativamente.
- **NUNCA** `<div onClick>` / `<span onClick>`.
- Links **navegam**, botões **executam** (NBR 5.7.2, 5.8.2). **NUNCA** `<a>` sem `href`; **NUNCA** botão que só faz `navigate()`.
- Ordem do DOM = ordem visual (NBR 5.10.2, 5.13.6). **NUNCA** `tabIndex` > 0. **NUNCA** `order`/`flex-direction: *-reverse` que inverta a leitura.
- **NUNCA** coloque conteúdo significativo em `::before`/`::after` (NBR Anexo A.1.4).

### 10.2 Teclado e foco

- Tudo operável por teclado, com os padrões do ARIA APG (NBR 5.1.12, 5.1.15):
  - Tab entre componentes;
  - setas dentro de compostos (menu, tabs, radio, listbox);
  - Enter/Espaço aciona;
  - Esc fecha.
- **Link "Pular para o conteúdo"** é o primeiro focável de toda página, visível ao receber foco (NBR 5.7.12).
- Dialog/Drawer:
  - foco vai para o dialog ao abrir;
  - o foco fica preso dentro dele enquanto aberto;
  - Esc fecha;
  - ao fechar, o foco volta ao gatilho (NBR 5.1.4, 5.1.6).
- Elemento focado nunca fica escondido sob header/footer fixos ou toasts (NBR 5.1.3). O `AppShell` define `--sticky-top`/`--sticky-bottom`.
- Atalhos de teclado globais **sempre** com modificador (Ctrl/Alt/⌘) (NBR 5.1.10).
- **Nada muda de contexto** em foco, hover ou durante a digitação/seleção:
  - `select` não navega no `onChange`;
  - filtros que trocam de página usam botão "Aplicar" ou avisam antes (NBR 5.8.9, 5.8.10).

### 10.3 Formulários (NBR 5.9)

Anatomia fixa do `FormField`, sempre nesta ordem (NBR 5.9.2, 5.9.5):

```
Rótulo (obrigatório)          ← <label for>, sempre visível, acima do campo
Texto de ajuda                ← id ligado via aria-describedby
⚠ Mensagem de erro            ← id ligado via aria-describedby, só quando há erro
[ campo ]
```

- Rótulo **visível** e associado (`<label htmlFor>`). **NUNCA** placeholder como rótulo (NBR 5.9.1, 5.9.3).
- Campo obrigatório: rótulo com o texto **"(obrigatório)"** + `aria-required="true"` no controle (NBR 5.9.7). Asterisco sozinho não basta.
- `<form noValidate>`: a validação é do produto. **NUNCA** use o atributo `required` nem os balões nativos de validação: são inconsistentes, não seguem o tema e não entram no resumo de erros.
- Grupos (radio, checkbox, endereço, data em partes) usam `<fieldset>` + `<legend>` (NBR 5.9.6).
- `type`, `inputMode` e `autoComplete` corretos em todo campo de dado pessoal (`name`, `email`, `tel`, `postal-code`, `cc-number`, `one-time-code`, `current-password`, `new-password`) (NBR 5.9.8, 5.13.9).
- Inputs com `text-base` (16px) em mobile (evita o zoom forçado do iOS).
- Validação:
  - **no envio** (e no `blur` só depois de a pessoa ter editado o campo);
  - **NUNCA** a cada tecla;
  - **NUNCA** desabilite o botão de envio como forma de validação.
- Erro (NBR 5.9.9, 5.9.10):
  - mensagem **em texto**, nomeando o campo e dizendo como corrigir. Ex.: "Informe a data de nascimento no formato dd/mm/aaaa";
  - com 2 ou mais erros, mostre um **resumo no topo** com links para cada campo e mova o foco para o resumo.
- Todo formulário tem botão de envio explícito (NBR 5.9.14). **NUNCA** envie automaticamente ao preencher o último campo.
- **Formulários críticos** (NBR 3.19: financeiro, jurídico, alteração/exclusão de dados do usuário, provas) **DEVEM** ter etapa de revisão, confirmação explícita ou desfazer (NBR 5.9.12).
- Não peça de novo um dado já informado no mesmo processo. Ofereça "usar o mesmo endereço" (NBR 5.9.15).
- Autenticação (NBR 5.9.18):
  - permitir colar e usar gerenciador de senhas;
  - botão "mostrar senha";
  - OTP com `autoComplete="one-time-code"`;
  - **NUNCA** bloquear `paste`;
  - CAPTCHA só com alternativa em outra modalidade (Anexo A.1.1).

### 10.4 Feedback e mensagens de status (NBR 5.13.8)

- Mensagens que aparecem sem receber foco são anunciadas com **`announce()`** ([`status-region.md`](docs/components/status-region.md)). Ele usa as regiões vivas que o `AppShell` monta uma vez:
  - educada (`role="status"`) para sucesso, informação e "3 resultados encontrados";
  - assertiva (`role="alert"`) só para erros que exigem atenção imediata.
- A região viva **DEVE** existir no DOM antes da mensagem ser inserida. Por isso **NUNCA** crie `role="status"`/`role="alert"` junto com a mensagem.
- Mensagem que recebe foco (resumo de erros, dialog) **não** é anunciada também: o foco já faz o leitor ler.
- Toast:
  - some sozinho só se for informativo, com ≥ 6s e pausa no hover/foco;
  - toast com **ação** (ex.: "Desfazer") **NUNCA** some sozinho;
  - **NUNCA** use toast para erro de formulário: o erro fica junto ao campo.
- Todo acionamento tem retorno perceptível: estado de loading, mudança visível ou mensagem (NBR 5.8.15).

### 10.5 Conteúdo adicional: tooltip, hover card, popover (NBR 5.1.7 a 5.1.9)

- Tooltip **apenas** repete informação disponível de outra forma (ex.: rótulo de IconButton). **NUNCA** é a única fonte de uma informação (Anexo A.1.3).
- Tooltip:
  - abre em hover **e** foco;
  - permanece enquanto o ponteiro está sobre o gatilho **ou sobre o próprio tooltip**;
  - fecha com **Esc** sem mover o foco;
  - não some por timer.
- **NUNCA** use o atributo `title` como tooltip.
- **NUNCA** esconda ações que só aparecem no hover (ex.: botões de linha de tabela visíveis apenas no hover). Elas ficam sempre visíveis ou num menu "Mais ações" acessível.
- Menus abrem por **clique/Enter**, não por hover.

### 10.6 Ponteiro, gestos e arrastar (NBR 5.8.12 a 5.8.14)

- Todo gesto multiponto ou de trajeto (pinça, swipe) tem alternativa com toque/clique simples (botões).
- Todo arrastar tem alternativa sem arrastar:
  - reordenar: botões "Mover para cima/baixo" ou menu "Mover para…";
  - slider: clique na trilha + setas do teclado + campo numérico.
- **NUNCA** funcionalidade por movimento do aparelho (sacudir, inclinar) sem alternativa.

### 10.7 Tempo e atualização (NBR 5.16)

- Sessão com expiração: aviso **antes** de expirar, com opção "Continuar conectado" (NBR 5.16.2). Após reautenticar, os dados preenchidos são preservados (NBR 5.16.5 adotada).
- Conteúdo que se atualiza sozinho em paralelo (dashboards ao vivo, feeds) tem **pausar** ou controle de frequência (NBR 5.16.3). Feeds: "12 novos itens: mostrar", nunca inserir e empurrar o conteúdo.
- **NUNCA** abra modal ou interrupção espontânea (promoção, pesquisa, novidades) durante uma tarefa (NBR 5.16.4 adotada).
  - **Única exceção:** o `SessionTimeoutDialog` ([`session-timeout.md`](docs/components/session-timeout.md)), que é o mecanismo exigido pela 5.16.2 para evitar perda de dados. Ele também é o único que pode abrir sobre outro dialog.

### 10.8 Links

- Texto do link descreve o destino sozinho. **NUNCA** "clique aqui"/"saiba mais" sem complemento acessível (NBR 5.7.3).
- Link que abre nova aba ou leva para site externo: ícone + texto oculto "(abre em nova aba)" (NBR 5.7.6, 5.7.8).
- Link para arquivo: formato e tamanho no texto, como "Relatório anual (PDF, 2,4 MB)" (NBR 5.7.7).
- Card clicável: **um único** link, no título, com a área estendida via pseudo-elemento. Nunca imagem e título como dois links para o mesmo destino (NBR 5.7.10).
- Navegação e mecanismo de ajuda na **mesma posição** em todas as páginas (NBR 5.7.15, 5.7.16).
- Breadcrumb ou indicação da página atual com `aria-current="page"` (NBR 5.7.14).

### 10.9 Mídia (NBR 5.14)

Responsabilidade do produto. O componente de player do sistema (quando existir) **DEVE**:

- suportar `<track kind="captions">`;
- nunca tocar áudio automaticamente por mais de 3s;
- ter controles de volume independentes.

Legendas, audiodescrição e janela de Libras são exigidas conforme a matriz.

---

## 11. Catálogo de componentes

> Todo componente aceita `className` para layout externo (margem, grid, largura) e **nunca** para sobrescrever cor, raio ou tipografia internos.

**Antes de criar ou alterar um componente, a IA DEVE ler a spec dele em `docs/components/`.** A spec prevalece sobre o resumo desta tabela. Componentes ainda sem spec seguem o contrato resumido abaixo, mais o modelo em [`docs/components/_TEMPLATE.md`](docs/components/_TEMPLATE.md).

| Spec | Componentes | Status |
|---|---|---|
| [`button.md`](docs/components/button.md) | Button, IconButton, ButtonLink | ✅ Lote A |
| [`form-field.md`](docs/components/form-field.md) | FormField, Fieldset | ✅ Lote A |
| [`input.md`](docs/components/input.md) | Input, Textarea | ✅ Lote A |
| [`select.md`](docs/components/select.md) | Select | ✅ Lote A |
| [`checkbox-radio.md`](docs/components/checkbox-radio.md) | Checkbox, Radio, RadioCard | ✅ Lote A |
| [`switch.md`](docs/components/switch.md) | Switch | ✅ Lote A |
| [`app-shell.md`](docs/components/app-shell.md) | AppShell, SkipLink, PageContainer, AppFooter, `useDocumentTitle` | ✅ Lote B |
| [`topbar.md`](docs/components/topbar.md) | Topbar | ✅ Lote B |
| [`sidebar.md`](docs/components/sidebar.md) | Sidebar | ✅ Lote B |
| [`page-header.md`](docs/components/page-header.md) | PageHeader | ✅ Lote B |
| [`heading.md`](docs/components/heading.md) | Heading, Section | ✅ Lote B |
| [`card.md`](docs/components/card.md) | Card | ✅ Lote B |
| [`prose.md`](docs/components/prose.md) | Prose | ✅ Lote B |
| [`status-region.md`](docs/components/status-region.md) | AnnouncerProvider, `useAnnounce` | ✅ Lote C |
| [`toast.md`](docs/components/toast.md) | ToastProvider, `useToast` | ✅ Lote C |
| [`alert.md`](docs/components/alert.md) | Alert | ✅ Lote C |
| [`badge.md`](docs/components/badge.md) | Badge | ✅ Lote C |
| [`loading.md`](docs/components/loading.md) | Spinner, Skeleton, SkeletonText, Loadable, `useDelayedFlag` | ✅ Lote C |
| [`progress-bar.md`](docs/components/progress-bar.md) | ProgressBar | ✅ Lote C |
| [`empty-state.md`](docs/components/empty-state.md) | EmptyState | ✅ Lote C |
| [`error-summary.md`](docs/components/error-summary.md) | ErrorSummary, `focusFormTarget` | ✅ Lote C |
| [`tooltip.md`](docs/components/tooltip.md) | Tooltip (automático no IconButton) | ✅ Lote D |
| [`popover.md`](docs/components/popover.md) | Popover | ✅ Lote D |
| [`dialog.md`](docs/components/dialog.md) | Dialog, AlertDialog, Drawer | ✅ Lote D |
| [`dropdown-menu.md`](docs/components/dropdown-menu.md) | DropdownMenu, MenuItem, MenuSeparator | ✅ Lote D |
| [`combobox.md`](docs/components/combobox.md) | Combobox | ✅ Lote D |
| [`tabs.md`](docs/components/tabs.md) | Tabs | ✅ Lote D |
| [`table.md`](docs/components/table.md) | Table | ✅ Lote D |
| [`breadcrumb.md`](docs/components/breadcrumb.md) | Breadcrumb | ✅ Lote D |
| [`pagination.md`](docs/components/pagination.md) | Pagination | ✅ Lote D |
| [`tag.md`](docs/components/tag.md) | TagList (filtros removíveis) | ✅ Lote D |
| [`date-field.md`](docs/components/date-field.md) | DateField, `parseBrDate`, `formatBrDate` | ✅ Lote E |
| [`file-upload.md`](docs/components/file-upload.md) | FileUpload, `toUploadItems` | ✅ Lote E |
| [`chart.md`](docs/components/chart.md) | ChartFrame, ChartLegend, BarList; paleta `--chart-1..8` | ✅ Lote E |
| [`session-timeout.md`](docs/components/session-timeout.md) | SessionTimeoutDialog, `useSessionTimeout` | ✅ Lote E |

### 11.1 Ações

| Componente | Variantes | Contrato essencial |
|---|---|---|
| `Button` | `primary`, `secondary`, `ghost`, `danger` | `<button type>` nativo. Um `primary` por região. Rótulo = verbo + objeto ("Salvar alterações"). Loading preserva largura |
| `IconButton` | `secondary`, `ghost` | `label` obrigatório → `aria-label` + tooltip. Mínimo 36×36 (44 no touch) |
| `ButtonLink` | mesmas do Button | `<a href>` com visual de botão, para navegação |
| `DropdownMenu` | — | Abre por clique/Enter/Espaço/↓; setas navegam; Esc fecha e devolve o foco; itens destrutivos em `danger-fg` com confirmação |

### 11.2 Formulários

| Componente | Contrato essencial |
|---|---|
| `FormField` | Anatomia fixa §10.3. Gera ids e liga `htmlFor`/`aria-describedby`/`aria-invalid` automaticamente |
| `Input` / `Textarea` | `border-line-control`, `bg-surface`, `min-h-control-md`. Textarea redimensionável na vertical |
| `Select` | `<select>` nativo por padrão. Combobox (com busca) só acima de ~15 opções |
| `Checkbox` / `Radio` | Nativos estilizados (`appearance-none` + estado visual próprio). Rótulo clicável à direita. Grupo em `fieldset` |
| `Switch` | `<input type="checkbox" role="switch">` nativo. Efeito **imediato** (sem botão salvar). Rótulo descreve a configuração, não o estado |
| `DateField` | Campo de texto `dd/mm/aaaa` (formato no hint), normalizado **ao sair do campo**, sem máscara durante a digitação. Calendário **opcional**. Nunca só calendário; nunca `new Date("aaaa-mm-dd")` |
| `FileUpload` | Botão "Selecionar arquivo" sempre presente; arrastar é alternativa, não o único meio |
| `ErrorSummary` | Lista de erros com links para campos; recebe foco no envio com erro |

### 11.3 Feedback

| Componente | Contrato essencial |
|---|---|
| `Alert` | Variantes de status. Ícone + título + texto. Na página, não flutua. `role="alert"` só se surgir dinamicamente e for urgente |
| `Toast` | §10.4. Canto inferior, `z-(--z-toast)`, nunca cobre foco. Se usar `bg-inverse`: `data-surface="inverse"` obrigatório |
| `Badge` | Texto curto, não interativo, sem ícone. Status = fundo sólido do tom + texto preto/branco (`text-on-*`). Neutro = `bg-muted` |
| `TagList` | Filtros aplicados / valores escolhidos, removíveis. Botão remover com nome completo; foco vai à tag vizinha |
| `Skeleton` | **Estático** (sem shimmer). Só após 300ms de espera. Contêiner com `aria-busy` |
| `Spinner` | Só para ações bloqueantes. Acompanha texto ("Carregando relatório…") |
| `EmptyState` | Título + descrição + ação primária. Sem ilustração genérica |
| `ProgressBar` | `role="progressbar"` com `aria-valuenow` e rótulo visível. Sem modo indeterminado (use `Spinner`) |

### 11.4 Navegação

| Componente | Contrato essencial |
|---|---|
| `AppShell` | Regiões nativas, skip link, posição fixa de navegação e ajuda, define `--sticky-top` |
| `Sidebar` | `<nav aria-label>`, item atual com `aria-current="page"` + barra de borda. Modo recolhido (≥ `lg`) com rótulo em tooltip |
| `Topbar` | `<header>`; busca com `role="search"` |
| `Tabs` | Padrão APG (setas, ativação manual se o painel for pesado). Aba ativa com borda inferior `line-strong` |
| `Breadcrumb` | `<nav aria-label="Trilha de navegação">` + `<ol>`; último item `aria-current="page"` |
| `Pagination` | `<nav aria-label="Paginação">`, página atual `aria-current`, botões anterior/próxima com rótulo |
| `SkipLink` | Primeiro focável; visível no foco; `z-(--z-skiplink)` |

### 11.5 Dados e overlays

| Componente | Contrato essencial |
|---|---|
| `Table` | `<table>` + `caption` obrigatório + `th scope`. Ordenação: botão no `th` + `aria-sort`. Seleção: checkbox por linha com rótulo ("Selecionar linha Pedido 123"). Rolagem horizontal em região focável |
| `Card` | Flat (§6.3). Se clicável, um único link no título |
| `Dialog` | `Modal` do React Aria (não `<dialog>` nativo, ver §10.1). Título obrigatório. Foco preso, Esc fecha, foco volta ao gatilho. Nunca dialog sobre dialog |
| `AlertDialog` | Confirmação destrutiva: botão destrutivo com verbo explícito ("Excluir projeto"), foco inicial em "Cancelar" |
| `Drawer` | Como Dialog, lateral. Para formulários auxiliares e detalhes |
| `Tooltip` | §10.5. Somente texto curto e redundante |
| `Popover` | Conteúdo interativo, modal leve (clique fora fecha); Esc fecha; foco volta ao gatilho |
| `Chart` | Paleta `--chart-1..8` (ordem fixa, ≥ 3:1, validada para daltonismo), sempre sobre `bg-surface`; legenda com 2+ séries; descrição com a conclusão; "Ver dados em tabela" |

---

## 12. Padrões

> **Status:** esboço. Detalhamento na próxima etapa.

- **Página de app:** `PageHeader` (h1 + descrição + ações à direita, uma primária) → filtros → conteúdo.
- **Formulário:** coluna única `max-w-form`, rótulos acima, ações no fim alinhadas à esquerda ("Salvar" primário, "Cancelar" secundário).
- **Ação destrutiva:** reversível → executar + toast com "Desfazer". Irreversível → `AlertDialog` com o nome do objeto. Crítica (exclusão de conta) → digitar o nome para confirmar.
- **Carregamento:**
  - < 300ms: nada;
  - 300ms–2s: skeleton estático ou spinner local;
  - > 2s: progresso + texto;
  - nunca spinner de página inteira para atualizar uma parte.
- **Erro de sistema:** o que aconteceu + o que fazer + código para suporte. Nunca "Algo deu errado." sozinho.
- **Vazio:** primeiro uso (explica e convida) ≠ sem resultados de busca (sugere limpar filtros) ≠ erro.
- **Tabela de dados:** filtros acima, contagem de resultados em `role="status"`, ações em massa aparecem ao selecionar, paginação abaixo.

---

## 13. Conteúdo e microcopy (pt-BR)

- Linguagem simples e direta (NBR 5.12.12 adotada). Frases curtas, voz ativa, sem jargão técnico para usuário final.
- Botões: **verbo no infinitivo + objeto** ("Criar fatura", "Exportar CSV"). **NUNCA** "OK", "Enviar" genérico, "Clique aqui".
- Títulos: caixa de frase ("Configurações de conta", não "Configurações De Conta"). **NUNCA** CAIXA ALTA em frases.
- Siglas: por extenso na primeira ocorrência, como "Cadastro de Pessoas Físicas (CPF)", ou `<abbr>` (NBR 5.12.11 adotada).
- Instruções **nunca** dependem de característica sensorial ("clique no botão verde", "no menu à direita") (NBR 5.10.1).
- Sem emojis na interface. Sem exclamações em mensagens de sistema.
- **Dados de exemplo realistas e brasileiros:** nomes, CPF/CNPJ fictícios válidos em formato, endereços com CEP, valores em R$. **NUNCA** "Lorem ipsum", "John Doe", "Acme Inc.", "Item 1, Item 2".

---

## 14. Anti-padrões e disciplina visual

> Regras binárias para afastar a "estética média" de interfaces geradas por IA. Cada uma foi conferida contra a NBR 17225; onde há interação, a norma prevalece.

### 14.1 Cor e superfície

1. **NUNCA** gradientes decorativos: em texto, botões, bordas, fundos de card, hero ou ícones. Cores sólidas.
2. **NUNCA** glassmorphism, `backdrop-blur`, vidro fosco, brilho, glow ou sombra colorida (namespace `blur` removido).
3. **NUNCA** a combinação genérica roxo/azul/índigo como marca padrão. A marca vem do `BRAND.md`.
4. **NUNCA** mais de uma cor de destaque por tela. Status não é decoração: verde/vermelho só com significado.
5. **NUNCA** fundos decorativos: blobs, malhas, grades pontilhadas, ruído, formas flutuantes.
6. **NUNCA** borda + sombra + mudança de fundo ao mesmo tempo para separar a mesma coisa. Um recurso só.

### 14.2 Forma e profundidade

7. **NUNCA** sombra em card estático. Sombra só no que flutua de verdade (dropdown, popover, dialog).
8. **NUNCA** card dentro de card. Agrupe com espaçamento e `divide-y`.
9. **NUNCA** raio acima do teto (4 / 6 / 8px). **NUNCA** botão ou input `rounded-full`.
10. **NUNCA** borda lateral colorida grossa em card como "destaque" (`border-l-4`).
11. **NUNCA** separar campos de formulário por fundo com 2–4% de diferença: controles exigem `border-line-control` (≥ 3:1). A diferença sutil de fundo vale só para superfícies não interativas.

### 14.3 Tipografia

12. **NUNCA** Inter/Roboto/Arial/system como escolha de marca sem justificativa no `BRAND.md`.
13. **NUNCA** texto com gradiente, sombra ou contorno.
14. **NUNCA** "eyebrow" (rótulo pequeno em caixa alta acima de todo título). No máximo um por página, se tiver função.
15. Espaçamento de letras vem dos tokens (`--tracking-ui`, `--tracking-body`, `--tracking-heading`: 0.06em; `--word-spacing`: 0.08em), aplicados pelas classes de tamanho. **NUNCA** `tracking-*` avulso em componente, nem tracking negativo.
16. **NUNCA** mais de 4 tamanhos de fonte numa mesma tela de app.
17. `tabular-nums` em toda tabela, preço ou métrica.

### 14.4 Ícones e imagens

18. **NUNCA** ícones decorativos em títulos, itens de lista, badges neutros ou parágrafos. Ícone = ação ou status.
19. **NUNCA** ícone dentro de um quadrado/círculo colorido como enfeite ("feature icon tile").
20. **NUNCA** emojis na interface.
21. **NUNCA** ilustrações genéricas (pessoas 3D, isométricos, "blob people") em empty states.

### 14.5 Layout e composição

22. **NUNCA** o template "hero centralizado + 3 cards de feature com ícone + grid de estatísticas".
23. **NUNCA** bento grid em interface de aplicação.
24. **NUNCA** centralizar blocos de texto com mais de 2 linhas.
25. **NUNCA** grids de "métricas de vaidade" (números enormes decorativos, "10x mais rápido") em app. Métricas exibem dado real, com contexto (período, variação, unidade).
26. **NUNCA** saudação decorativa no topo de dashboard ("Bem-vindo de volta, João! 👋"). O topo mostra o que exige ação.
27. **NUNCA** espaçamento uniforme em tudo. A distância expressa relação: mais perto = mais relacionado.
28. **NUNCA** badges espalhados ("Novo", "Beta", "Pro", "Popular") sem função real.

### 14.6 Interação

29. **NUNCA** ações reveladas só no hover.
30. **NUNCA** botão de envio desabilitado até o formulário estar válido.
31. **NUNCA** tooltip com informação exclusiva, nem atributo `title`.
32. **NUNCA** `outline: none`/`outline-none` sem substituto. **NUNCA** `ring-*` como foco.
33. **NUNCA** modal para informação não bloqueante; **NUNCA** modal sobre modal; **NUNCA** modal espontâneo.
34. **NUNCA** carrossel automático, animação em loop, skeleton com shimmer, contador animado, parallax.
35. **NUNCA** toast para erro de formulário.
36. **NUNCA** `target="_blank"` sem aviso.
37. **NUNCA** spinner de página inteira para atualizar uma parte.
38. **NUNCA** altura fixa em contêiner com texto.

### 14.7 Texto e conteúdo

39. **NUNCA** jargão de marketing de IA: "potencialize", "revolucione", "eleve", "desbloqueie", "sem esforço", "perfeito", "mágico", "de próximo nível", "seamless", "supercharge".
40. **NUNCA** Lorem ipsum, "John Doe", "Acme", "Item 1".
41. **NUNCA** rótulos genéricos: "OK", "Enviar", "Clique aqui", "Saiba mais" sem contexto.
42. **NUNCA** mensagens de erro vagas ("Algo deu errado", "Erro inesperado") sem explicação e próxima ação.

---

## 15. Checklist da IA antes de entregar

Antes de concluir qualquer tarefa de interface, verifique:

- [ ] Só utilitários de tokens semânticos; nenhum valor literal ou arbitrário de cor, espaço, raio ou fonte
- [ ] Nenhum anti-padrão da §14
- [ ] Elementos nativos; nenhum `div` clicável; links navegam, botões agem
- [ ] Toda imagem com `alt`; todo IconButton com `label`; ícones decorativos com `aria-hidden`
- [ ] Headings em hierarquia, um `h1`, regiões nativas com rótulos únicos
- [ ] Todos os estados da §9 implementados (focus-visible, disabled, loading, error, empty)
- [ ] Formulário: rótulo visível, "(obrigatório)", helper e erro ligados por `aria-describedby`, `autoComplete`
- [ ] Mensagens dinâmicas em região `role="status"`/`role="alert"`
- [ ] Operável só com teclado: ordem lógica, Esc fecha, foco volta ao gatilho
- [ ] Funciona a 320px de largura e com zoom de 200% no texto; nenhum texto cortado com espaçamento aumentado
- [ ] Nenhuma informação só por cor; nenhuma informação só no hover/tooltip
- [ ] Alvos ≥ 36px (≥ 44px no touch); piso de 24px
- [ ] Textos em pt-BR, formatos via `Intl`, dados de exemplo realistas
