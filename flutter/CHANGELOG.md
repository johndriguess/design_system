# Changelog (Flutter)

Formato: [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/) · [SemVer](https://semver.org/lang/pt-BR/). Versões e tags (`flutter-vX.Y.Z`) independentes do pacote web. Versão que pede ação no app abre com **Como migrar**.

## [0.5.0] - 2026-12-23

Lote 5: listas, busca, datas, anexos, progresso e gráficos.

### Como migrar

Nada para de compilar. Troque a tag, rode `dart run design_system:docs` e, tela a tela:

1. Lista que pode crescer: `DsScreen` com `for` → `DsListScreen` com `DsListItem`. Rolagem infinita → `onLoadMore`.
2. `showDatePicker` ou `DsTextField` de data → `DsDateField`.
3. `DsSelect` com mais de 15 opções → `searchable: true`.
4. `LinearProgressIndicator` → `DsProgressBar`; anexos → `DsFileField`.

### Adicionado

- `DsListScreen`, `DsListItem`, `DsItemAction`, `DsSearchField`, `DsDateField`, `DsFileField`, `DsProgressBar`, `DsChart`, com specs.
- `DsSelect`: `searchable`, `searchHelp` e `emptyLabel: null`.
- `DsTextField.action`: botão ao lado do campo.
- `DsDate`, `dsFold` e `dsMatches`.
- `example/`: Faturas com busca, ordenação, páginas e ações; vencimento, cidade e anexos no formulário; tela "Gráficos e progresso".

## [0.4.0] - 2026-12-23

Lote 4: retorno, modais, carregamento e sessão.

### Como migrar

Nada para de compilar. Troque a tag, rode `dart run design_system:docs` e, tela a tela:

1. `SnackBar` → `showDsToast`. Se era erro → `DsAlert`.
2. `AlertDialog` → `showDsConfirm`; `showModalBottomSheet` → `showDsSheet`.
3. `Semantics(liveRegion:)` → `DsLiveText` ou `DsAlert(announce: true)`.
4. Confira telas em que um `DsButton` sem `fullWidth` aparecia centralizado: agora ele fica à esquerda. Para centralizar, envolva em `Center`.
5. Nos seus testes, troque `getSemantics(find.byType(DsButton))` por `getSemantics(find.bySemanticsLabel('…'))`: o widget raiz do botão mudou, o que o leitor recebe não.

### Adicionado

- `DsAlert`, `DsLiveText`, `showDsToast`, `showDsConfirm`, `showDsSheet`, `DsBadge`, `DsEmptyState`, `DsLoadable`, `DsSpinner`, `DsSkeleton`, `DsSessionTimeout`, com specs.
- `count` e `countLabel` em `DsDestination`.
- `example/`: tela "Retorno e mensagens"; em Faturas, atualizar, excluir com confirmação e lista vazia.

### Mudado

- `DsButton` sem `fullWidth` não estica a área de toque nem centraliza num pai que estica.
- A lista do `DsSelect` usa a base do `showDsSheet`: rola inteira e leva o nome do campo. O foco do leitor volta uma vez só ao fechar.
- O erro do `DsSwitch` é dito quando surge, e não de novo ao voltar para a tela.

## [0.3.0] - 2026-12-23

Lote 3: estrutura e navegação.

### Como migrar

Nada para de compilar. Troque a tag, rode `dart run design_system:docs` e, tela a tela:

1. `Scaffold` + `AppBar` + `DsHeading(level: 1)` → `DsScreen(title:)`. Tire o botão "Voltar" feito à mão.
2. `NavigationBar` ou `BottomNavigationBar` → `DsNavigationShell`.
3. `Card` → `DsCard`; com `InkWell` → `DsCard.tappable`.
4. `TabBar` → `DsTabs`.

### Adicionado

- `DsScreen`, `DsSection`, `DsNavigationShell`, `DsTabs`, `DsCard`, com specs.
- `DsFocusRing.inner`, para elemento colado na borda.
- `example/`: três destinos, faturas com cards e abas, e cadastro em etapas.

### Mudado

- `DsSelect` abre sobre a navegação inferior, mesmo com navegador interno.
- Em modo de desenvolvimento, um botão do pacote dentro de outro é recusado: o leitor de tela não alcançaria o de dentro.
- Regra nova (§4): espaço comum depois de `R$` em valor em destaque.

## [0.2.0] - 2026-12-23

Lote 2: formulários. Nada muda no que já existia: para atualizar, troque a tag e rode `dart run design_system:docs`.

### Adicionado

- `DsForm`: coluna única, validação no envio e ao sair do campo editado, foco no primeiro erro, erros do servidor (`showErrors`), preenchimento automático.
- `DsTextField`, com 14 tipos de dado (`DsTextFieldType`), "Mostrar senha", contador e só leitura.
- `DsSelect`, `DsRadioGroup`, `DsCheckbox`, `DsCheckboxGroup`, `DsSwitch`.
- Specs dos formulários e tela de formulário no `example/`.

## [0.1.0] - 2026-12-23

Lote 1: base.

### Adicionado

- Tokens em Dart (`DsBrand`, `DsColors`, `DsTypography`, `DsSpace`, `DsSize`, `DsMotion`), com teste de paridade contra o CSS da web e contra as cores pintadas pelo Chromium.
- `DsThemes`: temas claro, escuro e os dois de alto contraste.
- `DsContrast`: contratos de contraste, para o app testar a própria marca.
- `DsButton`, `DsIconButton`, `DsHeading`, `DsFocusRing`, `DsInverseSurface`.
- Matriz dos 54 itens da ABNT NBR 17060:2022, montada de fontes secundárias. Falta conferir com o texto oficial.
- `dart run design_system:docs`: copia as regras para dentro do app.
- `example/`: Kitchen Sink mobile.
