# DsSessionTimeout

> Lote: 4 · Código: `lib/src/components/session_timeout.dart` · Itens NBR 17060: 5.1.2.6, 5.1.2.14

Avisa **antes** de a sessão expirar e deixa continuar. Melhor ainda é não ter limite ou renovar sozinho enquanto a pessoa usa o app.

Envolva a área logada dentro de uma rota, como a `home`. **NUNCA** em `MaterialApp.builder`, que fica acima do `Navigator`:

```dart
DsSessionTimeout(
  expiresAt: sessao.expiraEm,
  onExtend: () async => (await api.renovar()).expiraEm,
  onSignOut: sair,
  onExpire: () {
    rascunhos.guardar();
    irParaLogin();
  },
  child: const AreaLogada(),
)
```

| Momento | O que acontece |
|---|---|
| 2 min antes (`warnBefore`) | Abre o aviso, mesmo sobre um sheet |
| 60 s e 15 s | O leitor diz o tempo restante. A cada segundo, só muda o texto |
| "Continuar conectado" ou voltar | Chama `onExtend`, que devolve o novo horário |
| `onExtend` lança erro | Mostra o erro no aviso, que continua aberto |
| Fim do prazo | Chama `onExpire` uma vez. Renovação já pedida é esperada |
| Volta do segundo plano | Confere pelo horário. Se já expirou, `onExpire` sem aviso |

## O que é do app (5.1.2.6)

- Em `onExpire` e `onSignOut`, **tirar todas as rotas** (`Navigator.pushAndRemoveUntil(context, login, (_) => false)`). Só trocar a `home` deixaria um sheet da área logada por cima do login.
- Permitir renovar **ao menos 10 vezes**.
- Em `onExpire`, **guardar** o que estava sendo preenchido e devolver depois do login. **NUNCA** guarde senha ou cartão.
- `warnBefore` **NUNCA** menor que 20 s.

## Critérios de aceite

- [x] Avisa, fala só nos marcos e expira uma vez
- [x] Volta do segundo plano com aviso ou expirada
- [x] Falha ao renovar; renovação no limite do prazo; aviso sobre um sheet
- [ ] Leitura do aviso no TalkBack e no VoiceOver (manual)
