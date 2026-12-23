# DESIGN_SYSTEM.md (Flutter)

> Versão `0.5.0` · Stack: Flutter · Idioma das interfaces: pt-BR
> Conformidade obrigatória: **ABNT NBR 17060:2022**, todos os 37 requisitos, com as recomendações marcadas ✓ em [`docs/NBR17060_CONFORMIDADE.md`](docs/NBR17060_CONFORMIDADE.md).

Este arquivo é escrito para **agentes de IA** que geram telas de app. Princípios, cores, tipografia e microcopy são os mesmos do design system web (`../DESIGN_SYSTEM.md`, no repositório); aqui estão completos para uso no app.

## 0. Como usar

| Termo | Significado |
|---|---|
| **DEVE** / **NUNCA** | Obrigatório / proibido. Violar é um defeito |
| **PREFIRA** | Padrão. Desviar exige motivo escrito |

Ordem de precedência:

1. **ABNT NBR 17060:2022**, requisitos
2. Este documento
3. `BRAND.md` do app
4. O pedido da tarefa

Se o pedido violar **acessibilidade**, implemente a versão conforme e avise: não há exceção. Se violar **estilo**, só com pedido explícito, registrado no `BRAND.md` §6.

**Antes de criar um componente**, veja a §9: se ele existe no pacote, use. Leia a spec em `docs/components/`.

## 1. Princípios

1. **Acessível antes de bonito.**
2. **Conteúdo antes de decoração.** Se pode sair sem perda, remova.
3. **Contenção.** Uma cor de destaque, poucos pesos, poucos níveis.
4. **Previsibilidade.** O mesmo problema tem sempre a mesma solução.

## 2. Tokens

```dart
final ds = DsTheme.of(context);
ds.colors.textSecondary   // cor por intenção
ds.text.base              // estilo de texto
ds.radiusControl          // raio
DsSpace.s4                // espaço
DsMotion.of(context, DsMotion.base) // duração
```

- **DEVE** usar só esses tokens. **NUNCA** `Color(0x…)`, `Colors.*`, `TextStyle(fontSize:)`, `BorderRadius.circular(12)` ou número solto de espaçamento numa tela.
- **NUNCA** leia `DsBrand` (primitivos) num componente.
- **NUNCA** teste `Brightness` para escolher cor. Se faltar um token, proponha o token.
- O app **DEVE** passar os quatro temas de `DsThemes` ao `MaterialApp`: `theme`, `darkTheme`, `highContrastTheme`, `highContrastDarkTheme`.
- **NUNCA** `ColorScheme.fromSeed`: gera cores fora dos contratos de contraste.

A fonte dos valores é o CSS da web (`../tokens/`). Um teste falha se o Dart divergir.

## 3. Cor

| Papel | Token |
|---|---|
| Fundo da tela / card / flutuante / apoio | `bgCanvas` / `bgSurface` / `bgRaised` / `bgMuted` |
| Fundo invertido (tooltip) | `bgInverse` |
| Texto principal / secundário / sobre invertido | `textPrimary` / `textSecondary` / `textInverse` |
| Divisória e contorno de card | `borderSubtle` |
| **Contorno de controle** | `borderControl` |
| Selecionado, ativo | `borderStrong` |
| Borda e sombra do que flutua | `borderFloating` |
| Destaque / texto sobre ele / fundo suave / texto na cor | `accent` / `onAccent` / `accentSubtle` / `accentText` |
| Status (`Danger`, `Warning`, `Success`, `Info`) | `statusX`, `onStatusX`, `statusXSubtle`, `statusXText` |
| Séries de gráfico | `chart1` a `chart8`, em ordem |

- **NUNCA** informe só por cor (5.1.1.18). Status leva ícone ou texto; selecionado leva check, borda ou forma.
- **NUNCA** use `borderSubtle` em controle: não atinge 3:1.
- Uma cor de destaque por tela.
- Dentro de fundo preenchido (`bgInverse`, `accent`, status sólido), envolva com **`DsInverseSurface`**: troca o anel de foco. Ali o botão é `secondary`, nunca `ghost`.
- **Contraste (5.1.1.17):** os pares estão em `DsContrast.pairs`. Todo app **DEVE** ter o teste:

```dart
test('contraste da marca', () => expect(DsContrast.failures(minhaMarca), isEmpty));
```

## 4. Tipografia

