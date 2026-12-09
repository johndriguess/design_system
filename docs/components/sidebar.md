# Sidebar

> Lote: B (modo recolhido: Lote D) · Status: rascunho · Itens NBR 17225: 5.1.7, 5.4.5, 5.5.1, 5.7.1, 5.7.14, 5.7.15, 5.8.9, 5.11.1, 5.11.4, 5.13.12

Navegação principal da aplicação: `<nav aria-label="Navegação principal">` com listas de links. Vive dentro do `AppShell`, que controla a abertura no mobile.

## Anatomia

```
┌────────────────────────┐
│ Financeiro             │ ← rótulo de grupo: <p id>, text-xs font-medium text-fg-secondary
│ ▌ Faturas              │ ← item atual: barra 4px + fundo accent-subtle + aria-current="page"
│   Recebimentos         │
│   Relatórios        ▾  │ ← item com subitens: <button aria-expanded>
│     Mensal             │
│     Anual              │
│                        │
│ Configurações          │
│   Equipe               │
└────────────────────────┘
```

| Slot | Elemento | Regra |
|---|---|---|
| raiz | `<nav aria-label>` | Nome padrão "Navegação principal". Único entre os `nav` da página (NBR 5.4.5) |
| grupo | `<p id>` + `<ul role="list" aria-labelledby>` | Rótulo de grupo **não** é heading: a sidebar vem antes do `h1` no DOM, e um heading ali quebraria a hierarquia |
| item | `<a href>` | Link real (NBR 5.7.1). `aria-current="page"` no item da página atual (NBR 5.7.14) |
| item com subitens | `<button aria-expanded aria-controls>` + `<ul>` | Abre por clique/Enter/Espaço, **nunca por hover** (NBR 5.8.9). Abre sozinho se contém a página atual |
| ícone | SVG `aria-hidden` | Opcional. **Exceção à regra de ícones (§8.1):** a navegação principal pode usar ícones, mas em **todos** os itens de primeiro nível ou em **nenhum** |

Itens: `min-h-control-md px-3 rounded-control text-sm`, ícone `size-4`, `gap-3`. Grupos separados por `gap-6`. Largura `lg:w-64`. Fundo `bg-surface`. A borda direita e o fundo até o rodapé vêm da coluna do AppShell (`app-shell.md`).

## Estados do item

| Estado | Visual | Contraste |
|---|---|---|
| Padrão | `text-fg-secondary` | ≥ 4.5:1 |
| Hover | `bg-muted text-fg` | Feedback, isento |
| Atual | `bg-accent-subtle text-accent-fg font-medium` **+ barra de 4px** `border-accent` à esquerda | A **barra** é o indicador não cromático (forma), com ≥ 3:1 contra o fundo. O peso sozinho não conta (§3.3) |
| Foco | Outline global | — |

A barra é feita com **borda** (`before:border-l-4`), não com fundo: no modo de alto contraste do Windows, fundos são removidos e bordas permanecem visíveis. Esta barra é um indicador de estado de navegação, e não se confunde com o anti-padrão #10 (borda lateral decorativa em card).

## Mobile

< `lg`, o AppShell esconde a Sidebar e o botão "Menu" da Topbar a mostra como painel **fixo sob o cabeçalho** (`top-(--sticky-top)`), com largura total, altura máxima até o fim da tela e rolagem própria. Ele aparece em qualquer posição de rolagem da página.

É um padrão de divulgação, não um modal: não prende o foco nem bloqueia a página. Fecha ao clicar num link, ao trocar de rota, com **Esc** (o foco volta ao botão "Menu") e quando o foco sai do painel. Esse último é obrigatório, porque o painel cobre o conteúdo e esconderia o elemento focado (NBR 5.1.3).

## Modo recolhido (somente ícones, ≥ `lg`)

Para telas de trabalho que precisam de largura (tabelas, editores). Só vale a partir de `lg`; abaixo disso o painel mobile mostra sempre os rótulos.

