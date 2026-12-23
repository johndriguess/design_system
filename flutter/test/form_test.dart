import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'brand_b.dart';
import 'helpers.dart';

const _payment = [
  DsOption('pix', 'Pix'),
  DsOption('boleto', 'Boleto', description: 'Compensa em até 2 dias úteis'),
  DsOption('cartao', 'Cartão de crédito'),
];

const _banks = [
  DsOption('001', 'Banco do Brasil'),
  DsOption('104', 'Caixa'),
  DsOption('341', 'Itaú'),
];

Widget form(GlobalKey<DsFormState> key) => DsForm(
  key: key,
  children: [
    DsTextField(
      label: 'Nome completo',
      type: DsTextFieldType.personName,
      requiredMessage: 'Informe o nome completo',
    ),
    DsTextField(
      label: 'CPF',
      name: 'cpf',
      help: 'Com ou sem pontuação',
      type: DsTextFieldType.cpf,
      requiredMessage: 'Informe o CPF',
      initialValue: '123.456.789-09',
    ),
    DsTextField(
      label: r'Valor (R$)',
      type: DsTextFieldType.money,
      prefix: r'R$',
    ),
    DsTextField(label: 'Senha', type: DsTextFieldType.password),
    DsTextField(
      label: 'Observação',
      type: DsTextFieldType.multilineText,
      characterLimit: 100,
    ),
    DsSelect(
      label: 'Banco',
      options: _banks,
      requiredMessage: 'Escolha o banco',
    ),
    DsRadioGroup(
      label: 'Forma de pagamento',
      options: _payment,
      requiredMessage: 'Escolha a forma de pagamento',
    ),
    DsCheckboxGroup(
      label: 'Avisos',
      help: 'Escolha quantos quiser',
      options: const [DsOption(1, 'Vencimento'), DsOption(2, 'Pagamento')],
      requiredMessage: 'Escolha ao menos um aviso',
    ),
    DsCheckbox(
      label: 'Li e aceito os termos de uso',
      requiredMessage: 'Aceite os termos para continuar',
    ),
    DsButton(
      label: 'Criar fatura',
      variant: DsButtonVariant.primary,
      onPressed: () => key.currentState!.submit(),
    ),
  ],
);

SemanticsData data(WidgetTester t, Finder f) =>
    t.getSemantics(f).getSemanticsData();

