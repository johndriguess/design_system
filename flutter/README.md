# design_system para Flutter

Widgets e tokens do design system para apps, com marca por produto e as regras da **ABNT NBR 17060:2022** (acessibilidade em aplicativos de dispositivos móveis).

| Arquivo | Para quê |
|---|---|
| [`DESIGN_SYSTEM.md`](DESIGN_SYSTEM.md) | As regras. É o arquivo que a IA lê em cada app |
| [`docs/NBR17060_CONFORMIDADE.md`](docs/NBR17060_CONFORMIDADE.md) | Os 54 itens da norma e a situação de cada um |
| [`docs/components/`](docs/components) | Specs dos componentes |
| [`templates/`](templates) | `BRAND.md` e `brand.dart` que cada app copia |
| [`example/`](example) | Kitchen Sink mobile |

## Uso num app

Requer Flutter 3.35 ou mais novo.

1. No `pubspec.yaml`:

   ```yaml
   dependencies:
     design_system:
       git:
         url: https://github.com/johndriguess/design_system.git
         path: flutter
         ref: flutter-v0.4.0

   flutter:
     uses-material-design: true # sem isto, os ícones somem
   ```

2. Traga as regras e os modelos para o app, em `docs/design_system/` (repita a cada troca de versão):

   ```bash
   flutter pub get
   dart run design_system:docs
   ```

   Copie de lá `templates/BRAND.md` para a raiz e `templates/brand.dart` para `lib/`. Preencha os dois.

3. Aplique os quatro temas:

   ```dart
   final temas = DsThemes(appBrand);

   MaterialApp(
     title: 'Nome do app',
     locale: const Locale('pt', 'BR'),
     supportedLocales: const [Locale('pt', 'BR')],
     localizationsDelegates: GlobalMaterialLocalizations.delegates,
     theme: temas.light,
     darkTheme: temas.dark,
     highContrastTheme: temas.highContrastLight,
     highContrastDarkTheme: temas.highContrastDark,
   )
   ```

   `GlobalMaterialLocalizations` vem de `flutter_localizations`. No iOS, ponha `pt-BR` em `CFBundleDevelopmentRegion` no `Info.plist`.

4. Teste o contraste da marca:

   ```dart
   test('contraste da marca', () => expect(DsContrast.failures(appBrand), isEmpty));
   ```

5. No `CLAUDE.md` (ou equivalente) do app:

   ```md
   Toda tela segue `docs/design_system/DESIGN_SYSTEM.md` e `BRAND.md`. Leia ambos antes
   de criar ou alterar uma tela, e a spec em `docs/design_system/docs/components/`.
   ```

## Desenvolvimento

```bash
flutter test                  # paridade com a web, contraste e componentes
cd example && flutter test    # diretrizes em todas as telas
cd example && flutter run
```

O CSS em `../tokens/` é a fonte dos valores. Mudou lá: atualize `lib/src/tokens/` e o teste de paridade confirma. `test/fixtures/web_colors.json` guarda as cores finais do Chromium e precisa ser recapturado quando um token de cor muda:

```bash
cd ../kitchen-sink && npm run flutter-colors
```

## Roadmap

- [x] Lote 1: tokens, temas, contraste, Button, IconButton, Heading, Kitchen Sink
- [ ] Conferir a matriz com o texto oficial da NBR 17060
- [x] Lote 2: formulários
- [x] Lote 3: estrutura e navegação
- [x] Lote 4: retorno, dialogs e sheets
- [ ] Lote 5: listas, lista com busca, datas, upload com barra de progresso e gráficos
