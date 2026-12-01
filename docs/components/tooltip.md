# Tooltip

> Lote: D · Status: rascunho · Itens NBR 17225: 5.1.7, 5.1.8, 5.1.9, 5.8.3, 5.13.7, 5.13.10

Texto curto que aparece ao passar o ponteiro **ou** focar um controle. Ele **repete** uma informação que já existe de outra forma, normalmente o nome acessível de um `IconButton` (§10.5).

## Quando usar

- Rótulo visível de `IconButton` (automático: o `IconButton` já usa o Tooltip).
- Rótulo de item da `Sidebar` recolhida (automático).
- Atalho de teclado de uma ação já rotulada: "Salvar (Ctrl+S)".
- **Não** use para:
  - informação que só existe no tooltip (Anexo A.1.3): instruções, regras de validação, avisos. Coloque no texto da página;
  - conteúdo interativo (links, botões): use `Popover`;
  - elementos não focáveis (texto, ícone solto): o teclado nunca chegaria lá;
  - o atributo `title`, **nunca**.

## Comportamento (NBR 5.1.7 a 5.1.9)

| Regra | Como |
|---|---|
| Abre no hover **e** no foco por teclado | `TooltipTrigger` do React Aria |
| Atraso para abrir: 400ms no hover; imediato no foco | `delay={400}`. Passando de um tooltip a outro, o seguinte abre sem atraso |
| Continua aberto com o ponteiro **sobre o próprio tooltip** (5.1.8) | O React Aria reabre o tooltip no hover dele; o fechamento espera 300ms (`closeDelay`) |
| Fecha com **Esc** sem mover o foco (5.1.9, dispensável) | Nativo do React Aria |
| Não some por tempo enquanto o ponteiro ou o foco estão ali (5.1.8) | Sem timer de fechamento |
| Fecha ao acionar o controle | Nativo |

## Visual

`bg-inverse text-fg-inverse text-xs rounded-control px-2 py-1 max-w-64`, sem sombra, sem seta. `z-(--z-popover)`: é renderizado num portal no fim do `body` e precisa ficar acima de modais.

Um tooltip só tem texto, nunca elementos focáveis, por isso não precisa de `data-surface="inverse"`.

## Nome acessível duplicado

O `TooltipTrigger` liga o tooltip ao gatilho com `aria-describedby`. Quando o texto do tooltip **é igual** ao nome acessível (caso do `IconButton`), o leitor leria "Fechar, botão, Fechar". A prop `redundant` remove essa ligação: o nome já vem do `aria-label`, e o tooltip fica só para quem enxerga.

| Caso | `redundant` |
|---|---|
| `IconButton`, item da Sidebar recolhida | `true` (texto = nome) |
| Atalho de teclado ("Ctrl+S") ou complemento | `false` (o tooltip descreve algo a mais) |

## Acessibilidade

- O gatilho **DEVE** ser focável e repassar `ref` e props para o elemento DOM (`button`, `a`). O React Aria avisa no console de desenvolvimento quando não é.
- **Não** envolva um `Button` do React Aria com `redundant`: ele lê o contexto do tooltip por conta própria e recoloca o `aria-describedby`. Para gatilhos só com ícone, use o nosso `IconButton` (veja `dropdown-menu.md`).
- **Contraste:** `text-inverse` sobre `bg-inverse` ≥ 4.5:1 (§3.3).
- Em telas de toque não há hover. Por isso o tooltip nunca carrega informação exclusiva.

## Implementação de referência

