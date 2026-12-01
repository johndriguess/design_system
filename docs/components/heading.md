# Heading, Section

> Lote: B · Status: rascunho · Itens NBR 17225: 5.3.1–5.3.5, 5.12.8, 5.13.6

`Heading` renderiza `h1`–`h6` reais com **nível semântico e tamanho visual independentes** (NBR 5.3.1). `Section` agrupa conteúdo com um título e **calcula o nível sozinho**, o que garante a hierarquia sem saltos (NBR 5.3.5) mesmo quando componentes são reaproveitados em lugares diferentes.

## Quando usar

| Use | Para |
|---|---|
| `Section` | Toda seção de conteúdo de uma página. O título recebe o nível certo automaticamente |
| `Heading` sem `level` | Títulos dentro de componentes reaproveitáveis (Card, painel). Usa o próximo nível do contexto |
| `Heading level={1}` | Só no `PageHeader`. Um único `h1` por página (NBR 5.3.3) |
| ❌ Heading para destacar texto | Texto que não identifica uma seção é parágrafo com `font-semibold` (NBR 5.3.2) |

## Níveis e tamanhos

O nível vem da estrutura e o tamanho da hierarquia visual. O padrão de tamanho por nível é:

| Nível | Tamanho padrão | Uso típico |
|---|---|---|
| `h1` | `3xl` (30px) · `4xl` (36px) em páginas de conteúdo/marketing | Título da página (`PageHeader`) |
| `h2` | `2xl` (24px) | Seções da página |
| `h3` | `xl` (20px) | Título de card, subseção |
| `h4` | `lg` (18px) | Grupo dentro de card |
| `h5`, `h6` | `base` (16px) | Raro. Se precisar, reveja a estrutura |

**PODE** trocar o tamanho para ajustar a densidade (ex.: `h2` em `xl` num painel lateral). **NUNCA** troque o **nível** para obter um tamanho.

Estilo: `font-semibold text-fg text-balance`. `font-display` em `3xl`/`4xl`. Espaçamento de letras automático pela classe de tamanho (`--tracking-heading`, 0.06em a partir de `2xl`).

## Como o nível é calculado

```
<PageHeader title="Faturas" />         → h1           (contexto = 1)
<Section heading="Em aberto">          → h2           (contexto vira 2)
  <Card title="Fatura 1234">           → h3           (próximo do contexto 2)
  <Section heading="Vencidas">         → h3           (contexto vira 3)
    <Card title="Fatura 987">          → h4
```

- `Section` renderiza `<section>` **sem** `aria-labelledby`. Uma `section` com nome vira região (landmark), e dezenas de regiões poluem a navegação por regiões. A estrutura vem dos títulos; as regiões são as do `AppShell`.
- Título só para leitor de tela: `hideHeading` aplica `sr-only` (NBR 5.3.4, recomendação adotada: toda seção tem título).

## Implementação de referência

```tsx
// heading.tsx
import { createContext, forwardRef, useContext, type HTMLAttributes, type ReactNode } from "react";
import { clsx } from "clsx";

export type HeadingLevel = 1 | 2 | 3 | 4 | 5 | 6;
export type HeadingSize = "4xl" | "3xl" | "2xl" | "xl" | "lg" | "base";

/** Nível da seção atual. A página (h1) é 1. */
const LevelContext = createContext<HeadingLevel>(1);

const clamp = (n: number) => Math.min(Math.max(n, 1), 6) as HeadingLevel;

/** Reinicia o contexto de títulos (ex.: dentro de um modal, que é um contexto novo). */
export function HeadingLevelProvider({ level, children }: { level: HeadingLevel; children: ReactNode }) {
  return <LevelContext.Provider value={level}>{children}</LevelContext.Provider>;
}

/** Nível que o próximo título deve usar. */
export function useNextHeadingLevel(): HeadingLevel {
  return clamp(useContext(LevelContext) + 1);
}

const defaultSize: Record<HeadingLevel, HeadingSize> = {
  1: "3xl", 2: "2xl", 3: "xl", 4: "lg", 5: "base", 6: "base",
};

const sizeClass: Record<HeadingSize, string> = {
  "4xl": "font-display text-4xl",
  "3xl": "font-display text-3xl",
  "2xl": "text-2xl",
  xl: "text-xl",
  lg: "text-lg",
  base: "text-base",
};

export interface HeadingProps extends HTMLAttributes<HTMLHeadingElement> {
  /** Nível semântico. Omitido: próximo nível do contexto. */
  level?: HeadingLevel;
  /** Tamanho visual. Omitido: padrão do nível. */
  size?: HeadingSize;
}

export const Heading = forwardRef<HTMLHeadingElement, HeadingProps>(function Heading(
  { level, size, className, children, ...props },
  ref,
) {
  const next = useNextHeadingLevel();
  const lvl = level ?? next;
  const Tag = `h${lvl}` as "h1";
  return (
    <Tag
      ref={ref}
      className={clsx("font-semibold text-fg text-balance", sizeClass[size ?? defaultSize[lvl]], className)}
      {...props}
    >
      {children}
    </Tag>
  );
});

export interface SectionProps {
  heading: ReactNode;
  headingSize?: HeadingSize;
  /** Título só para tecnologia assistiva. */
  hideHeading?: boolean;
  description?: ReactNode;
  /** Ações da seção (ex.: "Ver todas"), à direita do título. */
  actions?: ReactNode;
  children: ReactNode;
  className?: string;
}

export function Section({ heading, headingSize, hideHeading, description, actions, children, className }: SectionProps) {
  const level = useNextHeadingLevel();
  const hasHeader = !hideHeading || actions || description;
  return (
    <section className={clsx("flex flex-col gap-4", className)}>
      {hasHeader ? (
        <div className="flex flex-wrap items-start justify-between gap-4">
          <div className="flex min-w-0 flex-col gap-1">
            <Heading level={level} size={headingSize} className={clsx(hideHeading && "sr-only")}>{heading}</Heading>
            {description && <p className="max-w-reading text-sm text-fg-secondary">{description}</p>}
          </div>
          {actions && <div className="flex flex-wrap items-center gap-2">{actions}</div>}
        </div>
      ) : (
        <Heading level={level} className="sr-only">{heading}</Heading>
      )}
      <LevelContext.Provider value={level}>{children}</LevelContext.Provider>
    </section>
  );
}
```

## Faça / Não faça

| ✅ Faça | ❌ Não faça |
|---|---|
| `<Section heading="Em aberto">` e deixar o nível ser calculado | Escrever `<h3>` à mão porque "ficou do tamanho certo" |
| `size` para ajustar o visual | `level` para ajustar o visual |
| Títulos curtos, em caixa de frase: "Faturas em aberto" | "FATURAS EM ABERTO", "Faturas Em Aberto", emoji ou ícone decorativo no título |
| `hideHeading` quando o visual dispensa título mas a estrutura precisa | Seção sem título nenhum |
| Um `h1` por página, no `PageHeader` | `h1` no logo, na sidebar ou em cada card |

## Critérios de aceite

- [x] A árvore de títulos (ex.: extensão HeadingsMap) não pula níveis em nenhuma página do Kitchen Sink (`npm run audit`)
- [ ] Um único `h1` por página
- [ ] `size` e `level` independentes
- [ ] `Section` não cria região (landmark)
- [ ] Título longo quebra linha equilibrada (`text-balance`) a 320px
