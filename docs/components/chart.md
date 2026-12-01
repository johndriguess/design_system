# Chart: ChartFrame, BarList, ChartLegend

> Lote: E · Status: rascunho · Itens NBR 17225: 5.2.4, 5.6.4, 5.11.1, 5.11.5, 5.13.10

Gráficos de dados. O sistema define a **moldura** (título, descrição, legenda, tabela de dados), a **paleta** e as regras de marcas. Ele também traz uma implementação de referência para a forma mais comum em painéis: **barras horizontais** (`BarList`). Linhas e áreas usam uma biblioteca de gráficos do produto **dentro** do `ChartFrame`, seguindo as regras abaixo.

## Escolha da forma (antes da cor)

| A pergunta é… | Forma |
|---|---|
| Um número que importa ("Receita de novembro") | **Não é gráfico**: número em destaque com rótulo e comparação em texto |
| Comparar quantidades entre categorias | Barras **horizontais** (`BarList`), ordenadas por valor |
| Evolução no tempo | Linha (biblioteca), com no máximo 4 séries |
| Parte de um todo, até 4 partes | Barra segmentada ou barras. **Não** use pizza nem rosca |
| Dois indicadores de escalas diferentes | **Dois gráficos.** Nunca dois eixos verticais |

## Paleta (tokens `--chart-1` a `--chart-8`)

| Slot | Claro | Escuro | Utilitários |
|---|---|---|---|
| 1 azul | `#2569c9` | `#338ced` | `bg-chart-1`, `fill-chart-1`, `stroke-chart-1` |
| 2 laranja | `#c2560f` | `#e76624` | … |
| 3 verde-água | `#00806a` | `#00a888` | |
| 4 ocre | `#9c6b00` | `#d28e05` | |
| 5 magenta | `#c2407a` | `#e24d8b` | |
| 6 verde | `#2f8a1f` | `#0aac23` | |
| 7 violeta | `#6a4ce2` | `#9887ef` | |
| 8 vermelho | `#d13438` | `#eb6263` | |

Validada pelo validador de paletas (skill dataviz), **sobre `bg-surface`**, nos dois temas:
- todos os slots com ≥ 3:1 contra a superfície (NBR 5.11.5), sem precisar de exceção;
- vizinhos separáveis sob protanopia e deuteranopia (ΔE ≥ 8) e em visão normal (ΔE ≥ 15);
- com **todos os pares** lado a lado (dispersão, mapa, small multiples), os **3 primeiros** slots passam.

Regras:
- **Ordem fixa.** A série 1 é sempre `chart-1`, a 2 sempre `chart-2`. A ordem é o mecanismo de segurança para daltonismo.
- **Cor segue a entidade, nunca a posição.** Se um filtro remove uma série, as outras **não** trocam de cor.
- **Máximo de 8 séries** em barras e linhas; **3** em dispersão e mapas. Acima disso: agrupe em "Outros" ou divida em vários gráficos pequenos. Nunca gere uma 9ª cor.
- **Uma série só** usa `chart-1` em todas as barras. Não pinte categorias diferentes de cores diferentes quando o comprimento já mostra o valor.
- **Séries nunca carregam significado de status.** Verde não é "bom" e vermelho não é "ruim" num gráfico categórico. Status usa os tokens `status-*`, sempre com ícone e texto.
- **Texto nunca usa a cor da série.** Rótulos, valores e legenda usam `text-fg`/`text-fg-secondary`; a identidade vem de uma marca colorida ao lado.
- **Sempre sobre `bg-surface`.** O `ChartFrame` desenha esse fundo. Em outra superfície, a validação não vale.
- **Não é tematizável pela marca.** O `brand.css` não altera `--chart-*`: os produtos não têm o validador no fluxo. Uma mudança entra no design system, revalidada.
- Sequencial (intensidade, mapas de calor): um único matiz, do claro ao escuro. Divergente: dois matizes com cinza no meio. Ainda não há tokens: defina quando houver demanda, revalidando.

## Marcas

| Marca | Regra |
|---|---|
| Barra | No máximo 24px de espessura; cantos de 4px só na ponta do valor, reta na base; 2px de espaço entre barras que se tocam |
| Linha | 2px, junções arredondadas |
| Ponto | ≥ 8px, com anel de 2px na cor da superfície |
| Área | Cor da série com ~10% de opacidade |
| Grade e eixos | 1px, sólidos (`line-subtle` para a grade, `line` para a base), discretos. Nunca tracejados |

**Rótulos seletivos:** valor ao lado de cada barra num `BarList` (poucas barras; abaixo de `sm`, rótulo e valor ficam numa linha e a barra embaixo); nas linhas, só o valor final de cada série. **Nunca** um número em cada ponto.

