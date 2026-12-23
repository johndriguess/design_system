# DsScreen e DsSection

> Lote: 3 · Código: `lib/src/layout/screen.dart`, `section.dart` · Itens NBR 17060: 5.1.1.5, 5.1.1.6, 5.1.1.10, 5.1.1.16, 5.1.1.21, 5.1.1.23, 5.1.2.16

Moldura de **toda** tela do app. **NUNCA** monte `Scaffold` + `AppBar` à mão.

```dart
DsScreen(
  title: 'Faturas',
  description: 'Emitidas em dezembro',
  actions: [
    DsIconButton(icon: Icons.add, label: 'Criar fatura', onPressed: _criar),
  ],
  children: [
    DsSection(title: 'Em aberto', children: [...]),
  ],
)
```

## DsScreen

| Parâmetro | Regra |
|---|---|
| `title` | Título de nível 1, o único da tela. Curto, com o nome do objeto ou da área: "Fatura 1048" |
| `description` | Uma frase, opcional |
| `step` | Tela de um fluxo: `(current: 2, total: 4)` mostra e fala "Etapa 2 de 4". Cada etapa é uma rota |
| `actions` | Até 2 `DsIconButton`, da tela inteira. A ação principal é um `DsButton` no fim do conteúdo |
| `onBack` | Só em tela aberta por link, sem outra embaixo |
| `children` | Seções, com `s8` entre elas |

Já vem resolvido:

- **Saída:** "Voltar" aparece sempre que há tela embaixo e respeita `PopScope`. Com `fullscreenDialog: true` na rota, vira "Fechar".
- **Título no corpo**, não na barra: a `AppBar` do Flutter limita o crescimento do texto.
- **Nome da tela** dito pelo leitor ao abrir e ao voltar, mesmo com a tela rolada.
- Rolagem própria, área segura e largura máxima em tablet.

Todos os `children` ficam montados, então `DsForm` pode ir direto. Lista longa: [`DsListScreen`](list.md), que monta os itens aos poucos.

## DsSection

`title`, `description`, `children` e `level` (2 na tela, 3 dentro de outra seção). **NUNCA** pule nível.

## Critérios de aceite

- [x] Quatro diretrizes do Flutter, nos dois temas, nas duas marcas, a 100% e 200%, em 320 de largura
- [x] Um título de nível 1; nome da tela com a etapa, inclusive na volta
- [x] "Voltar" só quando há para onde voltar; `PopScope` respeitado
- [ ] Nome dito ao abrir e ao voltar no TalkBack e no VoiceOver (manual)
