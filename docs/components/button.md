# Button, IconButton, ButtonLink

> Lote: A · Status: rascunho · Itens NBR 17225: 5.1.1, 5.2.2, 5.2.3, 5.7.1, 5.7.2, 5.7.6, 5.8.1–5.8.5, 5.8.7, 5.8.11, 5.8.15, 5.11.3, 5.11.4, 5.13.7, 5.13.8, 5.13.10

## Quando usar

| Componente | Use para | Elemento |
|---|---|---|
| `Button` | **Executar** uma ação (salvar, excluir, abrir dialog, enviar formulário) | `<button>` |
| `IconButton` | Ação recorrente e reconhecível, em espaço restrito (barra de ferramentas, linha de tabela, fechar) | `<button>` |
| `ButtonLink` | **Navegar** para outra página, com peso visual de botão (ex.: "Criar fatura" → `/faturas/nova`) | `<a href>` |

- **Não** use `Button` para navegar, nem `ButtonLink` para executar ação (NBR 5.7.2, 5.8.2).
- **Não** use `IconButton` para ações raras ou ambíguas: use `Button` com texto.
- Link dentro de texto corrido é `<a>` comum, não `ButtonLink`.

## Anatomia

```
┌─────────────────────────────────────┐
│  [ícone-inicial]  Rótulo  [ícone-final] │
└─────────────────────────────────────┘
        └── no loading: spinner centralizado sobre o conteúdo (conteúdo com opacity-0)
```

| Slot | Elemento | Obrigatório | Notas |
|---|---|---|---|
| raiz | `<button type>` / `<a href>` | sim | `type="button"` por padrão; `"submit"` só no envio de formulário |
| ícone-inicial | SVG `aria-hidden` | não | Reforça o rótulo; nunca substitui |
| rótulo | texto | sim (Button/ButtonLink) | Verbo no infinitivo + objeto: "Salvar alterações" |
| ícone-final | SVG `aria-hidden` | não | Só para direção/abertura: chevron de menu, seta, link externo |
| spinner | `Loader2` com `animate-spin` | no loading | Sobreposto; preserva a largura |

## Variantes

| Variante | Uso | Regra de quantidade |
|---|---|---|
| `primary` | A ação principal da região | **No máximo um por região** (página, dialog, card, barra de ações) |
| `secondary` | Ações alternativas ("Cancelar", "Exportar") | Livre |
| `ghost` | Ações terciárias, barras de ferramentas, ações em linha | Livre |
| `danger` | Ação destrutiva **dentro** da confirmação (`AlertDialog`) ou em zona de perigo dedicada | Um por região; sempre com verbo explícito ("Excluir projeto") |

Ordem num grupo de ações: **primária primeiro, à esquerda** (`Salvar` · `Cancelar`), em **todos** os contextos (fim de formulário, dialog, barra de ações). Uma convenção única deixa ordem visual, ordem de leitura e ordem de foco iguais (NBR 5.1.4, 5.10.2) e consistentes entre telas (NBR 5.8.5).

## Tamanhos

| Tamanho | Altura mínima | Padding horizontal | Fonte | Ícone |
|---|---|---|---|---|
| `sm` | `min-h-control-sm` (36px · 44px no touch) | `px-3` | `text-sm` | `size-4` |
| `md` (padrão) | `min-h-control-md` (40px · 44px no touch) | `px-4` | `text-sm` | `size-4` |
| `lg` | `min-h-control-lg` (44px) | `px-6` | `text-base` | `size-5` |

- **`min-h`, nunca `h`:** com espaçamento de texto aumentado ou zoom, o rótulo pode quebrar linha e o botão cresce em vez de cortar (NBR 5.12.x).
- `IconButton` é quadrado: `size-control-sm|md|lg`.

## Estados

