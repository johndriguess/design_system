# Carregamento: Spinner, Skeleton, Loadable, `useDelayedFlag`

> Lote: C · Status: rascunho · Itens NBR 17225: 5.8.15, 5.13.8, 5.15.1, 5.15.2, 5.11.1

Três peças para o padrão de carregamento de §12:

| Espera | O que mostrar |
|---|---|
| < 300ms | **Nada.** Um indicador que pisca por um instante é ruído |
| 300ms a 2s | `Skeleton` estático (conteúdo com forma conhecida) ou `Spinner` local com texto |
| > 2s com progresso mensurável | `ProgressBar` com texto |
| Ação de botão | `Button loading` (spinner sobre o rótulo) |

- **NUNCA** spinner de página inteira para atualizar uma parte da página.
- **NUNCA** shimmer, pulso ou gradiente animado no skeleton (NBR 5.15.1, §7).

## Spinner

Indicador de espera **com texto visível**: "Carregando relatório…". O ícone sozinho não diz o que está acontecendo.

| Prop | Regra |
|---|---|
| `label` | Obrigatório. Gerúndio + objeto: "Carregando faturas…", "Gerando PDF…" |
| `size` | `sm` (ícone 16px, `text-sm`) · `md` (ícone 20px, `text-base`) |
| `hideLabel` | Só quando o texto já está visível ao lado (ex.: dentro de uma célula com "Processando"). O rótulo vira `sr-only` |

- O `animate-spin` é o **único** loop de animação permitido (§7). Com `prefers-reduced-motion`, ele gira mais devagar e não para, porque é o único sinal de que algo está acontecendo.
- O Spinner **não** é região viva. Se a espera começou por uma ação da pessoa, anuncie com `useAnnounce()`. O `Button loadingText` já faz isso.

## Skeleton

Blocos estáticos em `bg-muted` no formato do conteúdo que vai chegar.

- **Estático.** Sem animação de nenhum tipo.
- `aria-hidden="true"`: os blocos não têm significado para o leitor de tela. O contêiner informa a espera (`Loadable`).
- `rounded-indicator` para linhas de texto, `rounded-control` para blocos. Sem círculos decorativos, exceto onde o conteúdo real é um avatar redondo.
- Imite o layout real (mesmas alturas de linha, mesmas colunas). Assim o conteúdo não pula ao chegar.
- No alto contraste do Windows os fundos somem. Por isso o bloco tem borda transparente, que o modo de alto contraste pinta e mantém a forma visível.

## Loadable

Contêiner que liga as peças:
- marca `aria-busy` durante a espera;
- espera 300ms antes de mostrar o fallback (`useDelayedFlag`);
- coloca o rótulo em texto oculto junto do fallback, para quem navega até ali com leitor de tela.

```
loading = true        0ms ──── 300ms ─────────── fim
aria-busy             ████████████████████████████
fallback visível               ███████████████████
conteúdo                                          ████
```

## Acessibilidade

- `aria-busy="true"` no contêiner enquanto carrega. O suporte dos leitores varia, por isso o rótulo também existe em texto.
- Carregamento disparado pela pessoa (filtro, botão "Gerar"): anuncie o início, se passar de 300ms, e o fim ("12 faturas encontradas") com `announce()`.
- Carregamento inicial da página: **não** anuncie. O foco no `h1` já situa a pessoa.
- **Contraste:** o texto do Spinner usa `text-fg-secondary` (≥ 4.5:1). O ícone acompanha o texto, então não precisa de 3:1 próprio. Os blocos do Skeleton são decorativos.

## Implementação de referência

