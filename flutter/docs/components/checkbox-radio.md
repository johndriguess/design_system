# DsCheckbox, DsCheckboxGroup, DsRadioGroup

> Lote: 2 · Código: `lib/src/components/checkbox.dart`, `radio_group.dart` · Itens NBR 17060: 5.1.1.4, 5.1.1.11, 5.1.1.17, 5.1.1.18, 5.1.2.13

Regras comuns a todo campo em [`form.md`](form.md).

| Componente | Use para |
|---|---|
| `DsCheckbox` | Aceite ou opção independente, que vale **ao enviar** |
| `DsCheckboxGroup` | Zero ou mais opções, até umas 10 |
| `DsRadioGroup` | Exatamente uma, entre 2 e 5 opções |
| ❌ `DsSwitch` | Efeito imediato, fora de formulário |
| ❌ `DsSelect` | 6 opções ou mais |

```dart
DsRadioGroup(
  label: 'Forma de pagamento',
  requiredMessage: 'Escolha a forma de pagamento',
  options: const [
    DsOption('pix', 'Pix'),
    DsOption('boleto', 'Boleto', description: 'Compensa em até 2 dias úteis'),
  ],
  onChanged: (v) => _pagamento = v,
)
```

- Rótulo à **direita**. A linha inteira é a área de toque, com 48 no mínimo.
- Marcado muda preenchimento **e** forma (check ou ponto), nunca só a cor.
- **NUNCA** pré-marque consentimento.
- **NUNCA** ponha link dentro do rótulo: use um botão abaixo ("Ler os termos").

## Leitor de tela

| Nó | Lido |
|---|---|
| Legenda do grupo | Rótulo, obrigatório, erro e ajuda, antes das opções |
| Opção | Rótulo, descrição, papel e estado |

Com erro no envio, o foco vai à legenda do grupo.

Teclado: Tab entra no grupo de rádio uma vez e as setas mudam a opção. No grupo de checkbox, Tab passa por cada um.

## Critérios de aceite

- [x] Um nó por opção, com papel e estado; linha inteira toca
- [x] Setas no rádio
- [x] O erro some ao marcar
