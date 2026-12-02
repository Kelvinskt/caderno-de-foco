import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:caderno_de_foco/main.dart';

Finder campo(String rotulo) => find.byWidgetPredicate(
  (widget) => widget is TextField && widget.decoration?.labelText == rotulo,
);

Future<void> tocar(WidgetTester tester, String texto) async {
  final alvo = find.text(texto);
  await tester.ensureVisible(alvo);
  await tester.tap(alvo);
  await tester.pumpAndSettle();
}

Future<void> cadastro(WidgetTester tester) async {
  await tocar(tester, 'Criar conta');
  await tester.enterText(campo('Nome'), 'Joana Teste');
  await tester.enterText(campo('E-mail'), 'joana@example.com');
  await tester.enterText(campo('Nome de usuário'), 'joana.teste');
  await tester.enterText(campo('Senha'), 'teste123');
  await tester.enterText(campo('Confirmar senha'), 'outra123');
  await tocar(tester, 'Cadastrar');
  expect(find.text('As senhas devem ser iguais.'), findsOneWidget);
  await tester.enterText(campo('Confirmar senha'), 'teste123');
  await tocar(tester, 'Cadastrar');
}

void main() {
  testWidgets('cadastro, login, perfil, edição e logout', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 880));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const CadernoDeFocoApp());
    await cadastro(tester);

    await tester.enterText(campo('Senha'), 'errada');
    await tocar(tester, 'Entrar');
    expect(find.text('Usuário, e-mail ou senha incorretos.'), findsOneWidget);
    expect(tester.widget<TextField>(campo('Senha')).obscureText, isTrue);
    await tester.tap(find.byTooltip('Mostrar senha'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(campo('Senha')).obscureText, isFalse);

    await tester.enterText(campo('E-mail ou usuário'), 'joana@example.com');
    await tester.enterText(campo('Senha'), 'teste123');
    await tocar(tester, 'Entrar');
    await tocar(tester, 'Perfil');
    expect(find.text('@joana.teste'), findsOneWidget);
    await tocar(tester, 'Editar perfil');
    await tester.enterText(campo('Nome'), 'Joana Silva');
    await tester.enterText(campo('Nome de usuário'), 'joana.silva');
    await tester.enterText(campo('Biografia'), 'Estudante de Flutter');
    await tocar(tester, 'Salvar perfil');
    expect(find.text('Joana Silva'), findsOneWidget);
    expect(find.text('@joana.silva'), findsOneWidget);
    expect(find.text('Estudante de Flutter'), findsOneWidget);
    await tocar(tester, 'Sair');
    expect(find.text('Entrar'), findsOneWidget);
    expect(find.text('Editar perfil'), findsNothing);
  });

  testWidgets('recuperação valida e-mail e volta ao login', (tester) async {
    await tester.pumpWidget(const CadernoDeFocoApp());
    await tocar(tester, 'Esqueci minha senha');
    await tester.enterText(campo('E-mail'), 'incorreto');
    await tocar(tester, 'Recuperar senha');
    expect(find.text('E-mail inválido.'), findsOneWidget);
    await tester.enterText(campo('E-mail'), 'joana@example.com');
    await tocar(tester, 'Recuperar senha');
    expect(
      find.textContaining('Solicitação de recuperação realizada'),
      findsOneWidget,
    );
    await tocar(tester, 'Voltar ao login');
    expect(find.text('Entrar'), findsOneWidget);
  });
}
