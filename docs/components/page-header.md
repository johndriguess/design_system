# PageHeader

> Lote: B · Status: rascunho · Itens NBR 17225: 5.3.3, 5.7.14, 5.13.1, 5.12.6, 5.10.4

Topo de cada página: trilha de navegação (opcional), **o único `h1`**, descrição e ações da página. Também cuida do `document.title` e do foco após navegação em SPA.

## Anatomia

```
Faturamento › Faturas                           ← breadcrumb, opcional
Faturas                        [Criar fatura] [Exportar]   ← h1 · ações (primária primeiro)
Emita, acompanhe e exporte faturas.             ← descrição, max-w-reading
```

| Slot | Obrigatório | Regra |
|---|---|---|
| `breadcrumb` | não | Componente `Breadcrumb` ([`breadcrumb.md`](breadcrumb.md)). O último item é igual ao `title` |
| `title` | sim | `string`. Vira o `h1` (tamanho `3xl`; `4xl` em páginas de conteúdo) **e** o `document.title` ("Faturas — Faturamento") |
| `description` | não | Uma frase sobre o que se faz na página. `text-fg-secondary`, `max-w-reading` |
| `actions` | não | Ações da página inteira. Uma primária no máximo. Ordem: primária primeiro (regra global de botões) |
| `meta` | não | Linha de metadados abaixo da descrição (status, datas): `text-sm text-fg-secondary` |

Layout: título e ações na mesma linha a partir de `md`; abaixo disso, as ações quebram para baixo do título (`flex-wrap`). A ordem no DOM é título, depois ações, igual à leitura.

## Foco após navegação (SPA)

Na troca de rota (não no primeiro carregamento), o `AppShell` foca o `h1` (`tabIndex={-1}`), que é anunciado pelo leitor de tela. A detecção é pela prop `routeKey` do `AppShell` (veja `app-shell.md`), não pela montagem do `PageHeader`. O anel não aparece porque o `h1` não é um elemento tabulável (regra em `base.css`). Desative com `focusOnNavigate={false}` em páginas que movem o foco por conta própria, como um formulário que foca o primeiro erro.

## Implementação de referência

```tsx
// page-header.tsx
import type { ReactNode } from "react";
import { Heading } from "./heading";
import { useDocumentTitle } from "./app-shell";

export interface PageHeaderProps {
  title: string;
  description?: ReactNode;
  actions?: ReactNode;
  breadcrumb?: ReactNode;
  meta?: ReactNode;
  size?: "3xl" | "4xl";
  focusOnNavigate?: boolean;
}

export function PageHeader({
  title, description, actions, breadcrumb, meta, size = "3xl", focusOnNavigate = true,
}: PageHeaderProps) {
  useDocumentTitle(title);

  return (
    <div data-page-header="" className="flex flex-col gap-4">
      {breadcrumb}
      <div className="flex flex-wrap items-start justify-between gap-4">
        <div className="flex min-w-0 flex-col gap-2">
          {/* tabIndex -1: alvo do foco após troca de rota (AppShell). data-route-focus="off" desliga. */}
          <Heading level={1} size={size} tabIndex={-1} data-route-focus={focusOnNavigate ? undefined : "off"}>
            {title}
          </Heading>
          {description && <p className="max-w-reading text-base text-fg-secondary">{description}</p>}
          {meta && <div className="flex flex-wrap items-center gap-x-4 gap-y-1 text-sm text-fg-secondary">{meta}</div>}
        </div>
        {actions && <div className="flex flex-wrap items-center gap-3">{actions}</div>}
      </div>
    </div>
  );
}
```

## Faça / Não faça

| ✅ Faça | ❌ Não faça |
|---|---|
| Título = nome da página, igual ao item da navegação ("Faturas") | Saudação ("Bem-vindo de volta, Ana! 👋") como título |
| Uma ação primária | Três botões primários |
| Descrição curta e útil | Descrição de marketing ("Gerencie tudo em um só lugar") |
| `PageHeader` em toda página | `h1` escrito à mão, ou página sem `h1` |

## Critérios de aceite

- [ ] Um `h1` por página, com o mesmo texto do `document.title` (antes de " — Produto")
- [ ] Na navegação SPA, o foco vai para o `h1` e o leitor de tela o anuncia; no primeiro carregamento, não
- [ ] A 320px, as ações quebram para baixo do título sem sobrepor
- [ ] A descrição não passa de `max-w-reading`
