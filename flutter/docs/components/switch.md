# DsSwitch

> Lote: 2 · Código: `lib/src/components/switch.dart` · Itens NBR 17060: 5.1.1.4, 5.1.1.18, 5.1.1.20, 5.1.2.13

Configuração com **efeito imediato**, sem botão de salvar. Dentro de `DsForm` um `assert` recusa: ali use `DsCheckbox`.

```dart
DsSwitch(
  label: 'Avisos de vencimento',
  description: 'Notificação 3 dias antes',
  value: _avisos,
  saving: _salvando,
  error: _erro,
  onChanged: _salvarAvisos,
)
```

- O rótulo é **a configuração**, nunca o estado nem a ação: não use "Ativar avisos" nem "Ligado".
- A posição da alça mostra o estado sem depender da cor.
- Escolha entre duas opções com nome ("Mensal" ou "Anual"): use `DsRadioGroup`.

## Salvando no servidor

1. Mude `value` na hora e ligue `saving`. Novos toques são ignorados e o leitor diz "Salvando".
2. Sucesso: desligue `saving`.
3. Falha: volte `value` ao anterior e preencha `error` com o que fazer: "Não foi possível salvar. Tente de novo". A mensagem aparece junto e é anunciada.

## Critérios de aceite

- [x] Papel e estado lidos; linha inteira toca
- [x] Salvando ignora toque; erro em região viva
- [ ] Anúncio do erro no TalkBack e no VoiceOver (manual)