| Estado | Visual | Técnico |
|---|---|---|
| Hover | primary → `accent-hover`; secondary/ghost → `bg-muted`; danger → `danger-hover` | Variante `enabled:not-aria-disabled:hover:` (não reage quando desabilitado) |
| Active | primary → `accent-active`; secondary → `border-line-strong` | Ação dispara no `click` (soltar), nunca em `pointerdown` (NBR 5.8.11) |
| Focus-visible | Outline global 2px. Em contêiner preenchido, o contêiner precisa de `data-surface="inverse"` | Não sobrescrever |
| Disabled | `opacity-50`, sem hover | `disabled` nativo. **PREFIRA** manter habilitado e validar ao acionar. Se desabilitar, o motivo fica em texto visível, ligado por `aria-describedby` |
| Loading | Spinner centralizado, rótulo com `opacity-0` (largura preservada; o nome acessível continua) | `aria-disabled="true"` (continua focável), clique ignorado. Com `loadingText` (ex.: "Salvando alterações…"), o início é anunciado na região de status ([`status-region.md`](status-region.md)). A conclusão é anunciada pelo produto (Toast ou `announce()`) |
| Pressed (só IconButton toggle) | `bg-accent-subtle` + `text-accent-fg` + borda `line-strong` | `aria-pressed`. O rótulo **não muda** com o estado |

## Teclado

| Tecla | Ação |
|---|---|
| Tab / Shift+Tab | Move o foco |
| Enter / Espaço | Aciona `Button`/`IconButton` (nativo) |
| Enter | Aciona `ButtonLink` (nativo de `<a>`; Espaço rola a página, comportamento esperado de link) |

## Acessibilidade

- **Nome acessível** (NBR 5.8.3, 5.13.10):
  - `Button`: o texto visível;
  - `IconButton`: prop `label` obrigatória → `aria-label`.
- **Texto visível no nome** (NBR 5.13.7): nunca use `aria-label` diferente do rótulo visível. Para dar contexto extra (ex.: "Excluir" em cada linha), use texto oculto **depois** do visível: `Excluir <span class="sr-only">pedido 1234</span>`.
- **Ícones** sempre `aria-hidden="true"` (NBR 5.2.3).
- **Tooltip do IconButton:** automático, com o mesmo texto do `label` ([`tooltip.md`](tooltip.md), modo `redundant`: o nome não é lido duas vezes). Nunca atributo `title`.
- **Gatilhos do React Aria** (DropdownMenu, Popover) usam o `Button` do React Aria com `buttonClasses()`/`iconButtonClasses()`: mesmo visual e estados.
- **Link externo / nova aba** (NBR 5.7.6, 5.7.8): `ButtonLink external` adiciona ícone e "(abre em nova aba)" oculto.
- **Contraste:**
  - `on-accent` sobre `accent`/`accent-hover`/`accent-active` ≥ 4.5:1;
  - borda `line-control` do secondary ≥ 3:1;
  - `ghost` sem borda é aceito porque o próprio rótulo identifica o controle;
  - `IconButton ghost` em barra de ferramentas deve estar num grupo visualmente delimitado.

## Implementação de referência