| Token | Tamanho | Uso |
|---|---|---|
| `xs` | 12 | Metadados. **NUNCA** corpo, rótulo ou botão |
| `sm` | 14 | Ajuda, legendas, abas, navegação |
| `base` | 16 | Corpo, campos, botões |
| `lg` | 18 | Subseção, leitura longa |
| `xl` | 20 | Seção |
| `xl2` | 24 | Título da tela |
| `xl3` | 30 | Valor em destaque (saldo, total) |
| `xl4` | 36 | Destaque, raro |

- Pesos: 400, `.medium` (500), `.semibold` (600). No máximo 4 tamanhos por tela.
- Valores, datas em coluna e contadores: `.tabular`.
- Valor em destaque (`xl2` ou maior): troque o espaço inseparável do `intl` por espaço comum, `formato.format(v).replaceAll('\u00A0', ' ')`. Com texto grande ele quebra depois de `R$`, e não no meio do número. Passando de R$ 9.999,99, use `xl2` ou menor.
- **Tamanho do texto do aparelho (5.1.2.16):** **NUNCA** `TextScaler.noScaling` nem limite com `clamp`. **NUNCA** altura fixa em volta de texto: use `minHeight`. A tela **DEVE** funcionar a 200% em 320 de largura.
- **NUNCA** corte texto essencial com `ellipsis` sem outro caminho para o texto completo.
- Texto à esquerda. **NUNCA** `TextAlign.justify`.
- Formatos: `R$ 1.234,56`, `30/11/2026`, `14:05`. Use `intl` com `pt_BR`, nunca formatação manual.
- Limite conhecido: o Flutter não aumenta `letterSpacing` junto com o tamanho de fonte do aparelho. A 200%, o espaçamento entre letras fica proporcionalmente menor. O texto continua legível e a norma não pede valor.

## 5. Layout

- Toda tela é um `DsScreen` ou, se for uma lista longa, um `DsListScreen`. **NUNCA** `Scaffold` + `AppBar` à mão.
- Lista longa: busca, ordenação e "Carregar mais". **NUNCA** rolagem infinita.
- Espaços: `DsSpace` (4, 8, 12, 16, 24, 32, 48, 64, 96). Margem lateral da tela: `s4`. Entre campos: `s6`. Entre seções: `s8` ou `s12`.
- Projete para **320 de largura**. Em tablet, limite formulário e texto a `DsSize.formMaxWidth`.
- Todo conteúdo respeita `SafeArea` e continua alcançável com o teclado aberto: tela com campo rola.
- Botão "Voltar" visível em toda tela empilhada (5.1.1.21): o `DsScreen` põe. O gesto do sistema não substitui.
- Navegação principal embaixo, com `DsNavigationShell`: mesmos destinos, na mesma ordem, em todo o app (5.1.1.6).
- Fluxo em etapas: uma `DsScreen` por etapa, com `step` (5.1.1.16).
- Ação principal da tela: largura total, no fim do conteúdo. Ações empilhadas: primária em cima.
- **NUNCA** trave a orientação sem motivo essencial (5.1.2.5).

## 6. Forma e elevação

- Raios: `radiusIndicator` (≤ 4), `radiusControl` (≤ 6), `radiusContainer` (≤ 8). **NUNCA** botão ou campo em pílula.
- Card é `DsCard`: plano, `bgSurface` + borda `borderSubtle`, sem sombra. **NUNCA** card dentro de card.
- Só o que flutua tem sombra: `shadowRaised` (menu) ou `shadowOverlay` (dialog, sheet), sempre com borda `borderFloating`. Sombra dura, sem blur.
- **NUNCA** `elevation` do Material.

## 7. Movimento

- Toda animação usa `DsMotion.of(context, …)`, que zera a duração quando o aparelho pede (5.1.2.1).
- Animação explica mudança de estado. **NUNCA** decora.
- **NUNCA**: carrossel automático, shimmer, elemento pulsando ou piscando, Lottie em loop, parallax, áudio automático (5.1.1.25, 5.1.2.8, 5.1.2.9).
- O spinner é o único loop, e só enquanto se espera uma ação.

## 8. Ícones e imagens

- Uma biblioteca de ícones por app. Ícone = ação ou status, nunca enfeite.
- Ícone sozinho acionável: `DsIconButton`, com `label`.
- Imagem com conteúdo: `semanticLabel`. Decorativa: `excludeFromSemantics: true` (5.1.1.1).
- **NUNCA** imagem de texto, exceto logotipo.

## 9. Componentes

