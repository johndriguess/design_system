# DsChart

> Lote: 5 · Código: `lib/src/components/chart.dart` · Itens NBR 17060: 5.1.1.1, 5.1.1.17, 5.1.1.18

| A pergunta é… | Forma |
|---|---|
| Um número que importa | **Não é gráfico**: `DsCard` com o valor em destaque |
| Comparar categorias | `DsChart`, barras horizontais |
| Evolução em poucos períodos | `DsChart` com `sort: false` |
| Evolução em muitos períodos | Linha de uma biblioteca do app, em `child` |
| Parte de um todo | Barras. **NUNCA** pizza ou rosca |
| Duas escalas | Dois gráficos |

```dart
DsChart(
  title: 'Vendas por forma de pagamento',
  description: 'Novembro de 2026. O Pix responde por 58% do valor vendido.',
  series: const [DsChartSeries('Vendas')],
  rows: const [DsChartRow('Pix', [58200]), DsChartRow('Boleto', [9600])],
  format: moeda.format,
)
```

| Parâmetro | Regra |
|---|---|
| `description` | O que mostra **e a conclusão**. Vale para quem vê e para quem ouve |
| `series` | De 1 a 8, cada uma com um `slot` fixo. A cor segue a série: um filtro não troca a das outras |
| `rows` | Um valor por série |
| `sort` | Do maior para o menor, com uma série. `false` em meses |
| `child` | Desenho do app. Com ele aparecem a legenda e "Ver dados" |

- Já é um `DsCard`: **NUNCA** ponha dentro de outro. A paleta só foi validada sobre `bgSurface`.
- Cor de série **NUNCA** significa status. Verde não é "bom".
- Texto **NUNCA** na cor da série.
- No `child`: linha de 2, grade de 1 em `borderSubtle`, um eixo vertical, sem animação de entrada. Valor que só aparece ao tocar também está em "Ver dados".
- Mais de 8 séries: agrupe em "Outros".

**Diferença da web:** as barras já trazem todo valor em texto, então "Ver dados" só existe com `child`. Os dados vêm em linhas, e não em tabela: colunas não cabem em 320 com texto a 200%.

## Critérios de aceite

- [x] Cada linha lida como "Pix: R$ 58.200,00"
- [x] Desenho do app fora da leitura, com os mesmos números em "Ver dados"
- [x] Tudo zero não quebra
