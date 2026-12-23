# DsForm

> Lote: 2 · Código: `lib/src/form/` · Itens NBR 17060: 5.1.1.5, 5.1.1.11, 5.1.1.12, 5.1.1.14, 5.1.2.10, 5.1.2.15

Contêiner de **todo** formulário com botão de envio. Coloca um campo por linha, valida, leva o foco ao erro e liga o preenchimento automático.

```dart
final _form = GlobalKey<DsFormState>();

DsScreen(
  title: 'Cadastro',
  children: [
    DsForm(
      key: _form,
      children: [
        DsTextField(
          label: 'CPF',
          name: 'cpf',
          help: 'Com ou sem pontuação',
          type: DsTextFieldType.cpf,
          requiredMessage: 'Informe o CPF',
          controller: _cpf,
        ),
        DsButton(
          label: 'Salvar cadastro',
          variant: DsButtonVariant.primary,
          fullWidth: true,
          onPressed: () {
            if (_form.currentState!.submit()) salvar();
          },
        ),
      ],
    ),
  ],
)
```

**NUNCA** ponha em `ListView`: campo fora da tela não existe ali e escaparia da validação. O `DsScreen` já rola e mantém tudo montado: não ponha outra rolagem dentro dele.

## Anatomia do campo

```
Rótulo (obrigatório)
Texto de ajuda
⚠ Mensagem de erro
[ controle ]
```

A ordem é a de leitura. O erro fica acima para o teclado do aparelho não cobrir.

## O que todo campo aceita

| Parâmetro | Regra |
|---|---|
| `label` | Sempre visível. Substantivo curto: "CPF" |
| `help` | Formato, exemplo ou restrição |
| `requiredMessage` | Torna obrigatório **e** é a mensagem quando vazio: "Informe o CPF". Não existe obrigatório sem mensagem |
| `validator` | Regra do app. Recebe o valor e devolve a mensagem ou `null` |
| `name` | Só para erro vindo do servidor |
| `initialValue`, `onChanged`, `onSaved`, `enabled` | Como no Flutter. **PREFIRA** não desabilitar |

## Validação

| Momento | O que acontece |
|---|---|
| Digitando | Nada muda, nem erro que já estava na tela |
| Ao sair do campo, se foi editado | Valida só aquele campo |
| Ao mudar uma escolha (checkbox, rádio, select) | Se já havia erro, valida de novo |
| `submit()` | Valida tudo. Com erro: devolve `false`, rola até o primeiro na ordem da tela e leva o foco do teclado e do leitor de tela |

Erro do servidor:

```dart
_form.currentState!.showErrors({
  'cpf': 'Este CPF já tem cadastro. Entre na sua conta ou use outro',
});
```

Erro que não é de um campo (sem conexão, servidor fora): `DsAlert(tone: DsTone.danger, announce: true)` logo acima do botão de envio. Apague-o no começo do novo envio, para a mesma mensagem ser dita de novo.

`reset()` volta tudo ao valor inicial.

## Mensagens

| Situação | Escreva | Não escreva |
|---|---|---|
| Vazio | "Informe o CPF" | "Campo obrigatório" |
| Formato | "Informe o CEP com 8 números" | "CEP inválido" |
| Regra | "Este e-mail já tem cadastro. Entre na sua conta" | "Erro 409" |
| Login | "E-mail ou senha incorretos" | "Senha incorreta" |

## Acessibilidade

- Android e iOS não recebem do Flutter os estados "obrigatório" e "inválido". Por isso os dois entram no nome lido, com a ajuda no fim: "CPF (obrigatório). Erro: Informe o CPF. Com ou sem pontuação". É um nó só, sem repetição.
- O erro não é anunciado além do foco. **NUNCA** chame `Form.validate()` do Flutter junto: ele anuncia por conta própria e o leitor fala duas vezes.
- O envio é sempre por botão. Nada envia nem navega ao preencher (5.1.2.10).

## Critérios de aceite

- [x] Quatro diretrizes do Flutter, com e sem erros, nos dois temas, nas duas marcas, a 100% e 200%, em 320 de largura
- [x] Foco no primeiro erro da tela, uma vez, sem anúncio duplicado
- [x] Com o teclado aberto, rótulo, erro e campo ficam visíveis
- [ ] Foco após o erro com TalkBack e VoiceOver em aparelho real (manual)
