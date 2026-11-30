# Prose

> Lote: B · Status: rascunho · Itens NBR 17225: 5.3.5, 5.5.1, 5.11.1, 5.12.1, 5.12.2, 5.12.5, 5.12.6, 5.12.8, 5.12.9, 5.10.4

Contêiner para **texto longo**: termos de uso, política de privacidade, artigos da central de ajuda, notas de versão, conteúdo vindo de CMS ou Markdown. É o lugar onde o design system atende os espaçamentos de texto da norma **por padrão**.

## Quando usar

| Use `Prose` | Não use |
|---|---|
| Sequência de parágrafos, títulos, listas e citações | Textos curtos de interface (descrição de card, ajuda de campo) |
| HTML gerado de Markdown/CMS | Layout de página (grids, cards) |

## O que ele aplica

| Regra | Valor | Item NBR |
|---|---|---|
| Largura máxima | `max-w-reading` (60ch ≈ 65–75 caracteres) | 5.12.6 (requisito) |
| Entrelinha | 1.5 | 5.12.1 (proposição 1) |
| Espaço entre parágrafos e blocos | **2em** | 5.12.2 (proposição 1) |
| Alinhamento | Esquerda; nunca justificado | 5.12.5 |
| Links | Cor `text-link` + **sublinhado** | 5.11.1 |
| Títulos `h2`–`h4` | `2xl` / `xl` / `lg`, semibold, 2em acima e 0.5em abaixo | 5.3.5 |
| Listas | Marcadores visíveis (disco/número), 0.5em entre itens | 5.5.1 |
| Citação | Borda esquerda 2px `border-default`, texto secundário | 5.12.8 |
| Código | `bg-muted`, mono, `text-sm`; blocos com rolagem horizontal | 5.10.4 |

Os estilos estão em `base.css`, no seletor `[data-prose]`. O componente só aplica o atributo, a largura e o tamanho da fonte.

## Tamanhos

| Tamanho | Fonte | Uso |
|---|---|---|
| `base` (padrão) | `text-base` (16px) | Ajuda, termos, notas |
| `lg` | `text-lg` (18px) | Artigos e páginas de conteúdo |

## Conteúdo vindo de Markdown/CMS: responsabilidades

O `Prose` estiliza, mas não corrige o conteúdo. O pipeline de conteúdo **DEVE** garantir:

- **Títulos começam em `h2`** (o `h1` é do `PageHeader`) e não pulam níveis (NBR 5.3.5).
- **Imagens com `alt`** descritivo, ou `alt=""` quando decorativas (NBR 5.2.1, 5.2.3).
- **Blocos `<pre>` com `tabindex="0"`**, `role="region"` e `aria-label` ("Exemplo de código"), para a rolagem horizontal funcionar pelo teclado.
- **Tabelas** com `<th scope>` e `<caption>`, dentro de um contêiner com rolagem (NBR 5.6).
- **Links** com texto que descreve o destino; arquivos com formato e tamanho (NBR 5.7.3, 5.7.7).
- **`<strong>`/`<em>`** só para ênfase real (NBR 5.12.9).

## Implementação de referência

```tsx
// prose.tsx
import type { ReactNode } from "react";
import { clsx } from "clsx";

export interface ProseProps {
  size?: "base" | "lg";
  children: ReactNode;
  className?: string;
}

export function Prose({ size = "base", children, className }: ProseProps) {
  return (
    <div
      data-prose=""
      className={clsx("max-w-reading leading-normal text-fg", size === "lg" ? "text-lg" : "text-base", className)}
    >
      {children}
    </div>
  );
}
```

## Faça / Não faça

| ✅ Faça | ❌ Não faça |
|---|---|
| `Prose` para todo texto com mais de um parágrafo | Texto longo solto em `div` com largura total |
| Parágrafos curtos, linguagem simples (NBR 5.12.12) | Blocos de texto em caixa alta, itálico longo ou centralizado |
| Links sublinhados | Links só coloridos |
| Listas reais (`ul`/`ol`) | "Listas" feitas com `<br>` e hífens |

## Critérios de aceite

- [ ] Linha mais longa ≤ 80 caracteres com a fonte da marca
- [ ] 2em entre parágrafos; entrelinha 1.5
- [ ] Com espaçamento de texto do usuário (letras 0.12em, palavras 0.16em), nada corta nem sobrepõe
- [ ] A 200% de zoom, nenhuma rolagem horizontal fora de `<pre>` e tabelas