```tsx
// loading.tsx
import { useEffect, useState, type ReactNode } from "react";
import { Loader2 } from "lucide-react";
import { clsx } from "clsx";

/* ---------------------------------------------------------- useDelayedFlag */

/** true só depois de `active` ficar true por `delay` ms. Volta a false na hora. */
export function useDelayedFlag(active: boolean, delay = 300): boolean {
  const [flag, setFlag] = useState(false);
  useEffect(() => {
    if (!active) { setFlag(false); return; }
    const t = window.setTimeout(() => setFlag(true), delay);
    return () => window.clearTimeout(t);
  }, [active, delay]);
  return flag;
}

/* ----------------------------------------------------------------- Spinner */

export interface SpinnerProps {
  label: string;
  size?: "sm" | "md";
  hideLabel?: boolean;
  className?: string;
}

export function Spinner({ label, size = "sm", hideLabel = false, className }: SpinnerProps) {
  return (
    <span
      className={clsx(
        "inline-flex items-center gap-2 text-fg-secondary",
        size === "sm" ? "text-sm [&_svg]:size-4" : "text-base [&_svg]:size-5",
        className,
      )}
    >
      <Loader2 aria-hidden="true" className="shrink-0 animate-spin" />
      <span className={clsx(hideLabel && "sr-only")}>{label}</span>
    </span>
  );
}

/* ---------------------------------------------------------------- Skeleton */

export interface SkeletonProps {
  /** Largura e altura via utilitários de layout (ex.: "h-10 w-full"). */
  className?: string;
  shape?: "line" | "block" | "circle";
}

/** Bloco estático. Sempre dentro de um <Loadable>. */
export function Skeleton({ className, shape = "block" }: SkeletonProps) {
  return (
    <div
      aria-hidden="true"
      className={clsx(
        // borda transparente: o alto contraste do Windows a pinta e a forma continua visível
        "border border-transparent bg-muted",
        shape === "line" && "h-4 rounded-indicator",
        shape === "block" && "rounded-control",
        shape === "circle" && "rounded-full",
        className,
      )}
    />
  );
}

/** Linhas de texto; a última é mais curta, como num parágrafo real. */
export function SkeletonText({ lines = 3, className }: { lines?: number; className?: string }) {
  return (
    <div aria-hidden="true" className={clsx("flex flex-col gap-2", className)}>
      {Array.from({ length: lines }, (_, i) => (
        <Skeleton key={i} shape="line" className={i === lines - 1 && lines > 1 ? "w-2/3" : "w-full"} />
      ))}
    </div>
  );
}

/* ---------------------------------------------------------------- Loadable */

export interface LoadableProps {
  loading: boolean;
  /** Texto da espera: "Carregando faturas…". Fica oculto junto do fallback. */
  label: string;
  /** O que mostrar após 300ms: Skeleton no formato do conteúdo, ou <Spinner>. */
  fallback: ReactNode;
  children: ReactNode;
  className?: string;
}

export function Loadable({ loading, label, fallback, children, className }: LoadableProps) {
  const showFallback = useDelayedFlag(loading);
  return (
    <div aria-busy={loading || undefined} className={className}>
      {!loading && children}
      {loading && showFallback && (
        <>
          <span className="sr-only">{label}</span>
          {fallback}
        </>
      )}
    </div>
  );
}
```

> **Recarga** (filtro, paginação, atualizar) **não** usa `Loadable`, que esconde o conteúdo. Mantenha o conteúdo anterior visível, marque o contêiner com `aria-busy` e mostre um `Spinner` local (após 300ms, com `useDelayedFlag`). Assim a área não fica vazia nem muda de altura.

> Se o `fallback` for um `<Spinner>`, ele já tem texto: passe `hideLabel` para não duplicar o rótulo no leitor de tela, ou use o mesmo texto e aceite a repetição.

## Uso

```tsx exemplo
<Loadable
  loading={isLoading}
  label="Carregando faturas…"
  fallback={
    <div className="flex flex-col gap-3">
      {Array.from({ length: 5 }, (_, i) => <Skeleton key={i} className="h-row w-full" />)}
    </div>
  }
>
  <InvoiceTable rows={data} />
</Loadable>

<Spinner label="Gerando PDF…" />
```

## Faça / Não faça

| ✅ Faça | ❌ Não faça |
|---|---|
| Skeleton estático no formato real | Shimmer, pulso, gradiente em movimento |
| Esperar 300ms antes de mostrar | Spinner que pisca a cada clique rápido |
| "Carregando relatório…" visível ao lado do spinner | Spinner sozinho, no meio da tela vazia |
| Spinner local na área que atualiza | Overlay de página inteira para recarregar uma tabela |
| Anunciar o fim de uma busca disparada pela pessoa | Anunciar o carregamento inicial de cada página |

## Critérios de aceite

- [ ] Carregamento de 200ms: nenhum indicador aparece
- [ ] Carregamento de 1s: fallback aparece em 300ms; `aria-busy` presente durante toda a espera
- [ ] Skeleton sem nenhuma animação, inclusive sem `prefers-reduced-motion`
- [ ] Skeleton visível no alto contraste do Windows (contorno)
- [ ] Spinner sempre com texto (visível ou `sr-only`)
- [ ] Com `prefers-reduced-motion`, o spinner gira devagar e continua girando
