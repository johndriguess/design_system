# Badge

> Lote: C · Status: rascunho · Itens NBR 17225: 5.2.3, 5.11.1, 5.11.3, 5.13.10

Rótulo curto e **não interativo** que classifica um item: status de uma fatura ("Paga", "Vencida"), categoria ("Recorrente"), contagem ("3").

## Quando usar

- Status de um registro em tabela, card ou cabeçalho de página.
- Categoria ou atributo curto (1 a 2 palavras).
- Contagem ao lado de um item de navegação ou aba.
- **Não** use para:
  - ação ou filtro clicável: use `Button` ou, para filtros removíveis, `TagList` ([`tag.md`](tag.md));
  - frases: badge com mais de 3 palavras é texto;
  - enfeitar títulos ("Novo!", "Beta" em todo lugar).

## Anatomia

```
[Paga]   [Vence hoje]   [Recorrente]   [3]
 status   status         neutro        contagem
```

| Slot | Regra |
|---|---|
| ícone | **Nenhum**, em nenhum tom. O texto já diz o status |
| texto | `text-xs font-medium`, caixa de frase, **sempre preto ou branco** (`text-on-{tom}` ou `text-fg`), nunca colorido. **NUNCA** caixa alta com espaçamento largo |

Visual: `inline-flex min-h-6 items-center rounded-indicator px-2`, **fundo sólido**. Borda transparente (o alto contraste do Windows a pinta e o badge mantém o contorno).

## Tons

| Tom | Classes | Uso |
|---|---|---|
| `neutral` (padrão) | `bg-muted text-fg` | Categoria, atributo, contagem |
| `info` | `bg-info text-on-info` | Em análise, rascunho |
| `success` | `bg-success text-on-success` | Paga, ativa, concluída |
| `warning` | `bg-warning text-on-warning` | Vence hoje, pendente |
| `danger` | `bg-danger text-on-danger` | Vencida, falhou, bloqueada |

O texto `on-*` é branco ou quase preto conforme o fundo e o tema (no claro, branco sobre azul, verde e vermelho e quase preto sobre âmbar; no escuro, quase preto em todos). **NUNCA** `text-{tom}-fg` sobre fundo sólido nem fundo `-subtle` em badge.

Não há tom `accent`: a cor de destaque é da ação primária e do item ativo (§3.2).

## Contagem

- Número em `tabular-nums`. Acima de 99, mostre "99+".
- O número sozinho não diz o que conta. Passe `countLabel`: `<Badge count={3} countLabel="faturas pendentes" />` → visível "3", lido "3 faturas pendentes".
- Contagem que muda sozinha (notificações chegando) **não** é anunciada pelo badge. Se for relevante, use `announce()`.

## Acessibilidade

- O texto é o conteúdo: badges não precisam de `aria-label`.
- O status nunca depende só da cor (NBR 5.11.1): o texto diz o status sozinho ("Paga", "Vencida"). Por isso o texto do badge de status tem que ser autoexplicativo; "OK", "!" ou um ponto colorido não servem.
- **Contraste:** `on-status-*` sobre `status-*` ≥ 4.5:1; `text-fg` sobre `muted` ≥ 7:1 (§3.3).

## Implementação de referência

```tsx
// badge.tsx
import type { ReactNode } from "react";
import { clsx } from "clsx";

export type BadgeTone = "neutral" | "info" | "success" | "warning" | "danger";

// Fundo sólido; texto sempre preto/branco (on-*), nunca colorido.
const tones = {
  neutral: "bg-muted text-fg",
  info:    "bg-info text-on-info",
  success: "bg-success text-on-success",
  warning: "bg-warning text-on-warning",
  danger:  "bg-danger text-on-danger",
} as const;

const base =
  "inline-flex min-h-6 items-center rounded-indicator border border-transparent px-2 " +
  "text-xs font-medium whitespace-nowrap";

type BadgeProps =
  | { tone?: BadgeTone; children: ReactNode; count?: never; countLabel?: never; className?: string }
  | { tone?: never; children?: never; count: number; countLabel: string; className?: string };

export function Badge(props: BadgeProps) {
  if (props.count !== undefined) {
    const shown = props.count > 99 ? "99+" : String(props.count);
    return (
      <span className={clsx(base, tones.neutral, "tabular-nums", props.className)}>
        {shown}
        <span className="sr-only"> {props.countLabel}</span>
      </span>
    );
  }
  return (
    <span className={clsx(base, tones[props.tone ?? "neutral"], props.className)}>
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
| Fundo sólido + texto preto/branco | Texto colorido, fundo pastel (`-subtle`) |
| Texto que diz o status sozinho | Ícone no badge; bolinha colorida sem texto |
| `count` com `countLabel` | Número solto que o leitor de tela lê sem contexto |
| `rounded-indicator` | Pílula `rounded-full` com sombra ou gradiente |

## Critérios de aceite

- [ ] Status legível sem cor (o texto basta) e em alto contraste (contorno)
- [ ] `count` sem `countLabel` não compila (TypeScript)
- [ ] Contagem acima de 99 mostra "99+"
- [ ] Badge não recebe foco nem tem handlers de clique
