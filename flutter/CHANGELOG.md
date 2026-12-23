# Changelog (Flutter)

Formato: [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/) · [SemVer](https://semver.org/lang/pt-BR/). Versões e tags (`flutter-vX.Y.Z`) independentes do pacote web. Versão que pede ação no app abre com **Como migrar**.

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
