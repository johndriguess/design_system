# Table

> Lote: D · Status: rascunho · Itens NBR 17225: 5.6.1, 5.6.2, 5.6.3, 5.6.4, 5.6.5, 5.6.6, 5.10.4, 5.11.1, 5.13.8, 5.13.10

Tabela de dados com `<table>` nativo: caption, cabeçalhos com escopo, ordenação, seleção de linhas e rolagem horizontal acessível.

## Quando usar

- Dados com linhas e colunas que a pessoa compara: faturas, clientes, lançamentos.
- **Não** use `<table>` para layout (NBR 5.6.2).
- **Não** use a `Table` do React Aria (`role="grid"`): a navegação por células com setas é útil em planilhas editáveis, mas atrapalha a leitura de uma tabela de consulta. A tabela nativa é lida pelos comandos de tabela do leitor de tela.

## Anatomia

```
Faturas em aberto                                    ← caption (pode ser sr-only se há heading igual acima)
┌──┬──────────┬──────────────┬────────────┬─────────┬────┐
│☐ │ Número ↕ │ Cliente      │ Vencimento▼│   Valor │    │  ← th scope="col"; ordenação = botão
├──┼──────────┼──────────────┼────────────┼─────────┼────┤
│☐ │ 1234     │ Ana Souza    │ 05/12/2026 │ 1.250,00│ ⋯  │  ← 1ª coluna de dados: th scope="row"
│☑ │ 1235     │ Bruno Lima   │ 08/12/2026 │   980,50│ ⋯  │  ← linha selecionada: bg-accent-subtle + check
└──┴──────────┴──────────────┴────────────┴─────────┴────┘
```

| Parte | Regra |
|---|---|
| `caption` | **Obrigatório** (NBR 5.6.4, 5.6.5). `hideCaption` quando um heading com o mesmo texto já está logo acima |
| `description` | Opcional. Explica tabelas complexas (siglas das colunas, como ler os totais). Ligada à tabela por `aria-describedby` (NBR 5.6.6) |
| cabeçalho | `th scope="col"`, `text-sm font-medium text-fg-secondary`, fundo `bg-muted` |
| cabeçalho de linha | A coluna que identifica o registro (`rowHeader`) vira `th scope="row"` (NBR 5.6.3) |
| números e valores | `align: "end"`, alinhados à direita; `tabular-nums` já vem do `base.css` |
| altura de linha | `h-row` (40px; 36px em `data-density="compact"`) |
| coluna de ações | Cabeçalho "Ações" mantido para o leitor e oculto na tela (`hideHeader`). Na célula, `DropdownMenu iconLabel` com `context` |

Contêiner: `rounded-container border border-line-subtle bg-surface`, sem sombra.

## Ordenação

- O cabeçalho ordenável tem um **`<button>`** com o nome da coluna e um ícone (↕ neutro, ↑/↓ ativo).
- `aria-sort="ascending" | "descending"` só no `th` da coluna ativa.
- Clicar alterna crescente → decrescente.
- Depois de ordenar, `announce("Ordenado por Vencimento, ordem crescente")`: a mudança de `aria-sort` não é anunciada de forma confiável.
- A ordenação é feita pelo produto (`onSortChange`), no cliente ou no servidor.

## Seleção de linhas

- Checkbox por linha com nome que identifica o registro: "Selecionar fatura 1234" (texto `sr-only` no rótulo), usando `getRowLabel`.
- Checkbox no cabeçalho: "Selecionar todas as linhas", indeterminado quando só algumas estão marcadas.
- Linha selecionada: `bg-accent-subtle`. O indicador não cromático é o próprio check (§3.3).
- Ao mudar a seleção em massa, anuncie: "12 faturas selecionadas".
- Ações em massa aparecem acima da tabela quando há seleção (§12), numa barra com a contagem em texto.

## Rolagem horizontal (NBR 5.10.4)

Tabelas de dados são uma exceção ao reflow (conteúdo bidimensional). A tabela rola **dentro do contêiner**, nunca a página:
- contêiner `overflow-x-auto` com `role="region"`, `aria-labelledby` = caption e `tabIndex={0}`. Assim, quem usa teclado consegue rolar com as setas, e o leitor anuncia a região pelo nome;
- a primeira coluna não é fixa por padrão. Colunas fixas ficam para quando houver demanda;
- **não** transforme a tabela em cards no mobile: muda a estrutura e confunde o leitor de tela.

## Vazio e carregamento

- Sem linhas: `EmptyState` numa célula que ocupa todas as colunas.
- Carregando pela primeira vez: `Loadable` com `Skeleton` de linhas `h-row`.
- Recarregando (filtro, página): conteúdo anterior visível + `aria-busy` + `Spinner` local (veja `loading.md`).