## Acessibilidade (NBR 5.2.4, 5.11.1)

- **Nome e descrição:** título visível (heading) e uma frase dizendo **o que o gráfico mostra e qual é a conclusão**: "O Pix responde por 58% das vendas de novembro". A frase vale tanto para quem enxerga quanto para o leitor de tela.
- **"Ver dados em tabela"** (NBR 5.2.4): botão de verdade (`aria-expanded`) que mostra uma `Table` com os mesmos números, abaixo do gráfico. Obrigatório em todo gráfico.
- **Identidade sem cor:** com 2 ou mais séries há sempre legenda, e até 4 séries também têm rótulo direto. Uma série só não tem legenda: o título já diz o que é.
- **Sem conteúdo só no hover (§9):** todo valor relevante está visível em texto (rótulo direto) ou na tabela. Tooltip de hover numa biblioteca é **complemento**, nunca o único acesso a um número.
- **SVG de biblioteca:** o `<svg>` recebe `role="img"` e `aria-label` com o título. Os números ficam na descrição e na tabela.
- **Alto contraste do Windows:** o `BarList` é HTML. As barras (uma série só) usam `forced-color-adjust: none` + a cor de sistema `CanvasText`, como o `ProgressBar`, e os rótulos são texto normal. Na legenda, as amostras **mantêm a cor da série** (`forced-color-adjust: none`) e ganham contorno, para que as séries continuem distinguíveis. Em gráficos SVG de biblioteca, verifique no Kitchen Sink. Se as séries se confundirem, a legenda e a tabela continuam valendo.
- **Movimento:** sem animação de entrada ou de crescimento das barras.

## Implementação de referência

```tsx
// chart.tsx
import { useId, useState, type ReactNode } from "react";
import { ChevronDown } from "lucide-react";
import { clsx } from "clsx";
import { Button } from "./button";
import { Heading } from "./heading";
import { Table, type TableProps } from "./table";

/* -------------------------------------------------------------- ChartFrame */

export interface ChartFrameProps<T> {
  title: string;
  /** O que o gráfico mostra e a conclusão. Obrigatória. */
  description: ReactNode;
  /** Legenda (ChartLegend), obrigatória com 2+ séries. */
  legend?: ReactNode;
  /** Dados da tabela equivalente (NBR 5.2.4). O caption é o título. */
  table: Omit<TableProps<T>, "caption" | "hideCaption">;
  children: ReactNode;
  className?: string;
}

export function ChartFrame<T>({ title, description, legend, table, children, className }: ChartFrameProps<T>) {
  const [showTable, setShowTable] = useState(false);
  const tableId = useId();
  return (
    <figure className={clsx("flex flex-col gap-4 rounded-container border border-line-subtle bg-surface p-(--space-card)", className)}>
      <figcaption className="flex flex-col gap-1">
        <Heading size="lg">{title}</Heading>
        <p className="max-w-reading text-sm text-fg-secondary">{description}</p>
      </figcaption>
      {legend}
      {children}
      <div className="flex flex-col gap-3">
        <div>
          <Button
            variant="ghost"
            size="sm"
            aria-expanded={showTable}
            aria-controls={tableId}
            iconEnd={<ChevronDown className={clsx("transition-transform duration-(--duration-fast)", showTable && "rotate-180")} />}
            onClick={() => setShowTable((v) => !v)}
          >
            {showTable ? "Ocultar tabela de dados" : "Ver dados em tabela"}
          </Button>
        </div>
        <div id={tableId} hidden={!showTable}>
          {showTable && <Table<T> caption={title} hideCaption {...table} />}
        </div>
      </div>
    </figure>
  );
}

/* ------------------------------------------------------------- ChartLegend */

const swatch = [
  "bg-chart-1", "bg-chart-2", "bg-chart-3", "bg-chart-4",
  "bg-chart-5", "bg-chart-6", "bg-chart-7", "bg-chart-8",
] as const;

export interface ChartSeries {
  label: string;
  /** Slot fixo da série (1–8). Segue a entidade, não a posição. */
  slot: 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8;
}

export function ChartLegend({ series }: { series: ChartSeries[] }) {
  return (
    <ul role="list" aria-label="Legenda" className="flex flex-wrap gap-x-4 gap-y-2 text-sm text-fg-secondary">
      {series.map((s) => (
        <li key={s.label} className="inline-flex items-center gap-2">
          {/* alto contraste: mantém a cor da série (identidade) e ganha contorno */}
          <span
            aria-hidden="true"
            className={clsx("size-3 rounded-indicator border border-transparent forced-color-adjust-none", swatch[s.slot - 1])}
          />
          {s.label}
        </li>
      ))}
    </ul>
  );
}

/* ----------------------------------------------------------------- BarList */

export interface BarListItem {
  id: string;
  label: string;
  value: number;
}

export interface BarListProps {
  items: BarListItem[];
  /** Formata o valor exibido: (v) => moeda.format(v). */
  format: (value: number) => string;
  /** Slot da série (padrão 1: uma série = uma cor). */
  slot?: ChartSeries["slot"];
  /** Ordena do maior para o menor (padrão). */
  sort?: boolean;
}

/**
 * Barras horizontais em HTML: rótulo, barra e valor por linha.
 * É uma lista legível por si: o leitor de tela lê "Pix, R$ 58.200,00".
 */
export function BarList({ items, format, slot = 1, sort = true }: BarListProps) {
  const rows = sort ? [...items].sort((a, b) => b.value - a.value) : items;
  const max = Math.max(...rows.map((r) => r.value), 0);
  return (
    <ul role="list" className="flex flex-col gap-3">
      {rows.map((r) => (
        // < sm: rótulo e valor na 1ª linha, barra inteira embaixo (320 − 32 − 48 = 240px úteis)
        // ≥ sm: rótulo · barra · valor numa linha só
        <li
          key={r.id}
          className="grid grid-cols-[minmax(0,1fr)_auto] items-center gap-x-3 gap-y-1 text-sm sm:grid-cols-[minmax(0,12rem)_1fr_auto]"
        >
          <span className="text-fg [overflow-wrap:anywhere]">{r.label}</span>
          <span aria-hidden="true" className="col-span-2 row-start-2 h-4 sm:col-span-1 sm:col-start-2 sm:row-start-1">
            <span
              className={clsx(
                "block h-full rounded-r-indicator forced-colors:bg-[CanvasText] forced-color-adjust-none",
                swatch[slot - 1],
              )}
              style={{ width: max > 0 ? `${(r.value / max) * 100}%` : "0%" }}
            />
          </span>
          <span className="col-start-2 row-start-1 tabular-nums text-right text-fg sm:col-start-3">
            <span className="sr-only">: </span>
            {format(r.value)}
          </span>
        </li>
      ))}
    </ul>
  );
}
```

