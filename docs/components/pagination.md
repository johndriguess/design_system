# Pagination

> Lote: D · Status: rascunho · Itens NBR 17225: 5.1.4, 5.4.5, 5.7.1, 5.7.3, 5.7.14, 5.8.6, 5.10.4, 5.13.10

Navegação entre páginas de uma lista longa. Cada página tem **URL própria** (`?pagina=3`), para que voltar, recarregar e compartilhar funcionem.

## Quando usar

- Listas e tabelas com mais itens do que cabem numa página (padrão: 25 por página).
- **Não** use rolagem infinita como substituto: o rodapé fica inalcançável e quem usa teclado perde a posição. "Carregar mais" (botão) é aceitável em feeds.

## Anatomia

```
≥ sm   Mostrando 51–75 de 312      [‹ Anterior]  1  …  2  [3]  4  …  13  [Próxima ›]
< sm   Página 3 de 13              [‹ Anterior]                         [Próxima ›]
```

| Parte | Regra |
|---|---|
| raiz | `<nav aria-label="Paginação">` (nome único) |
| resumo | "Mostrando 51–75 de 312" em `text-sm text-fg-secondary`. Fica **fora** do `nav`, ligado à lista |
| Anterior / Próxima | Links com texto visível. Na primeira/última página, viram texto inativo (`aria-disabled`), sem link |
| números | Links `min-w-control-sm` (36px · 44px no touch) com nome "Página 4". Atual: `aria-current="page"`, borda `line-strong` + `font-medium` |
| reticências | `…` com `aria-hidden` |

Janela de números: primeira, última, atual e uma de cada lado. Abaixo de `sm`, só "Página 3 de 13" e as setas.

## Página atual (NBR 5.7.14, 5.11.1)

A página atual tem `aria-current="page"` **e** borda `border-line-strong` (forma, ≥ 3:1 contra as outras, que não têm borda). Não é link.

## Foco após trocar de página

- Navegação com recarga: o foco vai ao topo naturalmente.
- **SPA:** mover para a página de resultados não deve deixar o foco no rodapé. Depois de carregar, o produto move o foco para o início da lista: o contêiner da `Table` (já focável) ou o heading da seção (`tabIndex={-1}`). Não use o `routeKey` do `AppShell` para isso: a página continua a mesma.

## Implementação de referência

```tsx
// pagination.tsx
import type { ReactNode } from "react";
import { ChevronLeft, ChevronRight } from "lucide-react";
import { clsx } from "clsx";

export interface PaginationProps {
  page: number;
  pageCount: number;
  /** URL de cada página: (n) => `?pagina=${n}`. */
  getHref: (page: number) => string;
  renderLink?: (props: { href: string; className: string; "aria-label"?: string; children: ReactNode }) => ReactNode;
  className?: string;
}

const defaultLink = (p: { href: string; className: string; "aria-label"?: string; children: ReactNode }) => <a {...p} />;

/** Primeira, última, atual ± 1; null = reticências. */
export function pageWindow(page: number, count: number): (number | null)[] {
  const set = new Set([1, count, page - 1, page, page + 1].filter((n) => n >= 1 && n <= count));
  const sorted = [...set].sort((a, b) => a - b);
  const out: (number | null)[] = [];
  sorted.forEach((n, i) => {
    if (i > 0 && n - sorted[i - 1] > 1) out.push(null);
    out.push(n);
  });
  return out;
}

const cell =
  "inline-flex min-h-control-sm min-w-control-sm items-center justify-center gap-1 rounded-control border px-2 text-sm";

export function Pagination({ page, pageCount, getHref, renderLink = defaultLink, className }: PaginationProps) {
  if (pageCount <= 1) return null;
  const link = "border-transparent text-fg hover:bg-muted";

  const step = (target: number, label: string, icon: ReactNode, iconFirst: boolean) => {
    const content = iconFirst ? <>{icon}{label}</> : <>{label}{icon}</>;
    if (target < 1 || target > pageCount) {
      return <span aria-disabled="true" className={clsx(cell, "border-transparent text-fg-disabled")}>{content}</span>;
    }
    return renderLink({ href: getHref(target), className: clsx(cell, link), children: content });
  };

  return (
    <nav aria-label="Paginação" className={className}>
      <ul role="list" className="flex flex-wrap items-center gap-1">
        <li>{step(page - 1, "Anterior", <ChevronLeft aria-hidden="true" className="size-4" />, true)}</li>
        <li className="px-2 text-sm text-fg-secondary sm:hidden">Página {page} de {pageCount}</li>
        {pageWindow(page, pageCount).map((n, i) => (
          <li key={n ?? `gap-${i}`} className="hidden sm:block">
            {n === null ? (
              <span aria-hidden="true" className="px-2 text-fg-secondary">…</span>
            ) : n === page ? (
              <span aria-current="page" className={clsx(cell, "border-line-strong font-medium text-fg")}>
                <span className="sr-only">Página </span>{n}
              </span>
            ) : (
              renderLink({ href: getHref(n), className: clsx(cell, link), "aria-label": `Página ${n}`, children: n })
            )}
          </li>
        ))}
        <li>{step(page + 1, "Próxima", <ChevronRight aria-hidden="true" className="size-4" />, false)}</li>
      </ul>
    </nav>
  );
}
```

## Uso

```tsx exemplo
<div className="flex flex-wrap items-center justify-between gap-4">
  <p className="text-sm text-fg-secondary">Mostrando 51–75 de 312 faturas</p>
  <Pagination page={3} pageCount={13} getHref={(n) => `/faturas?pagina=${n}`} />
</div>
```

## Faça / Não faça

| ✅ Faça | ❌ Não faça |
|---|---|
| Links com URL por página | Botões que trocam a página sem mudar a URL |
| "Anterior"/"Próxima" com texto | Só setas sem nome |
| Página atual com borda + `aria-current` | Página atual só em cor |
| "Página 3 de 13" no mobile | 13 números espremidos a 320px |
| Mover o foco para a lista após trocar de página (SPA) | Foco esquecido no rodapé |

## Critérios de aceite

- [ ] Leitor anuncia "Paginação, navegação" e "Página 3, página atual"
- [ ] Anterior/Próxima inativas na primeira/última página, sem link
- [ ] A 320px: "Página 3 de 13" + setas, alvos de 44px no touch
- [ ] Todas as páginas têm URL própria
