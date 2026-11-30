# Card

> Lote: B · Status: rascunho · Itens NBR 17225: 5.1.1, 5.3.5, 5.7.4, 5.7.10, 5.11.1, 5.11.6

Superfície **plana** que agrupa informação sobre **um** objeto ou tema (uma fatura, um cliente, um resumo). Pode ser clicável, levando ao detalhe do objeto.

## Quando usar

| Use Card | Não use Card |
|---|---|
| Itens independentes exibidos em grade (projetos, clientes) | Lista de itens comparáveis → `Table` ou lista com `divide-y` |
| Blocos de resumo num dashboard | Agrupar campos de formulário → `Fieldset` ou `Section` |
| Painel de detalhe com título e ações | **Dentro de outro card** (anti-padrão #8) → espaçamento + `divide-y` |
| | Só para "enfeitar" uma seção → `Section` sem moldura |

## Anatomia

```
┌──────────────────────────────────────────────┐  rounded-container · border-line-subtle · bg-surface
│ Título do card                    [ações]     │  ← Heading (nível do contexto) · ações secundárias
│ Descrição curta                               │  ← text-sm text-fg-secondary
│                                               │
│ Corpo                                         │
│                                               │
├───────────────────────────────────────────────┤  ← divisória opcional (border-t line-subtle)
│ Rodapé: metadados ou ações                    │
└──────────────────────────────────────────────┘
```

| Slot | Regra |
|---|---|
| `title` | Heading com nível **automático** (próximo nível do contexto: `h2` direto na página, `h3` dentro de `Section`). Tamanho padrão `lg` |
| `description` | Opcional |
| `actions` | Só em card **não** clicável. Botões `ghost`/`secondary` ou `IconButton` de "Mais ações" |
| corpo | Livre, mas sem outro Card |
| `footer` | Opcional; separado por `border-t border-line-subtle` |

Padding: `p-(--space-card)`, que é 24px no padrão e 16px com `data-density="compact"`. Espaço interno `gap-4`.

**Plano:** borda de 1px, **nunca sombra** (§6.3). Em grade: `grid gap-4 sm:grid-cols-2 lg:grid-cols-3`.

## Card clicável (`href`)

O card inteiro leva ao detalhe, mas há **um único link**: o título (NBR 5.7.10). A área clicável é estendida com um pseudo-elemento que cobre o card.

- O texto do link é o título, que identifica o destino sozinho ou com o contexto do card (NBR 5.7.4).
- Hover em qualquer ponto: a borda escurece (`border-line`) e o título ganha sublinhado.
- Foco: o anel é desenhado no **card inteiro** (`has-[a:focus-visible]:outline-*`), não só no texto do título.
- **Card clicável não tem outros elementos interativos.** Botões dentro de uma área clicável criam alvos sobrepostos e confusos. Se precisar de ações, use card não clicável com um link "Ver detalhes" explícito.

## Implementação de referência

```tsx
// card.tsx
import type { ReactNode } from "react";
import { clsx } from "clsx";
import { Heading, type HeadingSize } from "./heading";

const surface = "relative flex flex-col gap-4 rounded-container border border-line-subtle bg-surface p-(--space-card)";

interface CardBaseProps {
  title: ReactNode;
  titleSize?: HeadingSize;
  description?: ReactNode;
  children?: ReactNode;
  footer?: ReactNode;
  className?: string;
}

/** Card estático: pode ter ações. */
interface StaticCardProps extends CardBaseProps {
  href?: undefined;
  actions?: ReactNode;
}

/** Card clicável: um único link (o título); sem outras ações. */
interface LinkCardProps extends CardBaseProps {
  href: string;
  actions?: never;
}

export type CardProps = StaticCardProps | LinkCardProps;

export function Card({ title, titleSize = "lg", description, actions, href, children, footer, className }: CardProps) {
  const isLink = href !== undefined;

  return (
    <div
      className={clsx(
        surface,
        isLink && [
          "transition-colors duration-(--duration-fast) ease-standard",
          "has-[a:hover]:border-line",
          "has-[a:focus-visible]:outline-2 has-[a:focus-visible]:outline-offset-2 has-[a:focus-visible]:outline-focus",
        ],
        className,
      )}
    >
      <div className="flex items-start justify-between gap-4">
        <div className="flex min-w-0 flex-col gap-1">
          <Heading size={titleSize}>
            {isLink ? (
              <a
                href={href}
                className="text-fg hover:underline focus-visible:outline-none after:absolute after:inset-0 after:rounded-container"
              >
                {title}
              </a>
            ) : (
              title
            )}
          </Heading>
          {description && <p className="text-sm text-fg-secondary">{description}</p>}
        </div>
        {!isLink && actions && <div className="flex shrink-0 items-center gap-2">{actions}</div>}
      </div>

      {children && <div className="flex flex-col gap-4">{children}</div>}

      {footer && (
        <div className="-mx-(--space-card) -mb-(--space-card) border-t border-line-subtle px-(--space-card) py-4 text-sm text-fg-secondary">
          {footer}
        </div>
      )}
    </div>
  );
}
```

> O `focus-visible:outline-none` no link só é permitido porque o card desenha o substituto (`has-[a:focus-visible]:outline-*`).

## Faça / Não faça

| ✅ Faça | ❌ Não faça |
|---|---|
| Borda de 1px, sem sombra | `shadow-*`, gradiente, borda colorida lateral, `rounded-2xl` |
| Título com o nome do objeto ("Fatura 1234 · Padaria Dois Irmãos") | Título genérico ("Detalhes", "Info") |
| Card clicável com um único link no título | Imagem, título e botão "Ver" como três links para o mesmo lugar |
| Métrica com unidade, período e comparação ("R$ 48.230,00 em nov · +12% vs. out") | Número gigante sem contexto, ícone em círculo colorido |
| Grade com `gap-4` | Cards dentro de cards |

## Critérios de aceite

- [ ] Nível do título correto na página e dentro de `Section`
- [ ] Card clicável: um único link; clicar em qualquer ponto navega; anel de foco no card inteiro
- [ ] Card clicável não aceita `actions` (TypeScript)
- [ ] Padding muda com `data-density="compact"`
- [ ] Sem sombra em nenhum tema