> O rótulo **quebra linha** em vez de ser cortado (`truncate` escondia parte do texto a 320px e com o espaçamento de texto do usuário, NBR 5.1.7; conferido no Kitchen Sink).

## Uso

```tsx exemplo
const moeda = new Intl.NumberFormat("pt-BR", { style: "currency", currency: "BRL" });

<ChartFrame
  title="Vendas por forma de pagamento"
  description="Novembro de 2026. O Pix responde por 58% do valor vendido."
  table={{
    rows: vendas,
    getRowId: (v) => v.id,
    columns: [
      { key: "forma", header: "Forma de pagamento", rowHeader: true, cell: (v) => v.label },
      { key: "valor", header: "Valor", align: "end", cell: (v) => moeda.format(v.value) },
    ],
  }}
>
  <BarList items={vendas} format={(v) => moeda.format(v)} />
</ChartFrame>
```

Gráfico de linha com biblioteca: dentro do `ChartFrame`, com `legend={<ChartLegend series={…} />}`, `stroke` das séries via `var(--chart-N)`, `<svg role="img" aria-label={title}>`, grade `var(--border-subtle)`, um único eixo vertical.

## Faça / Não faça

| ✅ Faça | ❌ Não faça |
|---|---|
| Descrição com a conclusão: "O Pix responde por 58%" | "Gráfico de vendas" como única descrição |
| "Ver dados em tabela" em todo gráfico | Números só no tooltip de hover |
| Barras horizontais ordenadas | Pizza, rosca, 3D, barras com gradiente |
| Uma cor para uma série | Cada barra de uma cor sem motivo |
| Dois gráficos para duas escalas | Dois eixos verticais |
| Cor fixa por entidade | Cores que mudam quando o filtro muda |
| "Outros" a partir da 9ª série | Gerar mais cores |

## Critérios de aceite

- [ ] Título como heading e descrição com a conclusão
- [ ] "Ver dados em tabela" mostra a `Table` com os mesmos valores; `aria-expanded` acompanha
- [ ] Leitor lê cada linha do `BarList` como "rótulo: valor"
- [ ] Barras visíveis em alto contraste do Windows; legenda e rótulos legíveis
- [ ] Nos dois temas, as cores das séries vêm de `--chart-N` e o fundo é `bg-surface`
- [ ] A 320px, rótulos, barras e valores cabem sem rolagem horizontal
