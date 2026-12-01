# TagList (filtros removíveis)

> Lote: D · Status: rascunho · Itens NBR 17225: 5.1.4, 5.8.3, 5.8.7, 5.11.1, 5.13.7, 5.13.8, 5.13.10

Lista de filtros aplicados ou valores escolhidos, cada um com botão de remover: "Status: Paga ✕", "Cliente: Ana Souza ✕".

## Quando usar

- Mostrar os filtros ativos acima de uma `Table` ou lista, com remoção individual e "Limpar filtros".
- Mostrar os valores escolhidos num campo de seleção múltipla (Combobox para adicionar + TagList abaixo).
- **Não** use para status ou categoria de um registro: isso é `Badge` (não interativo).
- **Não** use tags clicáveis para **aplicar** filtros. Os filtros são aplicados por controles de formulário (`Select`, `Combobox`, `Checkbox`). A tag só mostra e remove.

## Anatomia

```
Filtros aplicados:  [Status: Paga ✕]  [Cliente: Ana Souza ✕]   Limpar filtros
└ rótulo do grupo   └ tag: texto + botão remover                └ Button ghost sm
```

| Parte | Regra |
|---|---|
| grupo | `<ul role="list" aria-labelledby>` com rótulo visível ("Filtros aplicados") |
| tag | `inline-flex min-h-control-sm items-center gap-1 rounded-control border border-line bg-surface pl-3 pr-1 text-sm` |
| texto | "Campo: valor". O nome do campo vem antes, para a tag fazer sentido sozinha |
| remover | `<button>` com ícone `X` e nome **"Remover filtro Status: Paga"** (o texto visível aparece no nome, NBR 5.13.7). Área de 24×24 no mouse e 44×44 no touch (NBR 5.8.7) |
| limpar | "Limpar filtros", só com 2 tags ou mais |

Sem tooltip no botão remover: o nome completo já descreve a ação, e o contexto visual (o X dentro da tag) é convencional.

## Foco ao remover (NBR 5.1.4)

O botão removido some do DOM. O foco **nunca** pode cair no `body`:

| Removida | Foco vai para |
|---|---|
| Uma tag com uma seguinte | O botão remover da **seguinte** |
| A última tag, com anteriores | O botão remover da **anterior** |
| A única tag | O elemento de `focusAfterEmpty` (normalmente o primeiro filtro do formulário) |
| Todas ("Limpar filtros") | O elemento de `focusAfterEmpty` |

Cada remoção é anunciada: "Removido: Status: Paga". Os resultados da tabela mudam: anuncie também a nova contagem (`announce` do produto).

## Implementação de referência

```tsx
// tag.tsx
import { useId, useRef, type RefObject } from "react";
import { X } from "lucide-react";
import { Button } from "./button";
import { useAnnounce } from "./announcer";

export interface TagItem {
  id: string;
  /** "Status: Paga". */
  label: string;
}

export interface TagListProps {
  label: string;
  items: TagItem[];
  onRemove: (id: string) => void;
  onClear?: () => void;
  /** Para onde vai o foco quando a lista esvazia. */
  focusAfterEmpty: RefObject<HTMLElement | null>;
  /** Verbo do nome do botão: "Remover filtro" (padrão) ou "Remover". */
  removeLabel?: string;
}

export function TagList({ label, items, onRemove, onClear, focusAfterEmpty, removeLabel = "Remover filtro" }: TagListProps) {
  const labelId = useId();
  const buttons = useRef(new Map<string, HTMLButtonElement>());
  const announce = useAnnounce();

  if (items.length === 0) return null;

  const remove = (index: number) => {
    const item = items[index];
    const next = items[index + 1] ?? items[index - 1];
    onRemove(item.id);
    announce(`Removido: ${item.label}`);
    // foco depois da renderização (o botão removido sai do DOM)
    requestAnimationFrame(() => {
      const target = next ? buttons.current.get(next.id) : focusAfterEmpty.current;
      target?.focus();
    });
  };

  const clear = () => {
    onClear?.();
    announce("Filtros removidos");
    requestAnimationFrame(() => focusAfterEmpty.current?.focus());
  };

  return (
    <div className="flex flex-wrap items-center gap-2">
      <p id={labelId} className="text-sm text-fg-secondary">{label}:</p>
      <ul role="list" aria-labelledby={labelId} className="flex flex-wrap items-center gap-2">
        {items.map((item, i) => (
          <li
            key={item.id}
            className="inline-flex min-h-control-sm items-center gap-1 rounded-control border border-line bg-surface pl-3 pr-1 text-sm text-fg"
          >
            <span>{item.label}</span>
            <button
              type="button"
              ref={(el) => { if (el) buttons.current.set(item.id, el); else buttons.current.delete(item.id); }}
              aria-label={`${removeLabel} ${item.label}`}
              onClick={() => remove(i)}
              className="inline-flex size-6 items-center justify-center rounded-indicator text-fg-secondary hover:bg-muted hover:text-fg pointer-coarse:size-11"
            >
              <X aria-hidden="true" className="size-4" />
            </button>
          </li>
        ))}
      </ul>
      {onClear && items.length >= 2 && (
        <Button variant="ghost" size="sm" onClick={clear}>Limpar filtros</Button>
      )}
    </div>
  );
}
```

## Uso

```tsx exemplo
const statusRef = useRef<HTMLSelectElement>(null);

<TagList
  label="Filtros aplicados"
  items={[{ id: "status", label: "Status: Paga" }, { id: "cliente", label: "Cliente: Ana Souza" }]}
  onRemove={removerFiltro}
  onClear={limparFiltros}
  focusAfterEmpty={statusRef}
/>
```

## Faça / Não faça

| ✅ Faça | ❌ Não faça |
|---|---|
| "Status: Paga" | "Paga" (sem o campo, ambíguo) |
| Botão "Remover filtro Status: Paga" | X sem nome, ou todos com nome "Remover" |
| Foco na tag vizinha após remover | Foco perdido no `body` |
| Tag com borda neutra | Tags coloridas por categoria, `rounded-full` |
| Badge para status de registro | Tag clicável que aplica filtro |

## Critérios de aceite

- [ ] Cada botão remover tem nome único com o texto da tag
- [ ] Remover move o foco conforme a tabela; nunca para o `body`
- [ ] Remoção anunciada
- [ ] Botão remover com 24×24 no mouse e 44×44 no touch
- [ ] "Limpar filtros" só com 2 ou mais tags
