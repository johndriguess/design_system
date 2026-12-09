# AppShell, SkipLink, PageContainer

> Lote: B · Status: rascunho · Itens NBR 17225: 5.1.2, 5.1.3, 5.1.4, 5.4.1–5.4.5, 5.7.11, 5.7.12, 5.7.15, 5.7.16, 5.10.2, 5.10.4, 5.13.1, 5.13.6, 5.13.8

Esqueleto de toda página de aplicação. É ele que garante, uma vez só, os requisitos de **estrutura** da norma: regiões nativas, link para pular blocos, navegação e ajuda em posição consistente, foco nunca escondido pelo cabeçalho fixo e título de página.

## Anatomia

```
┌─────────────────────────────────────────────────────────────┐
│ [Pular para o conteúdo]  ← SkipLink: 1º focável, visível no foco │
├─────────────────────────────────────────────────────────────┤
│ <header> Topbar (sticky)                                      │  banner
├──────────────┬──────────────────────────────────────────────┤
│ <nav>        │ <main id="conteudo" tabindex="-1">            │  navigation · main
│ Sidebar      │   PageContainer                                │
│ (lg+: fixa;  │     PageHeader (h1)                            │
│  < lg: abre  │     conteúdo                                   │
│  pelo botão  │                                                │
│  "Menu")     │                                                │
├──────────────┴──────────────────────────────────────────────┤
│ <footer> (opcional)                                           │  contentinfo
└─────────────────────────────────────────────────────────────┘
```

| Região | Elemento | Regra |
|---|---|---|
| Skip link | `<a href="#conteudo">` | Primeiro elemento focável da página (NBR 5.7.12) |
| Cabeçalho | `<header>` (Topbar) | Único `header` de página (NBR 5.4.4). Sticky; sua altura alimenta `--sticky-top` |
| Navegação | `<nav aria-label="Navegação principal">` (Sidebar) | Nome único entre os `nav` (NBR 5.4.5) |
| Conteúdo | `<main id="conteudo" tabIndex={-1}>` | Único `main`. `tabIndex={-1}` para o skip link mover o foco de verdade (Safari) |
| Rodapé | `<footer>` | Opcional, único |

Ordem no DOM = ordem visual: skip link → header → nav → main → footer (NBR 5.10.2, 5.13.6).

## Comportamento

### Foco nunca escondido (NBR 5.1.2, 5.1.3)

O AppShell mede a Topbar com `ResizeObserver` e grava a altura em `--sticky-top` no `<html>`. O `base.css` usa isso em `scroll-padding-top`: ao navegar com Tab, o navegador rola o elemento focado para baixo do cabeçalho, nunca para trás dele.

### Navegação responsiva (NBR 5.10.4)

- **≥ `lg` (1024px):** a Sidebar fica sempre visível, sticky, com rolagem própria (`max-h-(--viewport-below-header)`). O AppShell a envolve numa **coluna** com `bg-surface` e `border-r` que vai até o rodapé, em qualquer altura de página: a navegação curta não deixa um degrau de canvas embaixo dela. Abaixo de `lg` a coluna é `display: contents` e não interfere no painel.
- **< `lg`:** a Sidebar fica oculta e o botão **"Menu"** da Topbar a abre como painel **fixo logo abaixo do cabeçalho** (`top-(--sticky-top)`), com altura máxima e rolagem própria. Assim ela aparece em qualquer posição de rolagem da página. É um padrão de divulgação (`aria-expanded` + `aria-controls`), não um modal.
- O painel fecha:
  - ao clicar num link;
  - ao trocar de rota;
  - com **Esc**, devolvendo o foco ao botão "Menu";
  - quando o foco sai dele (Tab para fora).
  
  Fechar quando o foco sai é obrigatório: como o painel fica por cima do conteúdo, um elemento focado atrás dele ficaria escondido (NBR 5.1.3).
- Não há perda de função a 320px: toda a navegação continua alcançável pelo botão.

### Mensagens de status e toasts (NBR 5.13.8)

O AppShell também envolve tudo com o `I18nProvider locale="pt-BR"` do React Aria: sem ele, os textos internos ("Nenhum resultado", anúncios do Combobox) e a comparação sem acento seguiriam o idioma do navegador.

O AppShell monta o `AnnouncerProvider` (região de status, [`status-region.md`](status-region.md)) e o `ToastProvider` ([`toast.md`](toast.md)) uma única vez. Qualquer componente dentro dele usa `useAnnounce()` e `useToast()`. Telas fora do AppShell (login, páginas públicas) montam os três por conta própria: `I18nProvider locale="pt-BR"`, `AnnouncerProvider` e `ToastProvider`.

### Título da página (NBR 5.13.1)

