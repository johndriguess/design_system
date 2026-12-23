# DsBadge

> Lote: 4 · Código: `lib/src/components/badge.dart` · Itens NBR 17060: 5.1.1.17, 5.1.1.18

Classificação curta de um item. Não é acionável.

```dart
const DsBadge('Paga', tone: DsTone.success)
const DsBadge('Recorrente')
const DsBadge.count(3, countLabel: 'faturas em atraso')
```

| Tom | Uso |
|---|---|
| nenhum | Categoria, contagem |
| `info` | Em análise |
| `success` | Paga, ativa |
| `warning` | Vence hoje, pendente |
| `danger` | Vencida, bloqueada |

- O texto diz a situação sozinho. **NUNCA** "OK", "!" ou bolinha colorida.
- 1 a 3 palavras, sem ícone, caixa de frase.
- Contagem: acima de 99 mostra "99+", e o leitor diz o número e o que ele conta.
- Na navegação inferior, use `count` e `countLabel` do `DsDestination`.

## Critérios de aceite

- [x] Contraste nos quatro tons, nos dois temas e nas duas marcas
- [x] Contagem lida com o que conta