```tsx
// button.tsx
import { forwardRef, useEffect, useRef, type AnchorHTMLAttributes, type ButtonHTMLAttributes, type ReactNode } from "react";
import { ExternalLink, Loader2 } from "lucide-react";
import { clsx } from "clsx";
import { useAnnounce } from "./announcer";
import { Tooltip } from "./tooltip";

export type ButtonVariant = "primary" | "secondary" | "ghost" | "danger";
export type ButtonSize = "sm" | "md" | "lg";
type Variant = ButtonVariant;
type Size = ButtonSize;

const base =
  "relative inline-flex items-center justify-center gap-2 rounded-control border font-medium text-center " +
  "select-none transition-colors duration-(--duration-fast) ease-standard " +
  "disabled:opacity-50 aria-disabled:opacity-50";

// `enabled:` só existe em elementos de formulário; o ButtonLink usa `hover:` simples.
const variants: Record<Variant, { button: string; link: string }> = {
  primary: {
    button: "border-transparent bg-accent text-on-accent enabled:not-aria-disabled:hover:bg-accent-hover enabled:not-aria-disabled:active:bg-accent-active",
    link: "border-transparent bg-accent text-on-accent hover:bg-accent-hover active:bg-accent-active",
  },
  secondary: {
    button: "border-line-control bg-surface text-fg enabled:not-aria-disabled:hover:bg-muted enabled:not-aria-disabled:active:border-line-strong",
    link: "border-line-control bg-surface text-fg hover:bg-muted active:border-line-strong",
  },
  ghost: {
    button: "border-transparent bg-transparent text-fg enabled:not-aria-disabled:hover:bg-muted",
    link: "border-transparent bg-transparent text-fg hover:bg-muted",
  },
  danger: {
    button: "border-transparent bg-danger text-on-danger enabled:not-aria-disabled:hover:bg-danger-hover",
    link: "border-transparent bg-danger text-on-danger hover:bg-danger-hover",
  },
};

const sizes: Record<Size, string> = {
  sm: "min-h-control-sm px-3 py-1 text-sm [&_svg]:size-4",
  md: "min-h-control-md px-4 py-1 text-sm [&_svg]:size-4",
  lg: "min-h-control-lg px-6 py-2 text-base [&_svg]:size-5",
};

const iconSizes: Record<Size, string> = {
  sm: "size-control-sm [&_svg]:size-4",
  md: "size-control-md [&_svg]:size-4",
  lg: "size-control-lg [&_svg]:size-5",
};

/**
 * Classes do Button para gatilhos de componentes do React Aria (menu, popover),
 * que exigem o Button deles. Mesmo visual, mesmos estados.
 */
export const buttonClasses = (variant: Variant = "secondary", size: Size = "md") =>
  clsx(base, variants[variant].button, sizes[size]);

export const iconButtonClasses = (variant: Exclude<Variant, "primary"> = "ghost", size: Size = "md") =>
  clsx(base, variants[variant].button, iconSizes[size]);

/* ------------------------------------------------------------------ Button */

export interface ButtonProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: Variant;
  size?: Size;
  loading?: boolean;
  /** Anunciado quando `loading` passa a true: "Salvando alterações…". */
  loadingText?: string;
  iconStart?: ReactNode;
  iconEnd?: ReactNode;
  fullWidth?: boolean;
}

export const Button = forwardRef<HTMLButtonElement, ButtonProps>(function Button(
  { variant = "secondary", size = "md", type = "button", loading = false, loadingText, iconStart, iconEnd,
    fullWidth, className, children, onClick, ...props },
  ref,
) {
  const announce = useAnnounce();
  const wasLoading = useRef(loading);
  useEffect(() => {
    if (loading && !wasLoading.current && loadingText) announce(loadingText);
    wasLoading.current = loading;
  }, [loading, loadingText, announce]);

  return (
    <button
      ref={ref}
      type={type}
      aria-disabled={loading || undefined}
      onClick={(e) => {
        if (loading) { e.preventDefault(); return; } // evita duplo envio, inclusive type="submit"
        onClick?.(e);
      }}
      className={clsx(base, variants[variant].button, sizes[size], fullWidth && "w-full", className)}
      {...props}
    >
      <span className={clsx("inline-flex items-center gap-2", loading && "opacity-0")}>
        {iconStart && <span aria-hidden="true" className="inline-flex shrink-0">{iconStart}</span>}
        {children}
        {iconEnd && <span aria-hidden="true" className="inline-flex shrink-0">{iconEnd}</span>}
      </span>
      {loading && (
        <span aria-hidden="true" className="absolute inset-0 flex items-center justify-center">
          <Loader2 className="animate-spin" />
        </span>
      )}
    </button>
  );
});

/* -------------------------------------------------------------- IconButton */

export interface IconButtonProps extends Omit<ButtonHTMLAttributes<HTMLButtonElement>, "aria-label" | "children"> {
  /** Nome acessível e texto do tooltip. Obrigatório. */
  label: string;
  icon: ReactNode;
  variant?: Exclude<Variant, "primary">;
  size?: Size;
  /** Torna o botão um toggle (aria-pressed). O label não muda com o estado. */
  pressed?: boolean;
}

export const IconButton = forwardRef<HTMLButtonElement, IconButtonProps>(function IconButton(
  { label, icon, variant = "ghost", size = "md", pressed, type = "button", className, ...props },
  ref,
) {
  // Tooltip com o mesmo texto do label (redundant: o nome não é lido duas vezes)
  return (
    <Tooltip content={label} redundant>
    <button
      ref={ref}
      type={type}
      aria-label={label}
      aria-pressed={pressed}
      className={clsx(
        base, variants[variant].button, iconSizes[size],
        "aria-pressed:border-line-strong aria-pressed:bg-accent-subtle aria-pressed:text-accent-fg",
        className,
      )}
      {...props}
    >
      <span aria-hidden="true" className="inline-flex">{icon}</span>
    </button>
    </Tooltip>
  );
});

/* -------------------------------------------------------------- ButtonLink */

export interface ButtonLinkProps extends AnchorHTMLAttributes<HTMLAnchorElement> {
  href: string;
  variant?: Variant;
  size?: Size;
  iconStart?: ReactNode;
  /** Abre em nova aba e avisa visual e textualmente (NBR 5.7.6). */
  external?: boolean;
}

export const ButtonLink = forwardRef<HTMLAnchorElement, ButtonLinkProps>(function ButtonLink(
  { variant = "secondary", size = "md", iconStart, external, className, children, ...props },
  ref,
) {
  return (
    <a
      ref={ref}
      {...(external && { target: "_blank", rel: "noopener noreferrer" })}
      className={clsx(base, variants[variant].link, sizes[size], className)}
      {...props}
    >
      {iconStart && <span aria-hidden="true" className="inline-flex shrink-0">{iconStart}</span>}
      {children}
      {external && (
        <>
          <ExternalLink aria-hidden="true" />
          <span className="sr-only">(abre em nova aba)</span>
        </>
      )}
    </a>
  );
});
```

