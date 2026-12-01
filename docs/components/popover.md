# Popover

> Lote: D · Status: rascunho · Itens NBR 17225: 5.1.4, 5.1.7, 5.8.3, 5.13.10, 5.13.13

Painel flutuante **com conteúdo interativo**, aberto por um botão: filtros rápidos, seletor de colunas, detalhes de um item com ações.

## Quando usar

| Precisa de | Use |
|---|---|
| Texto curto que repete o nome de um controle | `Tooltip` |
| Lista de ações ("Duplicar", "Arquivar") | `DropdownMenu` |
| Formulário curto ou conteúdo com links/controles, sem bloquear a página | **Popover** |
| Tarefa que exige atenção total ou confirmação | `Dialog` / `AlertDialog` |

- **Não** abra por hover. Sempre por clique, Enter ou Espaço.
- **Não** coloque um formulário longo ou com mais de ~4 campos: use `Drawer` ou `Dialog`.

## Comportamento

| Ação | Resultado |
|---|---|
| Clique / Enter / Espaço no gatilho | Abre; o foco vai para o primeiro elemento focável do painel |
| Esc | Fecha; o foco volta ao gatilho |
| Clique fora | Fecha; o foco volta ao gatilho |
| Tab no último elemento | Permanece no painel enquanto ele está aberto |

O gatilho tem `aria-expanded` e `aria-controls` automáticos (React Aria `DialogTrigger`).

## Visual

Nível "Raised" de §6.3: `bg-raised border border-line-floating shadow-raised rounded-container p-4`, `max-w-80` (`w-[min(20rem,calc(100vw-2rem))]` a 320px). `z-(--z-popover)`, portal no fim do `body`. Sem seta.

Título opcional (`title`) vira o nome acessível do painel (`role="dialog"` + `aria-labelledby`). Sem título, passe `aria-label`.

## Acessibilidade

- O painel é um `role="dialog"` com nome e comportamento **modal leve** (padrão do React Aria): enquanto aberto, o resto da página fica oculto para o leitor de tela e o foco fica no painel, mas um clique fora fecha sem exigir decisão.
- O foco entra no painel ao abrir e volta ao gatilho ao fechar (NBR 5.1.4).
- **Contraste:** conteúdo com os tokens normais sobre `raised`.

## Implementação de referência

```tsx
// popover.tsx
import type { ReactNode } from "react";
import { Button as AriaButton, Dialog, DialogTrigger, Heading, Popover as AriaPopover } from "react-aria-components";
import { clsx } from "clsx";
import { buttonClasses, type ButtonVariant, type ButtonSize } from "./button";

export interface PopoverProps {
  /** Texto do botão gatilho. */
  trigger: ReactNode;
  triggerVariant?: ButtonVariant;
  triggerSize?: ButtonSize;
  /** Título visível do painel; vira o nome acessível. */
  title?: string;
  /** Obrigatório quando não há `title`. */
  "aria-label"?: string;
  placement?: "bottom start" | "bottom end" | "top start" | "top end";
  children: ReactNode | ((opts: { close: () => void }) => ReactNode);
}

export function Popover({
  trigger, triggerVariant = "secondary", triggerSize = "md", title, placement = "bottom start", children, ...aria
}: PopoverProps) {
  return (
    <DialogTrigger>
      <AriaButton className={buttonClasses(triggerVariant, triggerSize)}>{trigger}</AriaButton>
      <AriaPopover
        placement={placement}
        offset={8}
        className="z-(--z-popover) w-[min(20rem,calc(100vw-2rem))] rounded-container border border-line-floating bg-raised p-4 shadow-raised"
      >
        <Dialog aria-label={title ? undefined : aria["aria-label"]} className="flex flex-col gap-3 outline-none">
          {({ close }) => (
            <>
              {title && <Heading slot="title" level={2} className={clsx("text-base font-semibold text-fg")}>{title}</Heading>}
              {typeof children === "function" ? children({ close }) : children}
            </>
          )}
        </Dialog>
      </AriaPopover>
    </DialogTrigger>
  );
}
```

> `outline-none` no `Dialog` é a única exceção ao anel de foco: o painel recebe foco programático só quando não tem nenhum elemento focável, e ele já é delimitado pela borda. Os controles internos mantêm o anel global.

## Uso

```tsx exemplo
<Popover trigger="Colunas" title="Colunas visíveis">
  {({ close }) => (
    <>
      <Checkbox label="Vencimento" defaultChecked />
      <Checkbox label="Cliente" defaultChecked />
      <Button size="sm" variant="primary" onClick={close}>Aplicar</Button>
    </>
  )}
</Popover>
```

## Faça / Não faça

| ✅ Faça | ❌ Não faça |
|---|---|
| Abrir por clique | Abrir no hover |
| Título curto quando há controles | Popover sem nome acessível |
| Conteúdo curto | Formulário de 8 campos num popover |
| Fechar e devolver o foco ao gatilho | Popover que some e deixa o foco no `body` |

## Critérios de aceite

- [ ] Enter/Espaço no gatilho abre e move o foco para dentro
- [ ] Esc e clique fora fecham e devolvem o foco ao gatilho
- [ ] `aria-expanded` acompanha o estado
- [ ] A 320px, o painel cabe na largura (16px de margem de cada lado)
- [ ] Aparece acima da Topbar e de um Dialog aberto
