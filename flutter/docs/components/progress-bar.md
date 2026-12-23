# DsProgressBar

> Lote: 5 · Código: `lib/src/components/progress_bar.dart` · Itens NBR 17060: 5.1.1.4, 5.1.1.17, 5.1.1.20

Andamento que dá para medir, em tarefa de mais de 2 s.

```dart
DsProgressBar(
  label: 'Importando clientes',
  value: 48,
  max: 120,
  valueText: '48 de 120',
)
```

- Sem progresso conhecido: `DsSpinner`. **Não** há barra indeterminada em loop.
- **Não** use para etapas (`DsScreen.step`) nem para quantidade parada, como cota usada: escreva o número.
- `valueText` com a unidade real é melhor que a porcentagem.
- O valor não é dito a cada mudança. Ao acabar, troque a barra por `DsAlert(tone: DsTone.success, announce: true)`. Não deixe uma barra cheia parada.

## Critérios de aceite

- [x] Nome e valor num nó só; fora de 0 a `max` é limitado
- [x] "100%" só quando acabou