`useDocumentTitle("Faturas")` → `document.title = "Faturas — <Produto>"`. O `PageHeader` chama o hook automaticamente com o próprio título.

### Navegação em SPA

A troca de rota sem recarregar não é anunciada pelo leitor de tela. O produto passa a rota atual em `routeKey` (ex.: `pathname` do roteador). Quando ela muda (nunca no primeiro carregamento):

1. o painel de navegação mobile fecha;
2. o `document.title` é atualizado (pelo `PageHeader` da nova página);
3. o foco vai para o `h1` da nova página, que é anunciado.

A detecção é pela **mudança da rota**, não pela montagem do componente. Isso cobre `/faturas/1` → `/faturas/2` (mesmo componente) e não dispara em remontagens nem no duplo efeito do StrictMode. Uma página que move o foco por conta própria (ex.: para o primeiro erro) desliga com `<PageHeader focusOnNavigate={false}>`.

### Consistência entre páginas (NBR 5.7.15, 5.7.16)

Topbar, Sidebar e a posição do mecanismo de ajuda são os mesmos em todas as páginas do produto. Páginas **NUNCA** trocam a ordem dos itens de navegação nem movem o link de ajuda.

## SkipLink

- Texto: **"Pular para o conteúdo"**.
- Visualmente oculto até receber foco. No foco, aparece no canto superior esquerdo (`bg-inverse`, `z-(--z-skiplink)`).
- Páginas com blocos longos e repetidos podem ter links adicionais ("Pular para a navegação", "Pular para os filtros").

## PageContainer

Largura e respiro do conteúdo dentro do `main`:

| Variante | Classe | Uso |
|---|---|---|
| `page` (padrão) | `max-w-page` | Listas, dashboards |
| `form` | `max-w-form` | Formulários, configurações |
| `reading` | `max-w-reading` | Texto longo |
| `full` | sem limite | Tabelas largas, mapas, editores |

Padding: `px-4 py-6`, `lg:px-8 lg:py-8`.

## Implementação de referência