| Regra | Como |
|---|---|
| Pré-requisito | **Todos** os itens de primeiro nível têm ícone (§8.1). Sem ícones, não ofereça o modo recolhido |
| Largura | `lg:w-16` (64px) |
| Rótulo dos itens | Continua no DOM como `lg:sr-only`: é o nome acessível do link |
| Rótulo visível | `Tooltip` com o mesmo texto, à direita (`placement="end"`, `redundant`), no hover e no foco (NBR 5.1.7) |
| Rótulos de grupo | `lg:sr-only` (os grupos continuam nomeados para o leitor) |
| Item com subitens | Ao ser acionado, **expande a sidebar** e abre o submenu. Não há flyout |
| Item atual | Mesma barra + fundo do modo normal |
| Alternar | No rodapé da sidebar, só ≥ `lg`: expandida → `Button ghost sm` "Recolher"; recolhida → `IconButton label="Expandir navegação"` |

- O modo só vale com `onCollapsedChange` presente e a partir de `lg` (detectado com `matchMedia`). Abaixo disso, ou sem o handler, a sidebar ignora `collapsed`.
- O estado é **controlado pelo produto** (`collapsed` + `onCollapsedChange`), que pode guardá-lo em `localStorage` (é uma preferência pessoal).
- O botão de alternar muda de rótulo conforme a ação ("Recolher" / "Expandir navegação"), sem `aria-pressed`: é um botão de ação, não um toggle de estado.
- Sem animação de largura: a troca é imediata (§7, movimento só para explicar mudança).
- No painel mobile (< `lg`) os tooltips continuam existindo, mas não há hover em toque e o rótulo está visível.

## Integração com o roteador

A prop `renderLink` recebe as props prontas (`href`, `className`, `aria-current`, `onClick`, `children`) e devolve o componente de link do framework (ex.: `next/link`, `react-router` `Link`). O padrão é `<a>`.

## Implementação de referência