| Componente | Spec | Situação |
|---|---|---|
| `DsButton`, `DsIconButton` | [`button.md`](docs/components/button.md) | ✅ Lote 1 |
| `DsHeading` | [`heading.md`](docs/components/heading.md) | ✅ Lote 1 |
| `DsForm` | [`form.md`](docs/components/form.md) | ✅ Lote 2 |
| `DsTextField` | [`text-field.md`](docs/components/text-field.md) | ✅ Lote 2 |
| `DsCheckbox`, `DsCheckboxGroup`, `DsRadioGroup` | [`checkbox-radio.md`](docs/components/checkbox-radio.md) | ✅ Lote 2 |
| `DsSelect` | [`select.md`](docs/components/select.md) | ✅ Lote 2 |
| `DsSwitch` | [`switch.md`](docs/components/switch.md) | ✅ Lote 2 |
| `DsScreen`, `DsSection` | [`screen.md`](docs/components/screen.md) | ✅ Lote 3 |
| `DsNavigationShell` | [`navigation-shell.md`](docs/components/navigation-shell.md) | ✅ Lote 3 |
| `DsTabs` | [`tabs.md`](docs/components/tabs.md) | ✅ Lote 3 |
| `DsCard` | [`card.md`](docs/components/card.md) | ✅ Lote 3 |
| `DsAlert`, `DsLiveText` | [`alert.md`](docs/components/alert.md) | ✅ Lote 4 |
| `showDsToast` | [`toast.md`](docs/components/toast.md) | ✅ Lote 4 |
| `showDsConfirm`, `showDsSheet` | [`modal.md`](docs/components/modal.md) | ✅ Lote 4 |
| `DsBadge` | [`badge.md`](docs/components/badge.md) | ✅ Lote 4 |
| `DsEmptyState` | [`empty-state.md`](docs/components/empty-state.md) | ✅ Lote 4 |
| `DsLoadable`, `DsSpinner`, `DsSkeleton` | [`loading.md`](docs/components/loading.md) | ✅ Lote 4 |
| `DsSessionTimeout` | [`session-timeout.md`](docs/components/session-timeout.md) | ✅ Lote 4 |
| `DsListScreen`, `DsListItem`, `DsSearchField` | [`list.md`](docs/components/list.md) | ✅ Lote 5 |
| `DsDateField` | [`date-field.md`](docs/components/date-field.md) | ✅ Lote 5 |
| `DsFileField` | [`file-field.md`](docs/components/file-field.md) | ✅ Lote 5 |
| `DsProgressBar` | [`progress-bar.md`](docs/components/progress-bar.md) | ✅ Lote 5 |
| `DsChart` | [`chart.md`](docs/components/chart.md) | ✅ Lote 5 |

Se faltar um componente, use o widget do Flutter com os tokens e as regras da §10. O `DsThemes` já colore os widgets do Material, mas só `AppBar`, `Card`, `Divider` e `Tooltip` seguem a forma do DS.

**Sem equivalente no app:** skip link, breadcrumb e estados que dependem de hover.

## 10. Acessibilidade

### 10.1 Semântica (5.1.4)

- Todo controle expõe **nome, papel, estado e valor**. **NUNCA** `GestureDetector` ou `InkWell` direto numa tela: use o componente.
- O título de nível 1 vem do `DsScreen`. Um `DsSection` por parte da tela, sem pular nível (5.1.1.5).
- Ordem de leitura = ordem visual. Linha que é uma informação só: `MergeSemantics`.
- O nome começa pelo rótulo visível (5.1.1.7). Ação repetida leva o objeto em `semanticContext` (5.1.1.8).
- App em `pt_BR`; trecho em outro idioma em `TextSpan(locale:)` (5.1.1.24).

### 10.2 Toque e foco

- Área de toque **≥ 48x48** em tudo que é acionável (5.1.2.13). Única exceção: os dias do calendário em tela com menos de 336 de largura.
- A ação ocorre ao **soltar**; arrastar para fora cancela.
- Receber foco nunca aciona nem navega (5.1.2.11).
- Foco visível com `DsFocusRing` (5.1.1.15). Sem armadilha: modal sempre tem "Fechar" (5.1.2.14).

### 10.3 Formulários

Todo formulário com envio usa `DsForm` e os campos do pacote, que já cumprem as regras abaixo. **NUNCA** `TextField`, `TextFormField`, `Form.validate()`, `Checkbox`, `Radio`, `Switch`, `DropdownButton` ou `showDatePicker` do Flutter numa tela.

Ordem fixa: **rótulo → ajuda → erro → campo**, um campo por linha (5.1.1.11, 5.1.1.12).