```tsx
// app-shell.tsx
import {
  createContext, useContext, useEffect, useId, useLayoutEffect, useRef, useState,
  type MutableRefObject, type ReactNode,
} from "react";
import { clsx } from "clsx";
import { I18nProvider } from "react-aria-components";
import { AnnouncerProvider } from "./announcer";
import { ToastProvider } from "./toast";

interface ShellContextValue {
  productName: string;
  hasNav: boolean;
  navOpen: boolean;
  setNavOpen: (open: boolean) => void;
  /** Fecha o painel e devolve o foco ao botão "Menu" (Esc). */
  closeNavAndRestoreFocus: () => void;
  navId: string;
  /** Preenchido pela Topbar: botão(ões) "Menu" que controlam o painel. */
  menuButtonsRef: MutableRefObject<Set<HTMLElement>>;
}

const ShellContext = createContext<ShellContextValue | null>(null);
export const useShell = () => useContext(ShellContext);

/** document.title = "Página — Produto" (NBR 5.13.1). */
export function useDocumentTitle(title: string) {
  const shell = useShell();
  useEffect(() => {
    document.title = shell ? `${title} — ${shell.productName}` : title;
  }, [title, shell?.productName]);
}

export function SkipLink({ href = "#conteudo", children = "Pular para o conteúdo" }: { href?: string; children?: ReactNode }) {
  return (
    <a
      href={href}
      className={clsx(
        "sr-only focus:not-sr-only focus:fixed focus:left-4 focus:top-4 focus:z-(--z-skiplink)",
        "focus:rounded-control focus:bg-inverse focus:px-4 focus:py-2 focus:text-sm focus:font-medium focus:text-fg-inverse",
      )}
    >
      {children}
    </a>
  );
}

export interface AppShellProps {
  productName: string;
  /** Rota atual (ex.: pathname). Ao mudar: fecha o menu mobile e foca o h1 da nova página. */
  routeKey?: string;
  topbar: ReactNode;
  sidebar?: ReactNode;
  footer?: ReactNode;
  children: ReactNode;
}

export function AppShell({ productName, routeKey, topbar, sidebar, footer, children }: AppShellProps) {
  const [navOpen, setNavOpen] = useState(false);
  const navId = useId();
  const headerRef = useRef<HTMLDivElement>(null);
  const menuButtonsRef = useRef<Set<HTMLElement>>(new Set());
  const lastRoute = useRef(routeKey);

  const closeNavAndRestoreFocus = () => {
    setNavOpen(false);
    // foca o botão "Menu" que estiver visível (há uma versão por breakpoint)
    for (const btn of menuButtonsRef.current) {
      if (btn.offsetParent !== null) { btn.focus(); break; }
    }
  };

  // Troca de rota: fecha o menu e foca o h1 da nova página (nunca no 1º carregamento)
  useEffect(() => {
    if (routeKey === lastRoute.current) return;
    lastRoute.current = routeKey;
    setNavOpen(false);
    const h1 = document.querySelector<HTMLElement>("#conteudo h1[tabindex='-1']:not([data-route-focus='off'])");
    h1?.focus();
  }, [routeKey]);

  // Altura real do cabeçalho → --sticky-top (scroll-padding e sidebar sticky)
  useLayoutEffect(() => {
    const el = headerRef.current;
    if (!el) return;
    const root = document.documentElement;
    const ro = new ResizeObserver(() => root.style.setProperty("--sticky-top", `${el.offsetHeight}px`));
    ro.observe(el);
    return () => { ro.disconnect(); root.style.removeProperty("--sticky-top"); };
  }, []);

  return (
    <ShellContext.Provider
      value={{ productName, hasNav: Boolean(sidebar), navOpen, setNavOpen, closeNavAndRestoreFocus, navId, menuButtonsRef }}
    >
      {/* Região de status e toasts: montadas uma vez, no fim do DOM (status-region.md, toast.md) */}
      {/* pt-BR fixo: o React Aria usaria o idioma do navegador nos textos e no filtro */}
      <I18nProvider locale="pt-BR">
      <AnnouncerProvider>
        <ToastProvider>
          <SkipLink />
          {/* pb-(--sticky-bottom): espaço para rolar o fim da página acima dos toasts (NBR 5.1.3) */}
          <div className="flex min-h-dvh flex-col bg-canvas pb-(--sticky-bottom)">
            <div ref={headerRef} className="sticky top-0 z-(--z-sticky)">{topbar}</div>
            <div className="flex flex-1 flex-col lg:flex-row">
              {/* ≥ lg: coluna da altura toda (fundo e borda); a Sidebar fica sticky dentro dela */}
              {sidebar && (
                <div className="contents lg:flex lg:shrink-0 lg:flex-col lg:border-r lg:border-line-subtle lg:bg-surface">
                  {sidebar}
                </div>
              )}
              <main id="conteudo" tabIndex={-1} className="min-w-0 flex-1">{children}</main>
            </div>
            {footer}
          </div>
        </ToastProvider>
      </AnnouncerProvider>
      </I18nProvider>
    </ShellContext.Provider>
  );
}

const containerWidth = {
  page: "max-w-page",
  form: "max-w-form",
  reading: "max-w-reading",
  full: "",
} as const;

export function PageContainer({ width = "page", children, className }: {
  width?: keyof typeof containerWidth; children: ReactNode; className?: string;
}) {
  return (
    <div className={clsx("mx-auto flex w-full flex-col gap-8 px-4 py-6 lg:px-8 lg:py-8", containerWidth[width], className)}>
      {children}
    </div>
  );
}

export function AppFooter({ children }: { children: ReactNode }) {
  return (
    <footer className="border-t border-line-subtle bg-surface px-4 py-6 text-sm text-fg-secondary lg:px-8">
      {children}
    </footer>
  );
}
```

## Uso

```tsx exemplo
<AppShell
  productName="Faturamento"
  routeKey={pathname /* do roteador: usePathname(), useLocation().pathname… */}
  topbar={<Topbar brand={<Brand />} search={<SearchForm />} help={<HelpLink />} actions={<AccountMenu />} />}
  sidebar={<Sidebar groups={navGroups} />}
>
  <PageContainer>
    <PageHeader title="Faturas" description="Emita, acompanhe e exporte faturas." actions={<CreateButton />} />
    <Section heading="Em aberto">…</Section>
  </PageContainer>
</AppShell>
```

## Faça / Não faça

| ✅ Faça | ❌ Não faça |
|---|---|
| Uma única instância de AppShell envolvendo todas as rotas | AppShell recriado por página (perde estado e foco) |
| `main` com `id="conteudo"` e `tabIndex={-1}` | Skip link apontando para um elemento que não recebe foco |
| Navegação e ajuda na mesma posição em todas as páginas | Página que esconde a sidebar ou move o link de ajuda |
| Painel de navegação no mobile aberto por botão com texto "Menu" | Navegação que some no mobile sem alternativa |
| Conteúdo de página sempre dentro de `main` | Banner, avisos ou conteúdo fora de qualquer região |

## Critérios de aceite

- [x] O primeiro Tab da página mostra "Pular para o conteúdo"; Enter move o foco para o `main`
- [ ] Exatamente um `banner`, um `main` e no máximo um `contentinfo`; `nav` com nomes únicos
- [ ] Tab em toda a página: nenhum elemento focado fica escondido sob a Topbar
- [x] A 320px: botão "Menu" abre e fecha a navegação; nenhuma rolagem horizontal
- [x] Troca de rota em SPA atualiza `document.title` e move o foco para o `h1`
