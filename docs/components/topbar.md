# Topbar

> Lote: B · Status: rascunho · Itens NBR 17225: 5.1.3, 5.4.1, 5.4.4, 5.7.13, 5.7.15, 5.7.16, 5.8.3, 5.9.1, 5.10.2, 5.10.4

Cabeçalho fixo da aplicação, dentro do `AppShell`. Renderiza o único `<header>` (região `banner`) da página.

## Anatomia (ordem fixa no DOM e na tela)

```
≥ sm  ┌──────────────────────────────────────────────────────────────────┐
      │ [≡ Menu]  Marca   [ busca .................... ]   Ajuda  🔔  Conta │
      └──────────────────────────────────────────────────────────────────┘
< sm  ┌──────────────────────────────┐
      │ [≡]  ◆      [🔍]  [?]  [Conta] │   símbolo da marca · ícones com rótulo
      └──────────────────────────────┘
```

| Slot | Obrigatório | Regra |
|---|---|---|
| Botão "Menu" | automático | Aparece < `lg` quando há Sidebar. **≥ `sm`:** texto "Menu" + ícone. **< `sm`:** IconButton com `label="Menu"`. Sempre com `aria-expanded` e `aria-controls` |
| `brand` | sim | Link para a página inicial. Logo com `alt` = nome do produto (o texto alternativo diz o destino: NBR 5.2.2) |
| `brandCompact` | recomendado | Versão < `sm` (símbolo, ~32px). Mesmo link, mesmo `alt`. Sem ele, usa `brand` |
| `search` | não | `<form role="search">`. < `md`: vira um IconButton "Buscar" que abre o campo logo abaixo do cabeçalho |
| `help` | recomendado | Mecanismo de ajuda **sempre nesta posição relativa** (NBR 5.7.16), em todos os breakpoints. Link "Ajuda" ou IconButton com rótulo |
| `actions` | não | Ações ≥ `sm` (notificações, conta). No máximo 3 |
| `actionsCompact` | quando há mais de uma ação | Ação única < `sm`, normalmente o menu da conta, que **absorve** as demais (notificações vira item do menu) |

Visual: `min-h-14` (56px), `bg-surface`, `border-b border-line-subtle`, `px-4`. Espaço entre itens `gap-2` (`sm:gap-3`). Sem sombra: é plano, a borda separa.

**Não** coloque navegação principal na Topbar se houver Sidebar. São dois mecanismos de navegação competindo.

## Cabe em 320px com toque (NBR 5.10.4)

Com ponteiro grosso, todo controle tem 44px. A 320px sobram 288px (descontando `px-4`):

| < `sm` | Largura |
|---|---|
| Menu (IconButton) | 44 |
| Marca compacta | ~32 |
| Buscar (IconButton) | 44 |
| Ajuda (IconButton) | 44 |
| Ação compacta (Conta) | 44 |
| 4 espaços de 8px | 32 |
| **Total** | **~240 ≤ 288** ✅ |

Por isso, < `sm`:
- o texto "Menu" vira só ícone, com rótulo acessível e tooltip;
- a marca vira símbolo;
- as ações se reduzem a uma.

A **ordem relativa** (menu → marca → busca → ajuda → ações) é a mesma em todos os tamanhos.

## Busca no mobile, sem perda de função

- **≥ `md`:** o campo fica inline, `flex-1`, `max-w-96`.
- **< `md`:**
  - aparece o IconButton **"Buscar"** (`aria-expanded`);
  - ao abrir, o formulário aparece como faixa sob o cabeçalho e o foco vai para o campo;
  - a faixa fecha com **Esc** (o foco volta ao botão) e quando o foco sai dela, pelo mesmo motivo do menu: ela cobre o conteúdo (NBR 5.1.3).
- No DOM, o formulário vem logo depois do botão que o controla. A ordem de foco é: botão, campo, ajuda, ações.

## Busca: requisitos do formulário

```tsx exemplo
<form role="search" action="/busca" className="w-full">
  <label htmlFor="busca-global" className="sr-only">Buscar no Faturamento</label>
  <Input id="busca-global" type="search" name="q" placeholder="Buscar faturas, clientes…" prefix={<Search />} />
</form>
```

O rótulo pode ser `sr-only` porque o propósito do campo é visualmente evidente (ícone de busca + placeholder + posição convencional) e ele tem nome acessível (NBR 5.9.1, 2ª proposição). Enter envia: não há busca automática que navegue enquanto a pessoa digita (NBR 5.8.10). Sugestões em tempo real são permitidas como lista abaixo do campo ([`combobox.md`](combobox.md)).

## Implementação de referência

