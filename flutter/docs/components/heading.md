# DsHeading

> Lote: 1 · Código: `lib/src/components/heading.dart` · Itens NBR 17060: 5.1.1.5, 5.1.1.23

Título de tela ou seção. Quem usa leitor de tela pula de cabeçalho em cabeçalho: um `Text` em negrito não aparece nessa navegação.

```dart
const DsHeading('Faturas de dezembro', level: 1)
const DsHeading('Em atraso', level: 2)
```

| Parâmetro | Regra |
|---|---|
| `level` | Semântico. 1 = título da tela, um por tela. Sem pular nível |
| `size` | Visual, independente do nível. Padrão: `xl3`, `xl2`, `xl` |

- **NUNCA** use para destacar texto que não é título.
- Seção sem título visível ainda precisa de um: `Semantics(header: true, headingLevel: 2, label: …)`.

## Critérios de aceite

- [x] Papel de cabeçalho e nível expostos
- [ ] Navegação por cabeçalhos no TalkBack e no rotor do VoiceOver (manual)
