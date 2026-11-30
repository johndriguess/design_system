# Badge

> Lote: C · Status: rascunho · Itens NBR 17225: 5.2.3, 5.11.1, 5.11.3, 5.13.10

Rótulo curto e **não interativo** que classifica um item: status de uma fatura ("Paga", "Vencida"), categoria ("Recorrente"), contagem ("3").

## Quando usar

- Status de um registro em tabela, card ou cabeçalho de página.
- Categoria ou atributo curto (1 a 2 palavras).
- Contagem ao lado de um item de navegação ou aba.
- **Não** use para:
  - ação ou filtro clicável: use `Button` ou, para filtros removíveis, `Tag`. A `Tag` fica no **Lote D**, junto com os filtros da `Table` e o `Combobox` de seleção múltipla;
  - frases: badge com mais de 3 palavras é texto;
  - enfeitar títulos ("Novo!", "Beta" em todo lugar).

## Anatomia

```
[✓ Paga]   [⚠ Vence hoje]   [Recorrente]   [3]
 status      status           neutro        contagem
```

| Slot | Regra |
|---|---|
| ícone | **Só em badge de status.** `size-3.5`, `aria-hidden`, na cor do tom. Neutro e contagem: sem ícone (§8.1) |
| texto | `text-xs font-medium`, caixa de frase. **NUNCA** caixa alta com espaçamento largo |

Visual: `inline-flex min-h-6 items-center gap-1 rounded-indicator px-2`. Borda transparente (o alto contraste do Windows a pinta e o badge mantém o contorno).

## Tons

| Tom | Classes | Uso |
|---|---|---|
| `neutral` (padrão) | `bg-muted text-fg` | Categoria, atributo |
| `info` | `bg-info-subtle text-info-fg` + `Info` | Em análise, rascunho |
| `success` | `bg-success-subtle text-success-fg` + `CircleCheck` | Paga, ativa, concluída |
| `warning` | `bg-warning-subtle text-warning-fg` + `TriangleAlert` | Vence hoje, pendente |
| `danger` | `bg-danger-subtle text-danger-fg` + `CircleAlert` | Vencida, falhou, bloqueada |

Não há tom `accent`: a cor de destaque é da ação primária e do item ativo (§3.2).

## Contagem

- Número em `tabular-nums`. Acima de 99, mostre "99+".
- O número sozinho não diz o que conta. Passe `countLabel`: `<Badge count={3} countLabel="faturas pendentes" />` → visível "3", lido "3 faturas pendentes".
- Contagem que muda sozinha (notificações chegando) **não** é anunciada pelo badge. Se for relevante, use `announce()`.

## Acessibilidade

- O texto é o conteúdo: badges não precisam de `aria-label`. O ícone é `aria-hidden` porque o texto já diz o status.
- O status nunca depende só da cor (NBR 5.11.1): há sempre texto, e nos de status também ícone.
- **Contraste:** `status-*-text` sobre `status-*-subtle` ≥ 4.5:1; `text-fg` sobre `muted` ≥ 7:1; ícone `status-*` sobre `status-*-subtle` ≥ 3:1 (§3.3).

## Implementação de referência

```tsx
// badge.tsx
import type { ReactNode } from "react";
import { CircleAlert, CircleCheck, Info, TriangleAlert } from "lucide-react";
import { clsx } from "clsx";

export type BadgeTone = "neutral" | "info" | "success" | "warning" | "danger";

const tones = {
  neutral: { box: "bg-muted text-fg",                     icon: null,          Icon: null },
  info:    { box: "bg-info-subtle text-info-fg",          icon: "text-info",    Icon: Info },
  success: { box: "bg-success-subtle text-success-fg",    icon: "text-success", Icon: CircleCheck },
  warning: { box: "bg-warning-subtle text-warning-fg",    icon: "text-warning", Icon: TriangleAlert },
  danger:  { box: "bg-danger-subtle text-danger-fg",      icon: "text-danger",  Icon: CircleAlert },
} as const;

const base =
  "inline-flex min-h-6 items-center gap-1 rounded-indicator border border-transparent px-2 " +
  "text-xs font-medium whitespace-nowrap";

type BadgeProps =
  | { tone?: BadgeTone; children: ReactNode; count?: never; countLabel?: never; className?: string }
  | { tone?: never; children?: never; count: number; countLabel: string; className?: string };

export function Badge(props: BadgeProps) {
  if (props.count !== undefined) {
    const shown = props.count > 99 ? "99+" : String(props.count);
    return (
      <span className={clsx(base, tones.neutral.box, "tabular-nums", props.className)}>
        {shown}
        <span className="sr-only"> {props.countLabel}</span>
      </span>
    );
  }
  const t = tones[props.tone ?? "neutral"];
  return (
    <span className={clsx(base, t.box, props.className)}>
      {t.Icon && <t.Icon aria-hidden="true" className={clsx("size-3.5 shrink-0", t.icon)} />}
      {props.children}
    </span>
  );
}
```

## Uso

```tsx exemplo
<Badge tone="success">Paga</Badge>
<Badge tone="danger">Vencida</Badge>
<Badge>Recorrente</Badge>
<Badge count={3} countLabel="faturas pendentes" />
```

## Faça / Não faça

| ✅ Faça | ❌ Não faça |
|---|---|
| "Paga", "Vencida", "Em análise" | "PAGA" em caixa alta espaçada |
| Ícone + texto em status | Bolinha colorida sem texto |
| Neutro sem ícone | Ícone decorativo em badge de categoria |
| `count` com `countLabel` | Número solto que o leitor de tela lê sem contexto |
| `rounded-indicator` | Pílula `rounded-full` com sombra ou gradiente |

## Critérios de aceite

- [ ] Status legível sem cor (texto + ícone) e em alto contraste (contorno)
- [ ] `count` sem `countLabel` não compila (TypeScript)
- [ ] Contagem acima de 99 mostra "99+"
- [ ] Badge não recebe foco nem tem handlers de clique
