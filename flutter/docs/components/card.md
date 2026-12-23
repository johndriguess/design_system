# DsCard

> Lote: 3 · Código: `lib/src/components/card.dart` · Itens NBR 17060: 5.1.1.4, 5.1.1.5, 5.1.1.8, 5.1.1.17, 5.1.2.13

Superfície plana com informação sobre **um** objeto.

```dart
DsCard(
  title: 'A receber em dezembro',
  actions: [DsButton(label: 'Exportar CSV', onPressed: _exportar)],
  child: Text('R\$ 1.639,90', style: ds.text.xl2.semibold.tabular),
)

DsCard.tappable(
  title: 'Fatura 1048',
  description: 'Padaria Dois Irmãos',
  onPressed: _abrir,
  child: Text('R\$ 1.250,00'),
)
```

| | `DsCard` | `DsCard.tappable` |
|---|---|---|
| Uso | Resumo, ou objeto com ações | Leva ao detalhe |
| Título | Cabeçalho, no nível `level` (2 na tela, 3 em `DsSection`) | Texto, parte do nome do botão |
| Ações dentro | `actions`, no fim | Nenhuma: um `assert` recusa |
| Borda | `borderSubtle` | `borderControl` e seta |
| Leitor de tela | Lido por partes | Um botão só, com todo o texto |

- **NUNCA** card dentro de card (um `assert` recusa) nem card só para enfeitar seção.
- Vários cards com a mesma ação: diga o objeto em `semanticContext` ("Reenviar" + "fatura 1048").
- Texto do card tocável é lido de uma vez: ponha o que identifica primeiro e seja breve.

## Critérios de aceite

- [x] Tocável: um nó, papel de botão, o card inteiro toca
- [x] Card e controle aninhados são recusados
