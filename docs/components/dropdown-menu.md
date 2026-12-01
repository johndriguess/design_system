# DropdownMenu

> Lote: D · Status: rascunho · Itens NBR 17225: 5.1.1, 5.1.4, 5.8.3, 5.8.9, 5.11.1, 5.13.12, 5.13.13

Lista de **ações** aberta por um botão: "Mais ações" numa linha de tabela, menu da conta na Topbar, "Exportar como…".

## Quando usar

- 3 ou mais ações secundárias que não cabem como botões.
- **Não** use para:
  - **navegação** entre páginas: use links (`Sidebar`, `Tabs` de navegação, links comuns). Um menu de links é aceitável só no menu da conta (Perfil, Sair);
  - escolher um valor de formulário: use `Select` ou `Combobox`;
  - uma ou duas ações: mostre os botões direto;
  - esconder a ação principal da tela.

## Anatomia

```
[Mais ações ▾]
┌──────────────────────────┐
│ ✎  Editar                │  ← item: ícone (opcional, em todos ou nenhum) + rótulo
│ ⧉  Duplicar              │
│ ──────────────────────── │  ← separador entre grupos
│ 🗑  Excluir…              │  ← destrutivo: text-danger-fg, "…" = abre confirmação
└──────────────────────────┘
```

| Slot | Regra |
|---|---|
| gatilho | Botão com texto ("Ações", "Exportar") ou `iconLabel` (ícone `MoreHorizontal` + nome acessível + tooltip). Chevron `▾` só no gatilho com texto |
| item | `min-h-control-md px-3 text-sm`, verbo no infinitivo. Ícone `size-4` opcional, em todos ou nenhum (§8.1) |
| destrutivo | `tone="danger"`: `text-danger-fg`. Termina com "…" quando abre um `AlertDialog` |
| desabilitado | Evite: prefira esconder a ação ou explicar. Se usar, `opacity-50` e o motivo fica visível fora do menu |
| separador | `<Separator>` entre grupos |

Visual do painel: `bg-raised border border-line-floating shadow-raised rounded-container p-1`, `min-w-48`, `z-(--z-popover)`.

## Item destacado (foco e hover)

O item ativo recebe **foco real no DOM** e mostra o anel de foco **interno** (`-outline-offset-2`), além de `bg-accent-subtle`.

- O fundo sozinho não basta. No tema escuro, `bg-muted` e `bg-raised` são o mesmo tom (1:1), então a regra é: **destaque de item em lista = anel `focus-ring`** (≥ 3:1 sobre `accent-subtle`, §3.3) + fundo como reforço.
- No hover, só o fundo (feedback de ponteiro, isento).

## Teclado (padrão APG Menu Button, via React Aria)

| Tecla | Ação |
|---|---|
| Enter / Espaço / ↓ no gatilho | Abre e foca o primeiro item |
| ↑ no gatilho | Abre e foca o último item |
| ↑ / ↓ | Move entre itens (circular) |
| Home / End | Primeiro / último item |
| Letra | Vai ao próximo item que começa com ela |
| Enter / Espaço no item | Executa e fecha; o foco volta ao gatilho |
| Esc | Fecha; o foco volta ao gatilho |
| Tab | Fecha e segue a ordem da página |

Abre **por clique**, nunca por hover (NBR 5.8.9).

## Acessibilidade

- `role="menu"`/`menuitem`, `aria-haspopup` e `aria-expanded` no gatilho: React Aria.
- Gatilho só com ícone: é o nosso `IconButton` (ligado ao menu pelo `Pressable` do React Aria). O nome com o contexto ("Mais ações, fatura 1234") é também o texto do tooltip, lido uma vez só.
- Contexto em linhas de tabela: o nome do gatilho inclui o registro, com texto oculto **depois** do visível (NBR 5.13.7): `iconLabel="Mais ações"` + `context="fatura 1234"` → "Mais ações, fatura 1234".
- **Contraste:** `text-fg` e `text-danger-fg` sobre `raised` e `accent-subtle`; anel ≥ 3:1.

## Implementação de referência