## Faça / Não faça

| ✅ Faça | ❌ Não faça |
|---|---|
| "Salvar alterações", "Criar fatura", "Excluir projeto" | "OK", "Enviar", "Sim", "Clique aqui" |
| Um `primary` por região | Dois `primary` lado a lado |
| `type="submit"` só no botão de envio do formulário | Deixar o `type` padrão do HTML (submit) em botões comuns |
| Manter habilitado e mostrar o erro ao acionar | Desabilitar "Salvar" até o formulário ficar válido |
| `IconButton label="Fechar"` + ícone X | Ícone sem `label`, ou `title="Fechar"` |
| `ButtonLink` para ir a outra página | `<Button onClick={() => navigate(...)}>` |
| Spinner sobre o conteúdo, mesma largura | Trocar o rótulo por "Carregando..." e o botão mudar de tamanho |
| Raio `rounded-control` | `rounded-full`, sombra, gradiente, ícone decorativo |

## Critérios de aceite

- [ ] Todas as variantes × tamanhos × estados renderizam com os tokens corretos, nos dois temas
- [ ] Hover não altera botão `disabled` nem `aria-disabled`
- [ ] Loading: largura idêntica, foco mantido, clique repetido ignorado, nome acessível preservado
- [ ] `loadingText` é anunciado uma vez quando o loading começa
- [ ] Rótulo longo quebra linha a 320px sem cortar; botão cresce na altura
- [ ] `IconButton` sem `label` não compila (TypeScript)
- [ ] `ButtonLink external` anuncia "(abre em nova aba)"
- [ ] Foco visível em `bg-canvas`, `bg-surface` e dentro de `data-surface="inverse"`
- [ ] Em `pointer: coarse`, altura ≥ 44px