```tsx
// sidebar.tsx
import { useEffect, useId, useState, type MouseEventHandler, type ReactElement, type ReactNode } from "react";
import { ChevronDown, PanelLeftClose, PanelLeftOpen } from "lucide-react";
import { clsx } from "clsx";
import { useShell } from "./app-shell";
import { Button, IconButton } from "./button";
import { Tooltip } from "./tooltip";

export interface NavItem {
  label: string;
  href?: string;
  icon?: ReactNode;
  current?: boolean;
  children?: NavItem[];
}

export interface NavGroup {
  label?: string;
  items: NavItem[];
}

export interface LinkRenderProps {
  href: string;
  className: string;
  "aria-current"?: "page";
  onClick?: MouseEventHandler<HTMLAnchorElement>;
  children: ReactNode;
}

const defaultRenderLink = (p: LinkRenderProps) => <a {...p} />;

const itemBase =
  "relative flex min-h-control-md w-full items-center gap-3 rounded-control px-3 py-2 text-left text-sm " +
  "transition-colors duration-(--duration-fast) ease-standard [&_svg]:size-4 [&_svg]:shrink-0";

// Estados mutuamente exclusivos (nunca as duas listas juntas)
const itemIdle = "text-fg-secondary hover:bg-muted hover:text-fg";
const itemCurrent =
  "bg-accent-subtle font-medium text-accent-fg " +
  "before:absolute before:inset-y-2 before:left-0 before:border-l-4 before:border-accent before:rounded-full";

/** true a partir de lg (1024px). O modo recolhido só existe nessa faixa. */
function useIsDesktop() {
  const [matches, setMatches] = useState(false);
  useEffect(() => {
    const q = window.matchMedia("(min-width: 64rem)");
    const update = () => setMatches(q.matches);
    update();
    q.addEventListener("change", update);
    return () => q.removeEventListener("change", update);
  }, []);
  return matches;
}

const hasCurrent = (item: NavItem): boolean => Boolean(item.current || item.children?.some(hasCurrent));

export interface SidebarProps {
  groups: NavGroup[];
  label?: string;
  footer?: ReactNode;
  renderLink?: (props: LinkRenderProps) => ReactNode;
  /** Modo recolhido (≥ lg). Exige ícone em todos os itens de primeiro nível. */
  collapsed?: boolean;
  /** Presente = mostra o botão Recolher/Expandir (≥ lg). */
  onCollapsedChange?: (collapsed: boolean) => void;
}

export function Sidebar({
  groups, label = "Navegação principal", footer, renderLink = defaultRenderLink, collapsed: collapsedProp = false, onCollapsedChange,
}: SidebarProps) {
  // Recolhida só ≥ lg e só quando o produto controla o estado (senão o item pai não teria como expandir)
  const isDesktop = useIsDesktop();
  const collapsed = collapsedProp && isDesktop && Boolean(onCollapsedChange);
  const shell = useShell();
  const groupId = useId();
  const close = () => shell?.setNavOpen(false);

  return (
    <nav
      id={shell?.navId}
      aria-label={label}
      onKeyDown={(e) => {
        // < lg: Esc fecha o painel e devolve o foco ao botão "Menu"
        if (e.key === "Escape" && shell?.navOpen) shell.closeNavAndRestoreFocus();
      }}
      onBlur={(e) => {
        // < lg: foco saiu do painel (e não foi para o botão "Menu") → fecha (NBR 5.1.3)
        const next = e.relatedTarget as HTMLElement | null;
        if (!shell?.navOpen || !next) return;
        if (e.currentTarget.contains(next) || shell.menuButtonsRef.current.has(next)) return;
        shell.setNavOpen(false);
      }}
      className={clsx(
        shell && !shell.navOpen ? "hidden" : "flex",
        "flex-col gap-6 bg-surface p-3",
        // < lg: painel fixo sob o cabeçalho, visível em qualquer posição de rolagem
        "fixed inset-x-0 top-(--sticky-top) z-(--z-drawer) max-h-(--viewport-below-header) overflow-y-auto",
        "border-b border-line-floating shadow-overlay",
        // ≥ lg: coluna lateral fixa
        "lg:sticky lg:z-auto lg:flex lg:shrink-0 lg:self-start lg:border-b-0 lg:shadow-none",
        collapsed ? "lg:w-16" : "lg:w-64",
      )}
    >
      {groups.map((group, gi) => {
        const labelId = group.label ? `${groupId}-${gi}` : undefined;
        return (
          <div key={gi} className="flex flex-col gap-1">
            {group.label && (
              <p id={labelId} className={clsx("px-3 text-xs font-medium text-fg-secondary", collapsed && "lg:sr-only")}>{group.label}</p>
            )}
            <ul role="list" aria-labelledby={labelId} className="flex flex-col gap-1">
              {group.items.map((item) => (
                <NavEntry
                  key={item.label} item={item} renderLink={renderLink} onNavigate={close}
                  collapsed={collapsed} onExpand={() => onCollapsedChange?.(false)}
                />
              ))}
            </ul>
          </div>
        );
      })}
      {footer && <div className={clsx("mt-auto border-t border-line-subtle pt-3", collapsed && "lg:hidden")}>{footer}</div>}
      {onCollapsedChange && (
        <div className={clsx("hidden border-t border-line-subtle pt-3 lg:flex", !footer && "mt-auto")}>
          {collapsed ? (
            <IconButton label="Expandir navegação" icon={<PanelLeftOpen />} onClick={() => onCollapsedChange(false)} />
          ) : (
            <Button variant="ghost" size="sm" iconStart={<PanelLeftClose />} onClick={() => onCollapsedChange(true)}>
              Recolher
            </Button>
          )}
        </div>
      )}
    </nav>
  );
}

function NavEntry({ item, renderLink, onNavigate, depth = 0, collapsed = false, onExpand }: {
  item: NavItem; renderLink: (p: LinkRenderProps) => ReactNode; onNavigate: () => void; depth?: number;
  collapsed?: boolean; onExpand?: () => void;
}) {
  // rótulo continua no DOM (nome acessível); no modo recolhido fica só para o leitor e no tooltip
  const labelClass = collapsed && depth === 0 ? "lg:sr-only" : undefined;
  const withTooltip = (el: ReactNode) =>
    collapsed && depth === 0 ? <Tooltip content={item.label} placement="end" redundant>{el as ReactElement}</Tooltip> : el;
  const [open, setOpen] = useState(hasCurrent(item));
  const subId = useId();
  const indent = depth > 0 ? "pl-12" : ""; // 48px: alinha após o ícone (12 + 16 + 12 = 40) com folga

  if (item.children?.length) {
    return (
      <li>
        {withTooltip(
          <button
            type="button"
            aria-expanded={open && !collapsed}
            aria-controls={subId}
            onClick={() => {
              // recolhida: expande a sidebar e abre o submenu (sem flyout)
              if (collapsed) { onExpand?.(); setOpen(true); } else setOpen((v) => !v);
            }}
            className={clsx(itemBase, itemIdle, indent)}
          >
            {item.icon && <span aria-hidden="true" className="inline-flex">{item.icon}</span>}
            <span className={clsx("flex-1", labelClass)}>{item.label}</span>
            <ChevronDown
              aria-hidden="true"
              className={clsx("transition-transform duration-(--duration-fast)", open && "rotate-180", collapsed && "lg:hidden")}
            />
          </button>,
        )}
        <ul role="list" id={subId} hidden={!open || collapsed} className="mt-1 flex flex-col gap-1">
          {item.children.map((child) => (
            <NavEntry key={child.label} item={child} renderLink={renderLink} onNavigate={onNavigate} depth={depth + 1} />
          ))}
        </ul>
      </li>
    );
  }

  return (
    <li>
      {withTooltip(renderLink({
        href: item.href ?? "#",
        className: clsx(itemBase, indent, item.current ? itemCurrent : itemIdle),
        "aria-current": item.current ? "page" : undefined,
        onClick: onNavigate,
        children: (
          <>
            {item.icon && <span aria-hidden="true" className="inline-flex">{item.icon}</span>}
            <span className={labelClass}>{item.label}</span>
          </>
        ),
      }))}
    </li>
  );
}
```