```tsx
// tooltip.tsx
import { forwardRef, cloneElement, type ComponentProps, type ReactElement, type ReactNode, type Ref } from "react";
import { Focusable, Tooltip as AriaTooltip, TooltipTrigger } from "react-aria-components";

/** Tipo de filho que o <Focusable> aceita. */
type TriggerElement = ComponentProps<typeof Focusable>["children"];

function assignRef<T>(ref: Ref<T> | undefined, value: T | null) {
  if (typeof ref === "function") ref(value);
  else if (ref) (ref as { current: T | null }).current = value;
}

/**
 * Repassa props e ref ao filho, sem o aria-describedby do tooltip.
 * Usado quando o texto do tooltip é igual ao nome acessível do gatilho.
 * A ref do próprio filho é PRESERVADA (somada à do tooltip), senão o forwardRef
 * do IconButton deixaria de funcionar.
 * Os handlers do filho também são preservados: cloneElement substituiria o
 * onPointerDown/onKeyDown que um <Pressable> (DialogTrigger, MenuTrigger) passou
 * ao IconButton, e o botão deixaria de abrir o popover (visto no Kitchen Sink).
 */
const OmitDescription = forwardRef<HTMLElement, { children: ReactElement<Record<string, unknown>> }>(
  function OmitDescription({ children, ...props }, ref) {
    const { "aria-describedby": _omit, ...rest } = props as Record<string, unknown>;
    const own = children.props;
    const merged: Record<string, unknown> = { ...rest };
    for (const [key, handler] of Object.entries(rest)) {
      const ownHandler = own[key];
      if (/^on[A-Z]/.test(key) && typeof handler === "function" && typeof ownHandler === "function") {
        merged[key] = (...args: unknown[]) => { ownHandler(...args); handler(...args); };
      }
    }
    // React 19: ref nas props; React 18: ref no elemento
    const childRef = (own.ref ?? (children as unknown as { ref?: Ref<HTMLElement> }).ref) as Ref<HTMLElement> | undefined;
    return cloneElement(children, {
      ...merged,
      ref: (node: HTMLElement | null) => { assignRef(ref, node); assignRef(childRef, node); },
    });
  },
);

export interface TooltipProps {
  content: ReactNode;
  /** Gatilho focável que repassa ref e props (button, a, IconButton). */
  children: ReactElement;
  /** true quando `content` é igual ao nome acessível do gatilho. */
  redundant?: boolean;
  placement?: "top" | "bottom" | "start" | "end";
}

export function Tooltip({ content, children, redundant = false, placement = "top" }: TooltipProps) {
  const trigger = (redundant ? <OmitDescription>{children as ReactElement<Record<string, unknown>>}</OmitDescription> : children) as TriggerElement;
  return (
    <TooltipTrigger delay={400} closeDelay={300}>
      <Focusable>{trigger}</Focusable>
      <AriaTooltip
        placement={placement}
        offset={6}
        className="z-(--z-popover) max-w-64 rounded-control bg-inverse px-2 py-1 text-xs text-fg-inverse"
      >
        {content}
      </AriaTooltip>
    </TooltipTrigger>
  );
}
```

## Uso

```tsx exemplo
// automático no IconButton
<IconButton label="Fechar" icon={<X />} onClick={fechar} />

// complemento: atalho de uma ação já rotulada
<Tooltip content="Atalho: Ctrl+S">
  <Button variant="primary" type="submit">Salvar alterações</Button>
</Tooltip>
```

## Faça / Não faça

| ✅ Faça | ❌ Não faça |
|---|---|
| Tooltip com o mesmo texto do `label` do IconButton | `title="Fechar"` |
| Texto curto, sem pontuação final | Parágrafo, link ou botão dentro do tooltip |
| Informação também disponível sem o tooltip | Regra de senha só no tooltip de um ícone "?" |
| Gatilho focável | Tooltip num `<span>` ou num ícone solto |

## Critérios de aceite

- [ ] Abre com hover (após 400ms) e com Tab (imediato)
- [ ] Mover o ponteiro do gatilho para o tooltip não o fecha
- [ ] Esc fecha o tooltip e o foco continua no gatilho
- [ ] Com `redundant`, o leitor lê o nome uma única vez
- [ ] Aparece acima de um Dialog aberto