```tsx
// topbar.tsx
import { useEffect, useId, useRef, useState, type FocusEvent, type ReactNode } from "react";
import { Menu, Search, X } from "lucide-react";
import { clsx } from "clsx";
import { Button, IconButton } from "./button";
import { useShell } from "./app-shell";

export interface TopbarProps {
  brand: ReactNode;
  brandCompact?: ReactNode;
  search?: ReactNode;
  help?: ReactNode;
  actions?: ReactNode;
  actionsCompact?: ReactNode;
}

export function Topbar({ brand, brandCompact, search, help, actions, actionsCompact }: TopbarProps) {
  const shell = useShell();
  const [searchOpen, setSearchOpen] = useState(false);
  const searchId = useId();
  const searchToggle = useRef<HTMLButtonElement>(null);
  const searchPanel = useRef<HTMLDivElement>(null);

  // Registra os botões "Menu" (há um por breakpoint) para o AppShell devolver o foco no Esc
  const registerMenuButton = (el: HTMLButtonElement | null) => {
    if (el) shell?.menuButtonsRef.current.add(el);
  };

  // Ao abrir no mobile, foco no campo
  useEffect(() => {
    if (searchOpen) searchPanel.current?.querySelector<HTMLInputElement>("input")?.focus();
  }, [searchOpen]);

  const closeSearchOnBlur = (e: FocusEvent<HTMLDivElement>) => {
    const next = e.relatedTarget as Node | null;
    if (searchOpen && next && !e.currentTarget.contains(next) && next !== searchToggle.current) setSearchOpen(false);
  };

  const menuProps = shell?.hasNav
    ? {
        "aria-expanded": shell.navOpen,
        "aria-controls": shell.navId,
        onClick: () => shell.setNavOpen(!shell.navOpen),
      }
    : null;

  return (
    <header className="relative flex min-h-14 items-center gap-2 border-b border-line-subtle bg-surface px-4 sm:gap-3">
      {menuProps && (
        <>
          <IconButton
            ref={registerMenuButton}
            className="sm:hidden"
            label="Menu"
            icon={shell?.navOpen ? <X /> : <Menu />}
            {...menuProps}
          />
          {/* wrapper: `hidden` no próprio Button disputaria com o `inline-flex` da base */}
          <span className="hidden sm:inline-flex lg:hidden">
            <Button
              ref={registerMenuButton}
              variant="ghost"
              size="sm"
              iconStart={shell?.navOpen ? <X /> : <Menu />}
              {...menuProps}
            >
              Menu
            </Button>
          </span>
        </>
      )}

      <div className="hidden shrink-0 items-center sm:flex">{brand}</div>
      <div className="flex shrink-0 items-center sm:hidden">{brandCompact ?? brand}</div>

      {search && (
        <div className="ml-auto md:ml-0 md:max-w-96 md:flex-1">
          <IconButton
            ref={searchToggle}
            className="md:hidden"
            label="Buscar"
            icon={<Search />}
            aria-expanded={searchOpen}
            aria-controls={searchId}
            onClick={() => setSearchOpen((v) => !v)}
          />
          <div
            ref={searchPanel}
            id={searchId}
            onBlur={closeSearchOnBlur}
            onKeyDown={(e) => {
              if (e.key === "Escape" && searchOpen) { setSearchOpen(false); searchToggle.current?.focus(); }
            }}
            className={clsx(
              searchOpen ? "block" : "hidden",
              "absolute inset-x-0 top-full border-b border-line-floating bg-surface p-4 shadow-raised",
              "md:static md:block md:border-0 md:bg-transparent md:p-0 md:shadow-none",
            )}
          >
            {search}
          </div>
        </div>
      )}

      <div className={clsx("flex items-center gap-2", !search && "ml-auto", search && "md:ml-auto")}>
        {help}
        <div className="hidden items-center gap-2 sm:flex">{actions}</div>
        <div className="flex items-center sm:hidden">{actionsCompact ?? actions}</div>
      </div>
    </header>
  );
}
```

> As versões por breakpoint (`brand`/`brandCompact`, `actions`/`actionsCompact`, os dois botões "Menu") usam `display: none` na versão inativa. Isso remove a inativa da árvore de acessibilidade e da ordem de Tab, então nunca há duplicidade para leitor de tela.

## Faça / Não faça

| ✅ Faça | ❌ Não faça |
|---|---|
| "Menu" com texto quando há espaço; ícone com rótulo e tooltip abaixo de `sm` | Ícone de hambúrguer sem nome acessível |
| Ajuda sempre na mesma posição relativa | Ajuda em posições diferentes por página, ou só num chatbot flutuante |
| Logo como link para o início, com `alt` do produto | Logo decorativo sem `alt`, ou `alt="logo"` |
| Busca com Enter para enviar | Busca que navega a cada tecla |
| Uma ação no mobile (conta), absorvendo as outras | Cinco ícones espremidos a 320px |
| Fundo `bg-surface` plano com borda | Topbar com gradiente, blur ou sombra |

## Critérios de aceite

- [ ] Um único `banner` na página
- [ ] A 320px com `pointer: coarse`: todos os itens cabem, nenhuma rolagem horizontal
- [ ] < `md`: "Buscar" abre o campo com foco nele; Esc e Tab para fora fecham
- [ ] < `lg`: "Menu" alterna a navegação; `aria-expanded` acompanha; Esc no painel devolve o foco ao botão visível
- [ ] Ordem de Tab igual à ordem visual em todos os breakpoints; sem itens duplicados para o leitor de tela
