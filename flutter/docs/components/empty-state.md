# DsEmptyState

> Lote: 4 · Código: `lib/src/components/empty_state.dart` · Itens NBR 17060: 5.1.1.5, 5.1.1.20

No lugar de uma lista vazia: o que falta, por quê e o que fazer.

| Situação | Título | Descrição | Ação |
|---|---|---|---|
| Primeiro uso | "Nenhuma fatura" | O que aparece aqui e como começar | `primary`: "Criar fatura" |
| Sem resultado | "Nenhuma fatura encontrada" | Repete o critério: "para 'Maria' em novembro" | `secondary`: "Limpar filtros" |
| Falha ao carregar | Use `DsAlert` `danger` | | "Tentar de novo" |

- `level`: 2 direto na tela, 3 em `DsSection`.
- **NUNCA** ilustração genérica. **NUNCA** enquanto carrega.
- Depois de uma busca, anuncie também: `summary` do `DsLoadable` ou `DsLiveText`.