## Implementação de referência

```tsx
// table.tsx
import { useId, type ReactNode } from "react";
import { ArrowDown, ArrowUp, ArrowUpDown } from "lucide-react";
import { clsx } from "clsx";
import { Checkbox } from "./checkbox-radio";
import { useAnnounce } from "./announcer";

export type SortDirection = "ascending" | "descending";
export interface SortState { key: string; direction: SortDirection }

export interface Column<T> {
  key: string;
  header: string;
  cell: (row: T) => ReactNode;
  /** "end" para números e valores. */
  align?: "start" | "end";
  sortable?: boolean;
  /** Coluna que identifica a linha (th scope="row"). Uma por tabela. */
  rowHeader?: boolean;
  /** Cabeçalho só para o leitor de tela (ex.: "Ações"). */
  hideHeader?: boolean;
}

export interface TableProps<T> {
  caption: string;
  hideCaption?: boolean;
  /** Explicação para tabelas complexas, ligada por aria-describedby (NBR 5.6.6). */
  description?: ReactNode;
  columns: Column<T>[];
  rows: T[];
  getRowId: (row: T) => string;
  /** Identifica a linha em rótulos: "fatura 1234". Obrigatório com seleção. */
  getRowLabel?: (row: T) => string;
  sort?: SortState;
  onSortChange?: (sort: SortState) => void;
  selected?: ReadonlySet<string>;
  onSelectedChange?: (selected: Set<string>) => void;
  /** Conteúdo quando não há linhas (EmptyState). */
  empty?: ReactNode;
  busy?: boolean;
  className?: string;
}

const dirLabel: Record<SortDirection, string> = { ascending: "ordem crescente", descending: "ordem decrescente" };

export function Table<T>({
  caption, hideCaption, description, columns, rows, getRowId, getRowLabel, sort, onSortChange,
  selected, onSelectedChange, empty, busy, className,
}: TableProps<T>) {
  const captionId = useId();
  const descId = useId();
  const announce = useAnnounce();
  const selectable = Boolean(selected && onSelectedChange);
  const ids = rows.map(getRowId);
  const selectedCount = selected ? ids.filter((id) => selected.has(id)).length : 0;
  const colCount = columns.length + (selectable ? 1 : 0);

  const toggleSort = (col: Column<T>) => {
    const direction: SortDirection =
      sort?.key === col.key && sort.direction === "ascending" ? "descending" : "ascending";
    onSortChange?.({ key: col.key, direction });
    announce(`Ordenado por ${col.header}, ${dirLabel[direction]}`);
  };

  const setSelection = (next: Set<string>) => {
    onSelectedChange?.(next);
    announce(next.size === 1 ? "1 linha selecionada" : `${next.size} linhas selecionadas`);
  };

  const toggleAll = () =>
    setSelection(selectedCount === ids.length ? new Set() : new Set([...(selected ?? []), ...ids]));

  const toggleRow = (id: string) => {
    const next = new Set(selected);
    if (next.has(id)) next.delete(id); else next.add(id);
    onSelectedChange?.(next);
  };

  return (
    <div
      role="region"
      aria-labelledby={captionId}
      aria-busy={busy || undefined}
      tabIndex={0}
      // relative: os textos sr-only (posição absoluta) ficam presos à região que rola.
      // Sem isso eles escapam do overflow e criam rolagem horizontal na página a 320px.
      className={clsx("relative overflow-x-auto rounded-container border border-line-subtle bg-surface", className)}
    >
      {description && <p id={descId} className="px-4 pt-3 text-sm text-fg-secondary">{description}</p>}
      <table aria-describedby={description ? descId : undefined} className="w-full border-collapse text-sm">
        <caption id={captionId} className={clsx(hideCaption ? "sr-only" : "px-4 py-3 text-left font-medium text-fg")}>
          {caption}
        </caption>
        <thead className="bg-muted">
          <tr>
            {selectable && (
              <th scope="col" className="w-12 px-4">
                <Checkbox
                  label={<span className="sr-only">Selecionar todas as linhas</span>}
                  checked={ids.length > 0 && selectedCount === ids.length}
                  indeterminate={selectedCount > 0 && selectedCount < ids.length}
                  onChange={toggleAll}
                />
              </th>
            )}
            {columns.map((col) => {
              const active = sort?.key === col.key;
              const Icon = !active ? ArrowUpDown : sort?.direction === "ascending" ? ArrowUp : ArrowDown;
              return (
                <th
                  key={col.key}
                  scope="col"
                  aria-sort={active ? sort?.direction : undefined}
                  className={clsx(
                    "h-row px-4 font-medium whitespace-nowrap text-fg-secondary",
                    col.align === "end" ? "text-right" : "text-left",
                  )}
                >
                  {col.hideHeader ? (
                    <span className="sr-only">{col.header}</span>
                  ) : col.sortable ? (
                    <button
                      type="button"
                      onClick={() => toggleSort(col)}
                      className={clsx(
                        "-mx-2 inline-flex min-h-control-sm items-center gap-1 rounded-control px-2 hover:bg-surface hover:text-fg",
                        active && "text-fg",
                      )}
                    >
                      {col.header}
                      <Icon aria-hidden="true" className="size-4 shrink-0" />
                    </button>
                  ) : (
                    col.header
                  )}
                </th>
              );
            })}
          </tr>
        </thead>
        <tbody>
          {rows.length === 0 && (
            <tr>
              <td colSpan={colCount} className="px-4">{empty}</td>
            </tr>
          )}
          {rows.map((row) => {
            const id = getRowId(row);
            const isSelected = selected?.has(id) ?? false;
            return (
              <tr key={id} className={clsx("border-t border-line-subtle", isSelected ? "bg-accent-subtle" : "hover:bg-muted")}>
                {selectable && (
                  <td className="px-4">
                    <Checkbox
                      label={<span className="sr-only">Selecionar {getRowLabel?.(row) ?? id}</span>}
                      checked={isSelected}
                      onChange={() => toggleRow(id)}
                    />
                  </td>
                )}
                {columns.map((col) => {
                  const Cell = col.rowHeader ? "th" : "td";
                  return (
                    <Cell
                      key={col.key}
                      scope={col.rowHeader ? "row" : undefined}
                      className={clsx(
                        "h-row px-4 py-2 text-fg",
                        col.rowHeader ? "font-medium" : "font-normal",
                        col.align === "end" ? "text-right" : "text-left",
                      )}
                    >
                      {col.cell(row)}
                    </Cell>
                  );
                })}
              </tr>
            );
          })}
        </tbody>
      </table>
    </div>
  );
}
```