- Rótulo sempre visível, acima do campo. **NUNCA** `hintText` ou rótulo flutuante no lugar dele. Em rádio e checkbox, à direita.
- Campo obrigatório: `requiredMessage`, que também põe "(obrigatório)" no rótulo.
- `type` certo para o dado: define teclado e preenchimento automático (5.1.1.13).
- Formato esperado na ajuda visível (5.1.1.14).
- Valida no envio e, depois, ao sair do campo editado. **NUNCA** a cada tecla, **NUNCA** desabilitando o botão de envio.
- Erro em texto junto ao campo, dizendo como corrigir; o foco vai ao primeiro campo com erro e nada digitado se perde (5.1.2.15).
- **NUNCA** envie ou navegue sozinho ao preencher o último campo, inclusive em código por SMS (5.1.2.10).
- Permitir colar e gerenciador de senhas. Campo de senha com "Mostrar senha".

### 10.4 Retorno e mensagens (5.1.1.20)

- Toda ação tem retorno visível **e** lido pelo leitor de tela.
- Ação concluída: `showDsToast`. Erro ou aviso: `DsAlert`, com `announce: true` se surgiu depois de uma ação. Contagem e resultado: `DsLiveText`.
- **NUNCA** `SnackBar`, `AlertDialog`, `showDialog`, `showModalBottomSheet` ou `Semantics(liveRegion:)` direto numa tela, nem `SemanticsService.announce` (obsoleto e desaconselhado pelo Android).
- Ação sem volta: `showDsConfirm`. Se dá para desfazer, faça e ofereça "Desfazer".
- Carregamento de conteúdo: `DsLoadable`.
- Loading em botão: `loading` + `loadingLabel`.
- Mensagem com ação ("Desfazer") **NUNCA** some sozinha.
- Vibração e som só reforçam.

### 10.5 Gestos e movimento

- Deslizar, arrastar, pinçar e toque longo **DEVEM** ter botão equivalente (5.1.2.12). Deslizar para excluir: também no menu do item.
- Sacudir ou inclinar: alternativa na tela e opção de desligar (5.1.2.2).
- Puxar para atualizar: também um botão "Atualizar".

### 10.6 Tempo, notificações e interrupções

- Sessão com limite de tempo: `DsSessionTimeout` (5.1.2.6). O app guarda o que estava sendo preenchido.
- Peça a permissão de notificação quando ela fizer sentido, nunca na abertura; ofereça a escolha no app (5.1.2.3).
- **NUNCA** modal espontâneo (promoção, avaliação, novidades) durante uma tarefa.

## 11. Texto (pt-BR)

- Linguagem simples, frases curtas, voz ativa. Sem emoji e sem exclamação.
- Botão: verbo no infinitivo + objeto ("Criar fatura"). **NUNCA** "OK", "Enviar", "Saiba mais" sozinhos.
- Caixa de frase, nunca CAIXA ALTA.
- Instrução nunca depende de cor, posição ou forma: "toque em Salvar", não "no botão azul" (5.1.1.19).
- Erro: o que houve + o que fazer. **NUNCA** "Algo deu errado" sozinho.
- Exemplos realistas e brasileiros. **NUNCA** Lorem ipsum.

## 12. Anti-padrões

**NUNCA:** gradiente, blur ou vidro, glow, sombra colorida; roxo/índigo como marca padrão; ícone em círculo colorido como enfeite; borda lateral grossa em card; saudação decorativa no topo; badge sem função; ilustração genérica em tela vazia; modal sobre modal; spinner de tela inteira para atualizar uma parte; ação que só existe em gesto ou toque longo.

## 13. Checklist antes de entregar

- [ ] Só tokens; nenhum valor solto de cor, texto, raio ou espaço
- [ ] Toda imagem e todo ícone acionável com nome; decorativos ignorados pelo leitor
- [ ] Tela em `DsScreen` ou `DsListScreen`; partes em `DsSection`
- [ ] Área de toque ≥ 48x48
- [ ] Funciona em 320 de largura com texto a 200%, sem corte
- [ ] Temas claro, escuro e alto contraste
- [ ] Nada só por cor; nada só por gesto
- [ ] Botão "Voltar" ou "Fechar" visível
- [ ] Formulário: rótulo visível, "(obrigatório)", teclado certo, erro em texto
- [ ] Animação com `DsMotion.of`
- [ ] Teste de widget com as diretrizes:

```dart
testWidgets('acessibilidade da tela', (tester) async {
  final handle = tester.ensureSemantics();
  await tester.pumpWidget(/* MaterialApp com DsThemes e a tela */);
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
  handle.dispose();
});
```
