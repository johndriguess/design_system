# DsLoadable, DsSpinner, DsSkeleton

> Lote: 4 · Código: `lib/src/components/loading.dart` · Itens NBR 17060: 5.1.1.20, 5.1.1.25, 5.1.2.1, 5.1.2.9

| Espera | Use |
|---|---|
| Ação de um botão | `DsButton(loading:, loadingLabel:)` |
| Conteúdo da tela | **`DsLoadable`** |
| Outra espera, sem progresso conhecido | `DsSpinner`, sempre com texto |
| Progresso conhecido (importação) | [`DsProgressBar`](progress-bar.md) |
| Lista longa | `loading` do [`DsListScreen`](list.md) |

```dart
DsLoadable(
  loading: _carregando,
  loadingLabel: 'Carregando faturas',
  summary: _faturas == null ? null : '${_faturas!.length} faturas',
  child: _faturas == null ? null : Lista(_faturas!),
)
```

| Parâmetro | Regra |
|---|---|
| `loadingLabel` | Gerúndio + objeto |
| `summary` | O que chegou. Fica visível e é falado quando muda, não ao abrir a tela já carregada. `null` se falhou |
| `placeholder` | Só na primeira carga. Padrão: `DsSkeleton` |
| `child` | `null` até a primeira carga. Ao recarregar, **mantenha** o conteúdo anterior |

- Antes de 300 ms nada aparece, para não piscar.
- `DsSkeleton` é parado: **NUNCA** shimmer. Ajuste `blocks` e `blockHeight` ao item real.
- **NUNCA** spinner de tela inteira para atualizar uma parte.
- Falhou: `child` com um `DsAlert` `danger`, `announce: true` e "Tentar de novo".
- Em teste com spinner na tela, use `pump(duração)`: `pumpAndSettle` não termina.

## Critérios de aceite

- [x] Carga de 200 ms não mostra indicador
- [x] Fala a espera e depois o resultado, no mesmo lugar
- [x] Não fala ao abrir a tela já carregada nem ao voltar para ela
- [x] Ao recarregar, o conteúdo continua