void main() {
  group('diretrizes, com e sem erros', () {
    for (final (name, brand) in [('padrão', const DsBrand()), ('B', brandB)]) {
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        for (final scale in [1.0, 2.0]) {
          testWidgets('marca $name, ${mode.name}, ${scale}x', (t) async {
            setScreen(t, size: const Size(320, 6000), textScale: scale);
            final handle = t.ensureSemantics();
            final key = GlobalKey<DsFormState>();
            await t.pumpWidget(app(form(key), brand: brand, mode: mode));
            await expectGuidelines(t);
            expect(key.currentState!.submit(), isFalse);
            await t.pumpAndSettle();
            expect(find.byIcon(Icons.error_outline), findsNWidgets(5));
            await expectGuidelines(t);
            handle.dispose();
          });
        }
      }
    }
  });

  group('envio', () {
    testWidgets('leva o foco ao 1º erro, sem anúncio duplicado', (t) async {
      setScreen(t);
      final handle = t.ensureSemantics();
      final events = recordAccessibilityEvents(t);
      final key = GlobalKey<DsFormState>();
      await t.pumpWidget(app(form(key)));
      await t.ensureVisible(find.byType(DsButton));
      events.clear();

      await t.tap(find.byType(DsButton));
      await t.pumpAndSettle();

      final node = t.getSemantics(find.byType(TextField).first);
      expect(
        node.getSemanticsData(),
        isSemantics(
          label: 'Nome completo (obrigatório). Erro: Informe o nome completo',
          isTextField: true,
          isFocused: true,
        ),
      );
      final focus = events.where((e) => e['type'] == 'focus');
      expect(focus.single['nodeId'], node.id);
      expect(events.where((e) => e['type'] == 'announce'), isEmpty);
      handle.dispose();
    });

    testWidgets('grupo com erro: foco na legenda, que diz o erro', (t) async {
      setScreen(t);
      final handle = t.ensureSemantics();
      final events = recordAccessibilityEvents(t);
      final key = GlobalKey<DsFormState>();
      await t.pumpWidget(
        app(
          DsForm(
            key: key,
            children: [
              DsRadioGroup(
                label: 'Forma de pagamento',
                options: _payment,
                requiredMessage: 'Escolha a forma de pagamento',
              ),
            ],
          ),
        ),
      );
      key.currentState!.submit();
      await t.pumpAndSettle();
      final legend = find.bySemanticsLabel(
        'Forma de pagamento (obrigatório). Erro: Escolha a forma de pagamento',
      );
      expect(legend, findsOne);
      expect(events.single['type'], 'focus');
      expect(events.single['nodeId'], t.getSemantics(legend).id);
      handle.dispose();
    });

    testWidgets('usa a ordem da tela, mesmo com campo condicional', (t) async {
      final key = GlobalKey<DsFormState>();
      Widget build(bool extra) => app(
        DsForm(
          key: key,
          children: [
            if (extra)
              DsTextField(
                key: const ValueKey('extra'),
                label: 'CNPJ',
                type: DsTextFieldType.cnpj,
                requiredMessage: 'Informe o CNPJ',
              ),
            DsTextField(
              key: const ValueKey('nome'),
              label: 'Nome',
              type: DsTextFieldType.personName,
              requiredMessage: 'Informe o nome',
            ),
          ],
        ),
      );
      await t.pumpWidget(build(false));
      await t.pumpWidget(build(true));
      key.currentState!.submit();
      await t.pumpAndSettle();
      final first = t.widget<TextField>(find.byType(TextField).first);
      expect(first.focusNode!.hasFocus, isTrue);
    });

    testWidgets('válido: devolve true e chama onSaved', (t) async {
      final key = GlobalKey<DsFormState>();
      String? saved;
      await t.pumpWidget(
        app(
          DsForm(
            key: key,
            children: [
              DsTextField(
                label: 'E-mail',
                type: DsTextFieldType.email,
                initialValue: 'ana.souza@exemplo.com.br',
                onSaved: (v) => saved = v,
              ),
            ],
          ),
        ),
      );
      expect(key.currentState!.submit(), isTrue);
      expect(saved, 'ana.souza@exemplo.com.br');
    });

    testWidgets('erro do servidor aparece, recebe foco e some ao corrigir', (
      t,
    ) async {
      final key = GlobalKey<DsFormState>();
      await t.pumpWidget(app(form(key)));
      key.currentState!.showErrors({'cpf': 'Este CPF já tem cadastro'});
      await t.pumpAndSettle();
      expect(find.text('Este CPF já tem cadastro'), findsOne);
      final cpf = find.byType(TextField).at(1);
      expect(t.widget<TextField>(cpf).focusNode!.hasFocus, isTrue);
      await t.enterText(cpf, '98765432100');
      await t.pump();
      expect(find.text('Este CPF já tem cadastro'), findsOne);
      FocusManager.instance.primaryFocus!.unfocus();
      await t.pumpAndSettle();
      expect(find.text('Este CPF já tem cadastro'), findsNothing);
    });

    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'com o teclado aberto, rótulo, erro e campo ficam visíveis (${scale}x)',
        (t) async {
          setScreen(t, textScale: scale);
          final key = GlobalKey<DsFormState>();
          await t.pumpWidget(
            app(
              DsForm(
                key: key,
                children: [
                  for (var i = 1; i <= 8; i++)
                    DsTextField(
                      label: 'Parcela $i',
                      type: DsTextFieldType.integer,
                      initialValue: '1',
                    ),
                  DsTextField(
                    label: 'CPF',
                    type: DsTextFieldType.cpf,
                    requiredMessage: 'Informe o CPF',
                  ),
                ],
              ),
            ),
          );
          key.currentState!.submit();
          await t.pump();
          t.view.viewInsets = const FakeViewPadding(bottom: 300);
          await t.pumpAndSettle();
          const visible = Rect.fromLTRB(0, 0, 320, 340);
          for (final f in [
            find.text('CPF (obrigatório)', findRichText: true),
            find.text('Informe o CPF'),
            find.byType(TextField).last,
          ]) {
            final r = t.getRect(f);
            expect(r.top, greaterThanOrEqualTo(visible.top), reason: '$f');
            expect(r.bottom, lessThanOrEqualTo(visible.bottom), reason: '$f');
          }
        },
      );
    }
  });

  group('DsTextField', () {
    testWidgets('é um nó só: nome, ajuda e valor', (t) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(app(form(GlobalKey<DsFormState>())));
      expect(
        data(t, find.byType(TextField).at(1)),
        isSemantics(
          label: 'CPF (obrigatório). Com ou sem pontuação',
          value: '123.456.789-09',
          isTextField: true,
          hasTapAction: true,
        ),
      );
      // Rótulo e ajuda visíveis não são lidos de novo.
      expect(find.bySemanticsLabel(RegExp('CPF')), findsOne);
      expect(find.bySemanticsLabel(RegExp('sem pontuação')), findsOne);
      handle.dispose();
    });

    testWidgets('digitar não muda o erro; sair do campo, sim', (t) async {
      final key = GlobalKey<DsFormState>();
      await t.pumpWidget(
        app(
          DsForm(
            key: key,
            children: [
              DsTextField(
                label: 'CEP',
                type: DsTextFieldType.cep,
                requiredMessage: 'Informe o CEP',
                validator: (v) => RegExp(r'^\d{5}-?\d{3}$').hasMatch(v!)
                    ? null
                    : 'Informe o CEP com 8 números',
              ),
            ],
          ),
        ),
      );
      final field = find.byType(TextField);

      // Passar pelo campo sem editar não acusa erro.
      await t.tap(field);
      FocusManager.instance.primaryFocus!.unfocus();
      await t.pumpAndSettle();
      expect(find.byIcon(Icons.error_outline), findsNothing);

      await t.enterText(field, '0131');
      await t.pump();
      expect(find.byIcon(Icons.error_outline), findsNothing);
      FocusManager.instance.primaryFocus!.unfocus();
      await t.pumpAndSettle();
      expect(find.text('Informe o CEP com 8 números'), findsOne);
      expect(find.text('0131'), findsOne);

      await t.tap(field);
      await t.enterText(field, '01310100');
      await t.pump();
      expect(find.text('Informe o CEP com 8 números'), findsOne);
      expect(find.text('01310100'), findsOne);
      FocusManager.instance.primaryFocus!.unfocus();
      await t.pumpAndSettle();
      expect(find.byIcon(Icons.error_outline), findsNothing);
      expect(find.text('01310-100'), findsOne);
    });

    test('formatos: com e sem pontuação; incompleto fica intacto', () {
      expect(DsTextFieldType.formatCpf('12345678909'), '123.456.789-09');
      expect(DsTextFieldType.formatCpf('123.456.789-09'), '123.456.789-09');
      expect(DsTextFieldType.formatCpf('1234'), '1234');
      expect(
        DsTextFieldType.formatCnpj('12abc34501de35'),
        '12.ABC.345/01DE-35',
      );
      expect(DsTextFieldType.formatCep('01310100'), '01310-100');
      expect(DsTextFieldType.formatPhone('11912345678'), '(11) 91234-5678');
      expect(DsTextFieldType.formatPhone('1134567890'), '(11) 3456-7890');
      expect(
        DsTextFieldType.formatPhone('+55 11 91234-5678'),
        '(11) 91234-5678',
      );
    });

    testWidgets('colar não é bloqueado nem cortado', (t) async {
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async => call.method == 'Clipboard.getData'
            ? {'text': '123.456.789-09 '}
            : null,
      );
      addTearDown(
        () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      final c = TextEditingController();
      addTearDown(c.dispose);
      await t.pumpWidget(
        app(
          DsTextField(label: 'CPF', type: DsTextFieldType.cpf, controller: c),
        ),
      );
      await t.tap(find.byType(TextField));
      await t.pump();
      await t
          .state<EditableTextState>(find.byType(EditableText))
          .pasteText(SelectionChangedCause.toolbar);
      await t.pump();
      expect(c.text, '123.456.789-09 ');
      FocusManager.instance.primaryFocus!.unfocus();
      await t.pumpAndSettle();
      expect(c.text, '123.456.789-09');
    });

    testWidgets('tocar no rótulo foca; tocar fora fecha o teclado', (t) async {
      await t.pumpWidget(
        app(
          DsForm(
            children: [
              DsTextField(label: 'Quantidade', type: DsTextFieldType.integer),
              const SizedBox(height: 100),
            ],
          ),
        ),
      );
      final node = t.widget<TextField>(find.byType(TextField)).focusNode!;
      await t.tap(find.text('Quantidade', findRichText: true));
      await t.pump();
      expect(node.hasFocus, isTrue);
      await t.tapAt(t.getCenter(find.byType(TextField)) + const Offset(0, 100));
      await t.pump();
      expect(node.hasFocus, isFalse);
    });

    testWidgets('mostrar senha: botão próprio, estado lido', (t) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(
        app(DsTextField(label: 'Senha', type: DsTextFieldType.password)),
      );
      expect(
        data(t, find.byType(TextField)),
        isSemantics(label: 'Senha', isObscured: true),
      );
      await t.tap(find.byType(DsIconButton));
      await t.pump();
      expect(t.widget<TextField>(find.byType(TextField)).obscureText, isFalse);
      expect(
        data(t, find.byType(DsIconButton)),
        isSemantics(label: 'Mostrar senha', isToggled: true),
      );
      handle.dispose();
    });

    testWidgets('limite: não corta, avisa no envio e não fala a cada tecla', (
      t,
    ) async {
      final handle = t.ensureSemantics();
      final key = GlobalKey<DsFormState>();
      await t.pumpWidget(
        app(
          DsForm(
            key: key,
            children: [
              DsTextField(
                label: 'Observação',
                type: DsTextFieldType.multilineText,
                characterLimit: 30,
              ),
            ],
          ),
        ),
      );
      await t.enterText(find.byType(TextField), 'a' * 33);
      await t.pump();
      expect(find.text('3 caracteres acima do limite'), findsOne);
      expect(find.bySemanticsLabel('0 de 30 caracteres'), findsOne);
      await t.pump(const Duration(seconds: 1));
      final spoken = find.bySemanticsLabel('3 caracteres acima do limite');
      expect(data(t, spoken), isSemantics(isLiveRegion: true));
      expect(key.currentState!.submit(), isFalse);
      await t.pumpAndSettle();
      expect(
        find.text('Reduza o texto para até 30 caracteres. Há 3 a mais.'),
        findsOne,
      );
      expect(find.text('a' * 33), findsOne);
      handle.dispose();
    });

    test('teclado e preenchimento automático por tipo', () {
      const t = DsTextFieldType.text;
      expect(t.autocorrect, isTrue);
      for (final (type, keyboard, hints) in [
        (DsTextFieldType.personName, TextInputType.name, [AutofillHints.name]),
        (
          DsTextFieldType.email,
          TextInputType.emailAddress,
          [AutofillHints.email],
        ),
        (
          DsTextFieldType.phone,
          TextInputType.phone,
          [AutofillHints.telephoneNumber],
        ),
        (DsTextFieldType.cep, TextInputType.number, [AutofillHints.postalCode]),
        (DsTextFieldType.cpf, TextInputType.number, <String>[]),
        (DsTextFieldType.cnpj, TextInputType.text, <String>[]),
        (DsTextFieldType.integer, TextInputType.number, <String>[]),
        (
          DsTextFieldType.password,
          TextInputType.text,
          [AutofillHints.password],
        ),
        (
          DsTextFieldType.newPassword,
          TextInputType.text,
          [AutofillHints.newPassword],
        ),
        (
          DsTextFieldType.oneTimeCode,
          TextInputType.number,
          [AutofillHints.oneTimeCode],
        ),
      ]) {
        expect(type.keyboardType, keyboard);
        expect(type.autofillHints, hints);
        expect(type.autocorrect, isFalse);
      }
      // Sem sugestões, o Android trocaria estes teclados pelo de senha.
      expect(DsTextFieldType.email.suggestions, isTrue);
      expect(DsTextFieldType.personName.suggestions, isTrue);
      expect(DsTextFieldType.password.suggestions, isFalse);
    });

    testWidgets('o teclado pedido ao sistema é o do tipo', (t) async {
      await t.pumpWidget(
        app(DsTextField(label: 'E-mail', type: DsTextFieldType.email)),
      );
      await t.showKeyboard(find.byType(TextField));
      final args = t.testTextInput.setClientArgs!;
      expect((args['inputType'] as Map)['name'], 'TextInputType.emailAddress');
      expect(args['enableSuggestions'], isTrue);
      expect(args['autocorrect'], isFalse);
      expect((args['autofill'] as Map)['hints'], [AutofillHints.email]);
    });

    testWidgets('enviar com o campo focado: formata e guarda formatado', (
      t,
    ) async {
      final key = GlobalKey<DsFormState>();
      String? saved;
      await t.pumpWidget(
        app(
          DsForm(
            key: key,
            children: [
              DsTextField(
                label: 'CPF',
                type: DsTextFieldType.cpf,
                onSaved: (v) => saved = v,
              ),
            ],
          ),
        ),
      );
      await t.enterText(find.byType(TextField), '12345678909');
      expect(key.currentState!.submit(), isTrue);
      expect(saved, '123.456.789-09');
    });

    testWidgets('erro do servidor em dois campos não some ao mudar o foco', (
      t,
    ) async {
      final key = GlobalKey<DsFormState>();
      await t.pumpWidget(
        app(
          DsForm(
            key: key,
            children: [
              DsTextField(
                label: 'E-mail',
                name: 'email',
                type: DsTextFieldType.email,
              ),
              DsTextField(label: 'CPF', name: 'cpf', type: DsTextFieldType.cpf),
            ],
          ),
        ),
      );
      await t.enterText(find.byType(TextField).last, '12345678909');
      expect(key.currentState!.submit(), isTrue);
      key.currentState!.showErrors({
        'email': 'Este e-mail já tem cadastro',
        'cpf': 'Este CPF já tem cadastro',
      });
      await t.pumpAndSettle();
      final first = t.widget<TextField>(find.byType(TextField).first);
      expect(first.focusNode!.hasFocus, isTrue);
      expect(find.text('Este e-mail já tem cadastro'), findsOne);
      expect(find.text('Este CPF já tem cadastro'), findsOne);
    });

    testWidgets('reset volta ao texto inicial mesmo após rebuild', (t) async {
      final c = TextEditingController(text: 'Ana');
      addTearDown(c.dispose);
      final key = GlobalKey<DsFormState>();
      Widget build() => app(
        DsForm(
          key: key,
          children: [
            DsTextField(
              label: 'Nome',
              type: DsTextFieldType.personName,
              controller: c,
              characterLimit: 40,
            ),
          ],
        ),
      );
      await t.pumpWidget(build());
      await t.enterText(find.byType(TextField), 'Ana Beatriz');
      await t.pumpWidget(build());
      key.currentState!.reset();
      await t.pump();
      expect(c.text, 'Ana');
      expect(find.bySemanticsLabel('3 de 40 caracteres'), findsOne);
    });

    testWidgets('controller externo, troca de controller e reset', (t) async {
      final a = TextEditingController(text: 'Ana');
      final b = TextEditingController(text: 'Bruno');
      addTearDown(a.dispose);
      addTearDown(b.dispose);
      final key = GlobalKey<DsFormState>();
      Widget build(TextEditingController c) => app(
        DsForm(
          key: key,
          children: [
            DsTextField(
              label: 'Nome',
              type: DsTextFieldType.personName,
              controller: c,
              requiredMessage: 'Informe o nome',
            ),
          ],
        ),
      );
      await t.pumpWidget(build(a));
      await t.pumpWidget(build(b));
      a.text = '';
      await t.pump();
      expect(key.currentState!.submit(), isTrue);
      b.text = '';
      await t.pump();
      expect(key.currentState!.submit(), isFalse);
      await t.pumpAndSettle();
      key.currentState!.reset();
      await t.pump();
      expect(find.byIcon(Icons.error_outline), findsNothing);
      expect(b.text, 'Bruno');
    });
  });

  group('DsCheckbox e grupos', () {
    testWidgets('checkbox: um nó, linha inteira toca, erro some ao marcar', (
      t,
    ) async {
      final handle = t.ensureSemantics();
      final key = GlobalKey<DsFormState>();
      await t.pumpWidget(
        app(
          DsForm(
            key: key,
            children: [
              DsCheckbox(
                label: 'Aceito os termos',
                description: 'Leia os termos no fim da tela',
                requiredMessage: 'Aceite os termos para continuar',
              ),
            ],
          ),
        ),
      );
      key.currentState!.submit();
      await t.pumpAndSettle();
      final node = find.bySemanticsLabel(RegExp('^Aceito os termos'));
      expect(
        data(t, node),
        isSemantics(
          label:
              'Aceito os termos (obrigatório). '
              'Erro: Aceite os termos para continuar. '
              'Leia os termos no fim da tela',
          hasCheckedState: true,
          isChecked: false,
          hasTapAction: true,
        ),
      );
      await t.tapAt(t.getRect(node).centerRight - const Offset(4, 0));
      await t.pumpAndSettle();
      expect(find.byIcon(Icons.error_outline), findsNothing);
      expect(
        data(t, find.bySemanticsLabel(RegExp('^Aceito'))),
        isSemantics(isChecked: true),
      );
      expect(key.currentState!.submit(), isTrue);
      handle.dispose();
    });

    testWidgets('rádio: papel, estado, linha inteira e setas', (t) async {
      final handle = t.ensureSemantics();
      String? chosen;
      await t.pumpWidget(
        app(
          DsRadioGroup(
            label: 'Forma de pagamento',
            options: _payment,
            onChanged: (v) => chosen = v,
          ),
        ),
      );
      final boleto = find.bySemanticsLabel(RegExp('^Boleto'));
      expect(
        data(t, boleto),
        isSemantics(
          label: 'Boleto\nCompensa em até 2 dias úteis',
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: false,
        ),
      );
      await t.tapAt(t.getRect(boleto).centerRight - const Offset(4, 0));
      await t.pump();
      expect(chosen, 'boleto');
      expect(data(t, boleto), isSemantics(isChecked: true));

      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.pump();
      expect(chosen, 'cartao');
      handle.dispose();
    });

    testWidgets('rebuild com o mesmo valor inicial não apaga escolhas', (
      t,
    ) async {
      final key = GlobalKey<DsFormState>();
      Set<String>? saved;
      Widget build() => app(
        DsForm(
          key: key,
          children: [
            DsCheckboxGroup(
              label: 'Avisos',
              // ignore: prefer_const_literals_to_create_immutables
              initialValue: {'antes'},
              options: const [
                DsOption('antes', 'Antes'),
                DsOption('dia', 'No dia'),
              ],
              onSaved: (v) => saved = v,
            ),
          ],
        ),
      );
      await t.pumpWidget(build());
      await t.tap(find.text('No dia', findRichText: true));
      await t.pumpWidget(build());
      key.currentState!.submit();
      expect(saved, {'antes', 'dia'});
    });

    testWidgets('grupo de checkbox acumula escolhas', (t) async {
      Set<int>? chosen;
      await t.pumpWidget(
        app(
          DsCheckboxGroup(
            label: 'Avisos',
            options: const [
              DsOption(1, 'Vencimento'),
              DsOption(2, 'Pagamento'),
            ],
            onChanged: (v) => chosen = v,
          ),
        ),
      );
      await t.tap(find.text('Vencimento', findRichText: true));
      await t.pump();
      await t.tap(find.text('Pagamento', findRichText: true));
      await t.pump();
      expect(chosen, {1, 2});
      await t.tap(find.text('Vencimento', findRichText: true));
      expect(chosen, {2});
    });
  });

  group('DsSelect', () {
    Widget select({String? required, ValueChanged<String?>? onChanged}) => app(
      DsSelect(
        label: 'Banco',
        options: _banks,
        initialValue: '104',
        requiredMessage: required,
        onChanged: onChanged,
      ),
    );

    testWidgets('botão com nome e valor; abre, escolhe e devolve o foco', (
      t,
    ) async {
      final handle = t.ensureSemantics();
      final events = recordAccessibilityEvents(t);
      String? chosen;
      await t.pumpWidget(
        select(required: 'Escolha o banco', onChanged: (v) => chosen = v),
      );
      final button = find.bySemanticsLabel('Banco (obrigatório)');
      expect(
        data(t, button),
        isSemantics(isButton: true, value: 'Caixa', hasTapAction: true),
      );
      // O motor avisa onde o leitor está; o Navigator devolve ao fechar.
      final nodeId = t.getSemantics(button).id;
      await t.binding.defaultBinaryMessenger.handlePlatformMessage(
        SystemChannels.accessibility.name,
        SystemChannels.accessibility.codec.encodeMessage({
          'type': 'didGainFocus',
          'nodeId': nodeId,
        }),
        (_) {},
      );
      await t.tap(button);
      await t.pumpAndSettle();
      expect(find.bySemanticsLabel('Fechar'), findsOne);
      expect(find.text('Nenhuma'), findsNothing);
      expect(
        data(t, find.bySemanticsLabel('Caixa')),
        isSemantics(isSelected: true, isButton: true),
      );
      await expectGuidelines(t);
      events.clear();
      await t.tap(find.text('Itaú'));
      await t.pumpAndSettle();
      expect(chosen, '341');
      await t.pump(const Duration(seconds: 1));
      expect(data(t, button), isSemantics(value: 'Itaú'));
      expect(t.getSemantics(button).id, nodeId);
      final focus = events.where((e) => e['type'] == 'focus').single;
      expect(focus['nodeId'], t.getSemantics(button).id);
      handle.dispose();
    });

    testWidgets('última opção fica acima da barra do sistema', (t) async {
      setScreen(t, size: const Size(320, 400));
      t.view.padding = const FakeViewPadding(bottom: 48);
      t.view.viewPadding = const FakeViewPadding(bottom: 48);
      await t.pumpWidget(
        app(
          DsSelect(
            label: 'Parcelas',
            options: [for (var i = 1; i <= 12; i++) DsOption(i, '$i vezes')],
          ),
        ),
      );
      await t.tap(find.text('Selecione'));
      await t.pumpAndSettle();
      await t.drag(find.text('3 vezes'), const Offset(0, -2000));
      await t.pumpAndSettle();
      expect(
        t.getRect(find.text('12 vezes')).bottom,
        lessThanOrEqualTo(400 - 48),
      );
    });

    testWidgets('opcional permite limpar; fechar não muda nada', (t) async {
      final changes = <String?>[];
      await t.pumpWidget(select(onChanged: changes.add));
      await t.tap(find.text('Caixa'));
      await t.pumpAndSettle();
      await t.tap(find.byIcon(Icons.close));
      await t.pumpAndSettle();
      expect(changes, isEmpty);
      await t.tap(find.text('Caixa'));
      await t.pumpAndSettle();
      await t.tap(find.text('Nenhuma'));
      await t.pumpAndSettle();
      expect(changes, [null]);
      expect(find.text('Selecione'), findsOne);
    });

    testWidgets('teclado: percorrer as opções não fecha; Esc fecha', (t) async {
      final changes = <String?>[];
      await t.pumpWidget(select(onChanged: changes.add));
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      for (var i = 0; i < 3; i++) {
        await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await t.pumpAndSettle();
      }
      expect(find.byIcon(Icons.close), findsOne);
      expect(changes, isEmpty);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(find.byIcon(Icons.close), findsNothing);
      expect(changes, isEmpty);
    });
  });

  group('DsSwitch', () {
    testWidgets('estado lido, salvando ignora toque, erro em região viva', (
      t,
    ) async {
      final handle = t.ensureSemantics();
      var changes = 0;
      Widget build({bool saving = false, String? error}) => app(
        DsSwitch(
          label: 'Avisos de vencimento',
          value: true,
          saving: saving,
          error: error,
          onChanged: (_) => changes++,
        ),
      );
      await t.pumpWidget(build());
      final node = find.bySemanticsLabel(RegExp('^Avisos'));
      expect(
        data(t, node),
        isSemantics(hasToggledState: true, isToggled: true, hasTapAction: true),
      );
      await t.tap(node);
      expect(changes, 1);
      await t.pumpWidget(build(saving: true));
      await t.tap(node);
      expect(changes, 1);
      await t.pumpWidget(
        build(error: 'Não foi possível salvar. Tente de novo.'),
      );
      expect(
        data(t, find.bySemanticsLabel(RegExp('^Erro: Não foi'))),
        isSemantics(isLiveRegion: true),
      );
      handle.dispose();
    });

    testWidgets('dentro de DsForm é recusado', (t) async {
      await t.pumpWidget(
        app(
          DsForm(
            children: [
              DsSwitch(label: 'Avisos', value: true, onChanged: (_) {}),
            ],
          ),
        ),
      );
      expect(t.takeException(), isAssertionError);
    });
  });
}