## Faça / Não faça

| ✅ Faça | ❌ Não faça |
|---|---|
| Rótulos curtos e específicos do domínio ("Faturas", "Recebimentos") | Rótulos genéricos ("Gestão", "Central", "Hub") |
| Ícones em todos os itens de primeiro nível ou em nenhum | Ícones em alguns itens só para "enfeitar" |
| Item atual com barra + fundo + `aria-current` | Item atual só com cor ou só com negrito |
| Subitens abertos por clique | Submenus que abrem no hover (flyout) |
| No máximo 2 níveis | Árvores de 3+ níveis na sidebar: reorganize a informação |
| Badge de contagem com texto ("3 pendentes" via `sr-only`) | Bolinha colorida sem texto |

## Critérios de aceite

- [ ] `nav` com nome único; listas com `role="list"`
- [ ] Item atual anunciado como "página atual" e visível sem cor (barra), inclusive em alto contraste
- [ ] Subgrupo com o item atual começa aberto; os demais fechados
- [ ] < `lg`: link clicado fecha o painel
- [ ] Sidebar rola sozinha quando é mais alta que a tela (≥ `lg`), sem cobrir o conteúdo
- [ ] Recolhida: cada item mostra o rótulo em tooltip no hover e no foco; o leitor lê o rótulo uma vez
- [ ] Recolhida: item com subitens expande a sidebar e abre o submenu
