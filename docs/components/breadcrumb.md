# Breadcrumb

> Lote: D · Status: rascunho · Itens NBR 17225: 5.4.5, 5.7.1, 5.7.14, 5.10.4

Trilha de navegação: onde a página está na hierarquia do produto. "Faturamento › Clientes › Ana Souza".

## Quando usar

- Produtos com hierarquia de 3 ou mais níveis (lista → detalhe → subdetalhe).
- **Não** use:
  - em produtos de um nível só (a Sidebar já situa);
  - como histórico ("voltar para onde eu estava"): a trilha mostra a hierarquia, não o caminho percorrido;
  - com um único item.

## Anatomia

```
Faturamento  ›  Clientes  ›  Ana Souza
└ link ┘        └ link ┘     └ página atual: texto, aria-current="page"
```

| Parte | Regra |
|---|---|
| raiz | `<nav aria-label="Trilha de navegação">` com `<ol role="list">` (NBR 5.4.5: nome único entre os `nav`) |
| itens anteriores | Links `text-sm text-fg-secondary underline-offset-2 hover:underline hover:text-fg` |
| separador | `ChevronRight` `size-4` `aria-hidden`, entre os itens. **Não** use "/" ou "›" em texto: seriam lidos |
| página atual | Último item, **texto** (não link), `text-fg font-medium`, `aria-current="page"` (NBR 5.7.14) |

Posição: dentro do `PageHeader`, acima do `h1` (slot `breadcrumb`). O texto do último item é igual ao `h1`.

## Sublinhado

Links de navegação fora de texto corrido podem ficar sem sublinhado em repouso, porque a posição e o separador os identificam como links. O sublinhado aparece no hover. A cor `text-fg-secondary` tem ≥ 4.5:1.

## 320px (NBR 5.10.4)

Itens quebram linha (`flex-wrap`); nada é truncado com reticências. Em trilhas com mais de 4 níveis, mostre o primeiro, os dois últimos e um botão "Mostrar caminho completo" entre eles (ainda não implementado no componente: avalie se a hierarquia não está profunda demais).

## Implementação de referência

```tsx
// breadcrumb.tsx
import { Fragment, type ReactNode } from "react";
import { ChevronRight } from "lucide-react";

export interface BreadcrumbItem {
  label: string;
  /** Ausente no último item (página atual). */
  href?: string;
}

export interface BreadcrumbProps {
  items: BreadcrumbItem[];
  /** Componente de link do roteador. Padrão: <a>. */
  renderLink?: (props: { href: string; className: string; children: ReactNode }) => ReactNode;
}

const defaultLink = (p: { href: string; className: string; children: ReactNode }) => <a {...p} />;

export function Breadcrumb({ items, renderLink = defaultLink }: BreadcrumbProps) {
  if (items.length < 2) return null;
  return (
    <nav aria-label="Trilha de navegação">
      <ol role="list" className="flex flex-wrap items-center gap-x-2 gap-y-1 text-sm">
        {items.map((item, i) => {
          const last = i === items.length - 1;
          return (
            <Fragment key={`${item.label}-${i}`}>
              <li className="inline-flex items-center gap-2">
                {i > 0 && <ChevronRight aria-hidden="true" className="size-4 shrink-0 text-fg-secondary" />}
                {last || !item.href ? (
                  <span aria-current={last ? "page" : undefined} className="font-medium text-fg">{item.label}</span>
                ) : (
                  renderLink({
                    href: item.href,
                    className: "text-fg-secondary underline-offset-2 hover:text-fg hover:underline",
                    children: item.label,
                  })
                )}
              </li>
            </Fragment>
          );
        })}
      </ol>
    </nav>
  );
}
```

## Uso

```tsx exemplo
<PageHeader
  breadcrumb={<Breadcrumb items={[
    { label: "Clientes", href: "/clientes" },
    { label: "Ana Souza" },
  ]} />}
  title="Ana Souza"
/>
```

## Faça / Não faça

| ✅ Faça | ❌ Não faça |
|---|---|
| Último item = título da página, sem link | Último item como link para a própria página |
| Separador em ícone `aria-hidden` | "Início / Clientes / Ana" com barras em texto |
| Quebrar linha a 320px | Truncar os itens com "…" |
| Hierarquia real do produto | Trilha que muda conforme o caminho percorrido |

## Critérios de aceite

- [ ] Leitor anuncia "Trilha de navegação, navegação, lista, 3 itens" e "página atual" no último
- [ ] Separadores não são lidos
- [ ] A 320px, os itens quebram linha sem cortar
- [ ] Último item igual ao `h1`
