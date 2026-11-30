# Topbar

> Lote: B · Status: rascunho · Itens NBR 17225: 5.4.1, 5.4.4, 5.7.13, 5.7.15, 5.7.16, 5.8.3, 5.9.1, 5.10.2, 5.10.4

Cabeçalho fixo da aplicação, dentro do `AppShell`. Renderiza o único `<header>` (região `banner`) da página.

## Anatomia (ordem fixa no DOM e na tela)

```
┌──────────────────────────────────────────────────────────────────────┐
│ [Menu]  Marca   [ busca ........................ ]      Ajuda  🔔  Conta │
└──────────────────────────────────────────────────────────────────────┘
  < lg    link p/ início   form role="search"            ← help → actions
```

| Slot | Obrigatório | Regra |
|---|---|---|
| Botão "Menu" | automático | Aparece < `lg` quando há Sidebar. Texto visível "Menu" + ícone; `aria-expanded`, `aria-controls` |
| `brand` | sim | Link para a página inicial. Logo com `alt` = nome do produto (o texto alternativo diz o destino: NBR 5.2.2) |
| `search` | não | `<form role="search">`. < `md`: vira um IconButton "Buscar" que abre o campo logo abaixo do cabeçalho |
| `help` | recomendado | Mecanismo de ajuda **sempre nesta posição** (NBR 5.7.16): link "Ajuda" ou IconButton com rótulo |
| `actions` | não | Notificações, menu da conta. No máximo 3 itens; o resto vai para o menu da conta |

Visual: `min-h-14` (56px), `bg-surface`, `border-b border-line-subtle`, `px-4`, itens com `gap-3`. Sem sombra (é plano; a borda separa).

**Não** coloque navegação principal na Topbar se houver Sidebar. São dois mecanismos de navegação competindo.

## Busca no mobile, sem perda de função (NBR 5.10.4)

- **≥ `md`:** o campo fica inline, `flex-1`, `max-w-md`.
- **< `md`:**
  - aparece o IconButton **"Buscar"** (`aria-expanded`);
  - ao abrir, o formulário aparece como faixa sob o cabeçalho e o foco vai para o campo;
  - **Esc** fecha e devolve o foco ao botão.
- No DOM, o formulário vem logo depois do botão que o controla. A ordem de foco é: botão, campo, ajuda, ações.

## Busca: requisitos do formulário

```tsx exemplo
<form role="search" action="/busca" className="w-full">
  <label htmlFor="busca-global" className="sr-only">Buscar no Faturamento</label>
  <Input id="busca-global" type="search" name="q" placeholder="Buscar faturas, clientes…" prefix={<Search />} />
</form>
```

O rótulo pode ser `sr-only` porque o propósito do campo é visualmente evidente (ícone de busca + placeholder + posição convencional) e ele tem nome acessível (NBR 5.9.1, 2ª proposição). Enter envia: não há busca automática que navegue enquanto a pessoa digita (NBR 5.8.10). Sugestões em tempo real são permitidas como lista abaixo do campo (`Combobox`, Lote D).

## Implementação de referência

```tsx
// topbar.tsx
import { useEffect, useId, useRef, useState, type ReactNode } from "react";
import { Menu, Search, X } from "lucide-react";
import { clsx } from "clsx";
import { Button, IconButton } from "./button";
import { useShell } from "./app-shell";

export interface TopbarProps {
  brand: ReactNode;
  search?: ReactNode;
  help?: ReactNode;
  actions?: ReactNode;
}

export function Topbar({ brand, search, help, actions }: TopbarProps) {
  const shell = useShell();
  const [searchOpen, setSearchOpen] = useState(false);
  const searchId = useId();
  const searchToggle = useRef<HTMLButtonElement>(null);
  const searchPanel = useRef<HTMLDivElement>(null);

  // Ao abrir no mobile, foco no campo
  useEffect(() => {
    if (searchOpen) searchPanel.current?.querySelector<HTMLInputElement>("input")?.focus();
  }, [searchOpen]);

  return (
    <header className="relative flex min-h-14 items-center gap-3 border-b border-line-subtle bg-surface px-4">
      {shell?.hasNav && (
        <Button
          variant="ghost"
          size="sm"
          className="lg:hidden"
          aria-expanded={shell.navOpen}
          aria-controls={shell.navId}
          onClick={() => shell.setNavOpen(!shell.navOpen)}
          iconStart={shell.navOpen ? <X /> : <Menu />}
        >
          Menu
        </Button>
      )}

      <div className="flex shrink-0 items-center">{brand}</div>

      {search && (
        <div className="ml-auto md:ml-0 md:max-w-md md:flex-1">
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
            onKeyDown={(e) => {
              if (e.key === "Escape" && searchOpen) { setSearchOpen(false); searchToggle.current?.focus(); }
            }}
            className={clsx(
              searchOpen ? "block" : "hidden",
              "absolute inset-x-0 top-full border-b border-line-subtle bg-surface p-4",
              "md:static md:block md:border-0 md:bg-transparent md:p-0",
            )}
          >
            {search}
          </div>
        </div>
      )}

      <div className={clsx("flex items-center gap-2", !search && "ml-auto", search && "md:ml-auto")}>
        {help}
        {actions}
      </div>
    </header>
  );
}
```

## Faça / Não faça

| ✅ Faça | ❌ Não faça |
|---|---|
| Botão "Menu" com texto | Ícone de hambúrguer sem rótulo visível |
| Ajuda sempre no mesmo lugar | Ajuda em posições diferentes por página, ou só num chatbot flutuante |
| Logo como link para o início, com `alt` do produto | Logo decorativo sem `alt`, ou `alt="logo"` |
| Busca com Enter para enviar | Busca que navega a cada tecla |
| Até 3 ações; o resto no menu da conta | Fileira de ícones sem rótulo |
| Fundo `bg-surface` plano com borda | Topbar com gradiente, blur ou sombra |

## Critérios de aceite

- [ ] Um único `banner` na página
- [ ] < `md`: "Buscar" abre o campo com foco nele; Esc fecha e devolve o foco
- [ ] < `lg`: "Menu" alterna a navegação; `aria-expanded` acompanha o estado
- [ ] Ordem de Tab igual à ordem visual em todos os breakpoints
- [ ] A 320px, todos os itens cabem ou estão alcançáveis, sem rolagem horizontal
