# DsSelect

> Lote: 2, busca no 5 · Código: `lib/src/components/select.dart` · Itens NBR 17060: 5.1.1.4, 5.1.1.21, 5.1.2.10, 5.1.2.14

Regras comuns a todo campo em [`form.md`](form.md). O campo parece um campo de texto e abre uma lista por cima da tela.

| Opções | Use |
|---|---|
| 2 a 5 | `DsRadioGroup`: ver todas ajuda a decidir |
| 6 a umas 15 | **`DsSelect`** |
| Mais de 15 (cidades, bancos) | **`DsSelect(searchable: true)`** |
| Várias ao mesmo tempo | `DsCheckboxGroup` |

```dart
DsSelect(
  label: 'Banco para depósito',
  requiredMessage: 'Escolha o banco',
  options: const [DsOption('001', 'Banco do Brasil'), DsOption('104', 'Caixa')],
  onChanged: (v) => _banco = v,
)
```

- Campo opcional ganha a opção "Nenhuma" (`emptyLabel`), para dar para voltar atrás. `emptyLabel: null` quando sempre há um valor, como em "Ordenar por".
- `searchable` abre uma tela cheia com busca, sem ligar para acento, no nome e na `description`. Diga em `searchHelp` o que dá para buscar: "Nome ou código do banco". As opções precisam estar no aparelho.
- Ordene as opções: alfabética, por frequência ou natural.
- **NUNCA** navegue nem envie no `onChanged` (5.1.2.10).
- Tocar numa opção escolhe e fecha. Fecha sem escolher: botão "Fechar", toque fora, gesto de voltar ou Esc.

## Leitor de tela

O campo é um botão com nome e valor: "Banco para depósito (obrigatório), Caixa". Na lista, a opção atual é lida como selecionada e tem um check. Ao fechar, o foco volta ao campo.

## Critérios de aceite

- [x] Papel, nome e valor; foco devolvido ao fechar
- [x] Percorrer as opções pelo teclado não escolhe nem fecha
- [x] Fechar sem escolher não muda o valor
- [x] Busca: "sao" acha "São Paulo"; 500 opções montadas aos poucos
