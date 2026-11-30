# EmptyState

> Lote: C · Status: rascunho · Itens NBR 17225: 5.3.2, 5.3.5, 5.8.15, 5.12.12, 5.13.8

Ocupa o lugar de uma lista, tabela ou painel **sem conteúdo** e diz:
1. o que é;
2. por que está vazio;
3. o que fazer.

## Quando usar

Três situações diferentes, com textos diferentes (§12):

| Situação | Título | Descrição | Ação |
|---|---|---|---|
| **Primeiro uso** | "Nenhuma fatura emitida" | O que é uma fatura aqui e o que acontece depois de criar | Primária: "Criar fatura" |
| **Sem resultados** (busca/filtro) | "Nenhuma fatura encontrada" | Repete o critério: "para 'Maria' em novembro de 2026" | Secundária: "Limpar filtros" |
| **Erro ao carregar** | "Não foi possível carregar as faturas" | O que fazer + código para suporte | Secundária: "Tentar de novo". Para erros, considere `Alert tone="danger"` |

- **Não** use para uma lista que só está carregando: use `Loadable`.
- **Não** use para campos ou valores vazios dentro de um registro: escreva "Não informado".

## Anatomia

```
Nenhuma fatura emitida                    ← Heading (nível automático), size lg
As faturas que você emitir aparecem       ← text-sm text-fg-secondary, max-w-reading
aqui, com status de pagamento.
[Criar fatura]                            ← ações
```

| Slot | Elemento | Obrigatório | Regra |
|---|---|---|---|
| `title` | `Heading` | sim | Nível vem do contexto (`Section`). Tamanho `lg` |
| `description` | `<p>` | sim | Uma ou duas frases. Linguagem simples (NBR 5.12.12) |
| `actions` | `Button`/`ButtonLink` | recomendado | Primeiro uso: uma primária. Sem resultados: secundária |

Layout: **alinhado à esquerda**, no mesmo eixo do conteúdo que substitui, `py-12`, sem fundo próprio e sem borda tracejada.

**Sem ilustração, sem ícone grande e sem emoji** (anti-padrões de §14). Uma ilustração só entra se for da marca do produto, estiver definida no `BRAND.md`, tiver `alt=""` e não empurrar a ação para fora da primeira dobra a 320px.

## Acessibilidade

- O título é um heading de verdade, para que quem navega por títulos encontre o estado vazio.
- **Sem resultados após um filtro:** anuncie a contagem com `announce("Nenhuma fatura encontrada")`. A pessoa continua no campo de busca e não vê a lista mudar.
- **Contraste:** `text-fg` no título e `text-fg-secondary` na descrição, sobre o fundo do contêiner.

## Implementação de referência

```tsx
// empty-state.tsx
import type { ReactNode } from "react";
import { clsx } from "clsx";
import { Heading } from "./heading";

export interface EmptyStateProps {
  title: string;
  description: ReactNode;
  actions?: ReactNode;
  className?: string;
}

export function EmptyState({ title, description, actions, className }: EmptyStateProps) {
  return (
    <div className={clsx("flex flex-col items-start gap-2 py-12", className)}>
      <Heading size="lg">{title}</Heading>
      <p className="max-w-reading text-sm text-fg-secondary">{description}</p>
      {actions && <div className="mt-4 flex flex-wrap gap-3">{actions}</div>}
    </div>
  );
}
```

## Uso

```tsx exemplo
// primeiro uso
<EmptyState
  title="Nenhuma fatura emitida"
  description="As faturas que você emitir aparecem aqui, com o status de pagamento de cada uma."
  actions={<ButtonLink href="/faturas/nova" variant="primary">Criar fatura</ButtonLink>}
/>

// sem resultados
<EmptyState
  title="Nenhuma fatura encontrada"
  description={<>Nenhuma fatura para “{busca}” em novembro de 2026.</>}
  actions={<Button onClick={limparFiltros}>Limpar filtros</Button>}
/>
```

## Faça / Não faça

| ✅ Faça | ❌ Não faça |
|---|---|
| "Nenhuma fatura emitida" | "Nada por aqui! 🎉", "Ops, está vazio" |
| Texto diferente para primeiro uso, sem resultados e erro | Um único "Sem dados" para tudo |
| Alinhado ao conteúdo, sem moldura | Ilustração genérica centralizada com caixa tracejada |
| Repetir o critério da busca | "Tente outra busca" sem dizer qual foi a busca |

## Critérios de aceite

- [ ] Heading com o nível correto dentro de uma `Section`
- [ ] Filtro sem resultados anuncia a contagem
- [ ] A 320px, a ação aparece sem rolagem logo abaixo da descrição
- [ ] Nenhum ícone ou ilustração decorativa
