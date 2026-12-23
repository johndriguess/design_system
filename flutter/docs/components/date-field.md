# DsDateField

> Lote: 5 · Código: `lib/src/components/date_field.dart`, `calendar.dart` · Itens NBR 17060: 5.1.1.13, 5.1.1.14, 5.1.2.13, 5.1.2.15

Data **digitada** em `dd/mm/aaaa`, com calendário opcional. Regras comuns a todo campo em [`form.md`](form.md).

| Data | Como |
|---|---|
| Sabida de cor (nascimento, emissão de documento) | Sem calendário. Nascimento: `birthday: true` |
| Próxima de hoje (vencimento, agendamento) | `calendar: true` |
| Período | Dois campos: "Início" e "Fim" |
| Mês e ano (validade de cartão) | `DsTextField`, não este |

```dart
DsDateField(
  label: 'Data de vencimento',
  requiredMessage: 'Informe a data de vencimento',
  firstDate: DateTime.now(),
  calendar: true,
  onChanged: (data) => _vencimento = data,
)
```

| Parâmetro | Regra |
|---|---|
| `help` | Vem antes do formato, que está sempre na ajuda |
| `firstDate`, `lastDate` | Inclusive. Limitam a digitação e o calendário, com mensagem pronta |
| `initialValue` | Pode chegar depois, num cadastro que carrega: o campo acompanha |
| `validator` | Regra a mais, para data que já existe e está no intervalo |
| `onChanged` | `null` enquanto o texto não for uma data |

- **NUNCA** `showDatePicker`: limita o tamanho do texto e a digitação fica escondida.
- Aceita `25/12/2026`, `5/2/2026`, `25122026`, `25-12-2026` e `2026-12-25` colado. Formata ao sair do campo. Ano com dois dígitos é recusado.
- 31/02 é erro mesmo em campo opcional, e o texto continua no campo.
- O valor é um dia, sem hora: compare com `DsDate.compare` e mostre com `DsDate.format`. Para somar dias, `DateTime(d.year, d.month, d.day + n)`, **NUNCA** `add(Duration(days: n))`, que erra na mudança de horário.
- Ao mandar para o servidor, envie só ano, mês e dia.

## Calendário

- Um mês por vez, a partir de domingo. Cada dia é lido inteiro: "sexta-feira, 25 de dezembro de 2026". Hoje é sublinhado e dito.
- **Área de toque:** sete colunas dividem a largura da tela. Abaixo de 336 de largura, cada dia fica com menos de 48 (45,7 em 320), acima dos 44 da WCAG 2.5.5. É a única exceção do pacote, e digitar continua sendo o caminho principal.
- Acima de 200% de texto, o número do dia para de crescer para caber na coluna.

## Critérios de aceite

- [x] Formatos aceitos e recusados; 29/02; intervalo
- [x] Escolher no calendário limpa o erro
- [x] A 320 e 200%, deitada e com teclado
- [ ] Percorrer os dias no TalkBack e no VoiceOver (manual)