```tsx
// dropdown-menu.tsx
import type { ReactNode } from "react";
import type { ComponentProps } from "react";
import {
  Button as AriaButton, Menu, MenuItem as AriaMenuItem, MenuSection, MenuTrigger, Popover, Pressable, Separator,
  type MenuItemProps as AriaMenuItemProps,
} from "react-aria-components";
import { ChevronDown, MoreHorizontal } from "lucide-react";
import { clsx } from "clsx";
import { buttonClasses, IconButton, type ButtonVariant, type ButtonSize } from "./button";

type PressableChild = ComponentProps<typeof Pressable>["children"];

export interface DropdownMenuProps {
  /** Texto do gatilho. Use isto OU `iconLabel`. */
  label?: string;
  /** Gatilho só com ícone: nome acessível + tooltip. */
  iconLabel?: string;
  /** Complemento oculto do nome, ex.: "fatura 1234" (linhas de tabela). */
  context?: string;
  variant?: ButtonVariant;
  size?: ButtonSize;
  placement?: "bottom start" | "bottom end";
  /** Executado com a `id` do item escolhido. */
  onAction: (id: string) => void;
  children: ReactNode;
}

export function DropdownMenu({
  label, iconLabel, context, variant = "secondary", size = "md", placement = "bottom start", onAction, children,
}: DropdownMenuProps) {
  const name = iconLabel ?? label ?? "";
  const ariaLabel = context ? `${name}, ${context}` : iconLabel;

  // Gatilho só com ícone: nosso IconButton (tooltip sem nome duplicado), ligado ao menu pelo <Pressable>.
  // O Button do React Aria recolocaria o aria-describedby do tooltip (tooltip.md).
  const trigger = iconLabel ? (
    <Pressable>
      {(
        <IconButton
          label={ariaLabel ?? iconLabel}
          icon={<MoreHorizontal />}
          variant={variant === "primary" ? "ghost" : variant}
          size={size}
        />
      ) as unknown as PressableChild}
    </Pressable>
  ) : (
    <AriaButton aria-label={context ? ariaLabel : undefined} className={buttonClasses(variant, size)}>
      {label}
      <ChevronDown aria-hidden="true" />
    </AriaButton>
  );

  return (
    <MenuTrigger>
      {trigger}
      <Popover
        placement={placement}
        offset={4}
        className="z-(--z-popover) min-w-48 rounded-container border border-line-floating bg-raised p-1 shadow-raised"
      >
        <Menu onAction={(key) => onAction(String(key))} className="flex flex-col outline-none">
          {children}
        </Menu>
      </Popover>
    </MenuTrigger>
  );
}

export interface MenuItemProps extends Omit<AriaMenuItemProps, "className" | "children"> {
  id: string;
  children: ReactNode;
  icon?: ReactNode;
  tone?: "default" | "danger";
}

export function MenuItem({ icon, tone = "default", children, ...props }: MenuItemProps) {
  return (
    <AriaMenuItem
      {...props}
      textValue={typeof children === "string" ? children : undefined}
      className={clsx(
        "flex min-h-control-md cursor-default items-center gap-3 rounded-control px-3 text-sm outline-none",
        tone === "danger" ? "text-danger-fg" : "text-fg",
        "data-focused:bg-accent-subtle data-hovered:bg-accent-subtle",
        // anel interno: o fundo sozinho some no escuro (muted = raised)
        "data-focus-visible:outline-2 data-focus-visible:outline-solid data-focus-visible:-outline-offset-2 data-focus-visible:outline-focus",
        "data-disabled:opacity-50 [&_svg]:size-4 [&_svg]:shrink-0",
      )}
    >
      {icon && <span aria-hidden="true" className="inline-flex">{icon}</span>}
      <span>{children}</span>
    </AriaMenuItem>
  );
}

export function MenuSeparator() {
  return <Separator className="my-1 border-t border-line-subtle" />;
}

export { MenuSection };
```

## Uso

```tsx exemplo
<DropdownMenu iconLabel="Mais ações" context={`fatura ${f.numero}`} variant="ghost" onAction={(id) => acoes[id](f)}>
  <MenuItem id="editar" icon={<Pencil />}>Editar</MenuItem>
  <MenuItem id="duplicar" icon={<Copy />}>Duplicar</MenuItem>
  <MenuSeparator />
  <MenuItem id="excluir" icon={<Trash2 />} tone="danger">Excluir…</MenuItem>
</DropdownMenu>
```

## Faça / Não faça

| ✅ Faça | ❌ Não faça |
|---|---|
| Verbo no infinitivo: "Duplicar", "Exportar CSV" | Substantivos soltos: "Duplicação" |
| "Excluir…" abrindo `AlertDialog` | Excluir direto do menu sem confirmação nem desfazer |
| Gatilho com contexto oculto em cada linha | Dez botões "Mais ações" com o mesmo nome |
| Anel de foco interno no item ativo | Item ativo só com troca de fundo |
| Menu aberto por clique | Flyout que abre no hover |

## Critérios de aceite

- [ ] Teclado completo conforme a tabela; Esc devolve o foco ao gatilho
- [ ] Item ativo visível nos dois temas e em alto contraste (anel)
- [ ] Leitor anuncia "menu", o número de itens e o item ativo
- [ ] Gatilho com ícone tem tooltip e nome com contexto
- [ ] Dentro de um Dialog, o menu abre acima dele e funciona
