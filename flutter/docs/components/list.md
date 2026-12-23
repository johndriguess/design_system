# DsListScreen, DsListItem e DsSearchField

> Lote: 5 · Código: `lib/src/layout/list_screen.dart`, `components/list_item.dart`, `search_field.dart` · Itens NBR 17060: 5.1.1.8, 5.1.1.16, 5.1.1.20, 5.1.2.12, 5.1.2.18, 5.1.2.19

| Situação | Use |
|---|---|
| Lista que pode passar de umas 20 linhas | **`DsListScreen`**: monta os itens aos poucos |
| Lista curta dentro de uma tela | `DsListItem` em `DsSection` |
| Poucos objetos com bastante informação | `DsCard` |
| Escolher um valor num formulário | `DsSelect`, com `searchable` se passar de 15 |

```dart
DsListScreen(
  title: 'Faturas',
  header: [
    DsSearchField(
      label: 'Buscar fatura',
      help: 'Número ou nome do cliente',
      onSearch: _buscar,
    ),
    DsSelect(
      label: 'Ordenar por',
      emptyLabel: null, // sempre há uma ordem
      initialValue: _ordem,
      options: const [...],
      onChanged: _ordenar,
    ),
  ],
  unit: (one: 'fatura', many: 'faturas'),
  itemCount: _faturas.length,
  total: _total,
  loading: _carregando,
  onLoadMore: _temMais ? _carregarMais : null,
  itemBuilder: (context, i) => DsListItem(
    title: 'Fatura ${_faturas[i].numero}',
    description: _faturas[i].cliente,
    value: moeda.format(_faturas[i].valor),
    badge: const DsBadge('Vencida', tone: DsTone.danger),
    onPressed: () => _abrir(_faturas[i]),
    actions: [
      DsItemAction(label: 'Excluir fatura', destructive: true, onPressed: ...),
    ],
  ),
  empty: const DsEmptyState(...),
)
```

## DsListScreen

| Parâmetro | Regra |
|---|---|
| `title`, `description`, `actions`, `onBack` | Iguais aos do `DsScreen` |
| `header` | Busca, ordenação, filtros. Sempre montados |
| `unit` | Singular e plural. Vira "46 faturas" e "Carregar mais faturas" |
| `total` | Quantos existem, se o servidor disser |
| `onLoadMore` | Só devolve depois do `setState` com os itens novos. `null` quando acabou. Se lançar erro, a lista avisa e deixa repetir |
| `loading` | Primeira carga, busca ou atualização. **Mantenha** os itens anteriores |
| `error` | `DsAlert` `danger` com "Tentar de novo" |
| `empty` | `DsEmptyState`. Com busca ativa, diga o que foi buscado |

- **NUNCA** rolagem infinita: o fim fica inalcançável e o leitor perde o lugar.
- Depois de "Carregar mais", o foco vai à linha "21 a 40 de 134", no começo da página nova.
- Lista longa **DEVE** ter ordenação por um critério útil (5.1.2.18) e, se a pessoa procura algo específico, busca.
- Ao buscar ou ordenar no servidor, volte à primeira página.
- Formulário vai em `DsScreen`: aqui, item fora da tela não existe.

## DsListItem

- A linha é **um botão só**, lida de uma vez. Nada acionável dentro dela.
- `actions` aparece num botão ao lado, "Ações de Fatura 1048", que abre uma lista. **NUNCA** ação só por deslizar ou toque longo (5.1.2.12).
- Excluir: `showDsConfirm`, ou faça e ofereça "Desfazer".

## DsSearchField

- Chama `onSearch` 600 ms depois da última letra, ou na hora com a tecla "Buscar". Assim a contagem é dita uma vez.
- `dsMatches(texto, busca)` compara sem acento, maiúscula ou ordem: "sao" acha "São Paulo". Só para lista que já está no aparelho.
- **NUNCA** `hintText` no lugar do rótulo.
- Limite conhecido: se a busca nova der a mesma quantidade da anterior, a contagem não é dita outra vez.

## Critérios de aceite

- [x] 1.000 itens: monta só os visíveis
- [x] "Carregar mais" leva o foco à página nova, inclusive na última; falha avisa ao lado do botão
- [x] Contagem dita uma vez, ao parar de digitar; nada dito ao abrir
- [x] A lista carregada continua ao trocar de destino
- [ ] Foco na página nova no TalkBack e no VoiceOver (manual)
