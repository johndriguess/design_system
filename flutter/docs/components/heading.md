# DsHeading

> Lote: 1 · Código: `lib/src/components/heading.dart` · Itens NBR 17060: 5.1.1.5, 5.1.1.23

Título de tela ou seção. Quem usa leitor de tela pula de cabeçalho em cabeçalho: um `Text` em negrito não aparece nessa navegação.

```dart
const DsHeading('Em atraso', level: 2)
const DsHeading('Mais de 30 dias', level: 3)
```

| Parâmetro | Regra |
|---|---|
| `level` | Semântico. O nível 1 é o título da tela e vem do `DsScreen`. Sem pular nível |
| `size` | Visual, independente do nível. Padrão: `xl2`, `xl`, `lg`, um passo abaixo da web |

- Para uma parte da tela, prefira `DsSection`, que já traz o título e o espaçamento.
- **NUNCA** use para destacar texto que não é título.
- **Limite:** com texto a 200% em 320 de largura, palavra de título com mais de 9 letras, mais ou menos, pode quebrar no meio ("Configuraçõ/es"). Nada some, mas prefira título curto e não aumente o `size` padrão.
- Seção sem título visível ainda precisa de um: `Semantics(header: true, headingLevel: 2, label: …)`.

## Critérios de aceite

- [x] Papel de cabeçalho e nível expostos
- [ ] Navegação por cabeçalhos no TalkBack e no rotor do VoiceOver (manual)