## Uso

```tsx exemplo
<Table<Fatura>
  caption="Faturas em aberto"
  hideCaption
  rows={faturas}
  getRowId={(f) => f.id}
  getRowLabel={(f) => `fatura ${f.numero}`}
  sort={sort}
  onSortChange={setSort}
  selected={selecionadas}
  onSelectedChange={setSelecionadas}
  empty={<EmptyState title="Nenhuma fatura em aberto" description="As faturas emitidas e não pagas aparecem aqui." />}
  columns={[
    { key: "numero", header: "Número", rowHeader: true, sortable: true, cell: (f) => f.numero },
    { key: "cliente", header: "Cliente", cell: (f) => f.cliente },
    { key: "vencimento", header: "Vencimento", sortable: true, cell: (f) => formatarData(f.vencimento) },
    { key: "status", header: "Status", cell: (f) => <Badge tone={tom[f.status]}>{rotulo[f.status]}</Badge> },
    { key: "valor", header: "Valor", align: "end", sortable: true, cell: (f) => formatarMoeda(f.valor) },
    { key: "acoes", header: "Ações", hideHeader: true, align: "end",
      cell: (f) => <DropdownMenu iconLabel="Mais ações" context={`fatura ${f.numero}`} variant="ghost" onAction={…}>…</DropdownMenu> },
  ]}
/>
```

## Faça / Não faça

| ✅ Faça | ❌ Não faça |
|---|---|
| `caption` sempre, mesmo oculto | Tabela sem nome |
| Valores à direita, com `tabular-nums` e formato pt-BR | Valores centralizados, "1250.5" |
| Ordenação por botão no cabeçalho + anúncio | Cabeçalho clicável sem botão, ou ordenação silenciosa |
| "Selecionar fatura 1234" | Checkboxes todos com o mesmo nome |
| Rolagem dentro do contêiner, focável | Página inteira rolando na horizontal, ou cards no mobile |
| Ações sempre visíveis num menu "Mais ações" | Botões de linha que só aparecem no hover |
| Linhas separadas por borda sutil | Zebrado forte, bordas verticais em todas as células |

## Critérios de aceite

- [ ] Leitor de tela anuncia o caption, o cabeçalho de coluna e o de linha ao navegar pelas células
- [ ] Ordenar muda `aria-sort` e anuncia a nova ordem
- [ ] Seleção em massa: indeterminado correto; contagem anunciada
- [ ] A 320px, a tabela rola dentro do contêiner; Tab chega ao contêiner e as setas rolam
- [ ] Linha selecionada distinguível sem cor (check) e em alto contraste
- [ ] Tabela vazia mostra o EmptyState ocupando todas as colunas
