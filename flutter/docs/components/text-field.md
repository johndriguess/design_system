# DsTextField

> Lote: 2 · Código: `lib/src/components/text_field.dart`, `text_field_type.dart` · Itens NBR 17060: 5.1.1.4, 5.1.1.13, 5.1.1.14, 5.1.1.15, 5.1.2.15, 5.1.2.16

Regras comuns a todo campo em [`form.md`](form.md).

## Tipo do dado

`type` é obrigatório: define teclado, preenchimento automático, correção e formatação.

| Tipo | Teclado | Preenchimento automático | Ao sair do campo |
|---|---|---|---|
| `text` | texto | — | — |
| `multilineText` | texto, várias linhas | — | — |
| `personName` | nome | nome | — |
| `email` | e-mail | e-mail | — |
| `phone` | telefone | telefone | `(11) 91234-5678` |
| `cep` | numérico | CEP | `01310-100` |
| `cpf` | numérico | — | `123.456.789-09` |
| `cnpj` | texto, maiúsculas (pode ter letras) | — | `12.ABC.345/01DE-35` |
| `money` | decimal | — | — |
| `integer` | numérico | — | — |
| `password` / `newPassword` | texto, oculto | senha atual / nova | — |
| `oneTimeCode` | numérico | código por SMS | — |
| `search` | texto, tecla buscar | — | — |

Outro dado: crie um `DsTextFieldType(...)` no app.

- A formatação acontece **ao sair** ou no envio, nunca durante a digitação. Valor incompleto fica como está.
- Aceite com e sem pontuação. **NUNCA** bloqueie colar.
- `DsTextFieldType` formata, **não valida**: dígito do CPF é regra do app.
- Código por SMS: um campo só, **NUNCA** seis caixas.
- **NUNCA** envie sozinho ao completar o código.

## Parâmetros próprios

| Parâmetro | Regra |
|---|---|
| `prefix`, `suffix` | Unidade ("R$"). Não é lida: repita no rótulo, "Valor (R$)" |
| `action` | Um `DsIconButton` ao lado do campo. Data e busca já têm os seus: `DsDateField`, `DsSearchField` |
| `characterLimit` | Mostra "120 de 500 caracteres". Passar é erro no envio; nada é cortado. O leitor só ouve a contagem perto do fim e com a digitação parada |
| `readOnly` | Valor que se lê e copia. Prefira a desabilitar |
| `controller`, `focusNode` | Opcionais |

Não existe texto de exemplo dentro do campo: ele some ao digitar. Use `help`.

## Estados

| Estado | Visual | Leitor de tela |
|---|---|---|
| Padrão | Borda `borderControl` | Nome, ajuda, valor e "campo de texto" |
| Foco | Anel de 2px | — |
| Erro | Borda de 2px `statusDanger`, ícone e mensagem | "Erro: …" no nome |
| Só leitura | Fundo `bgMuted` | Lido e copiável |

Senha tem o botão "Mostrar senha" ao lado, com rótulo fixo e estado ligado ou desligado.

## Critérios de aceite

- [x] Um nó só, com nome, ajuda e valor
- [x] Digitar não muda o erro; sair do campo, sim; nada digitado se perde
- [x] Colar funciona
- [x] Teclado e preenchimento automático de cada tipo
- [ ] Gerenciador de senhas e código por SMS em aparelho real (manual)
