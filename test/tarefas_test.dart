import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:caderno_de_foco/auth/sessao.dart';
import 'package:caderno_de_foco/pages/caderno_page.dart';

void main() {
  testWidgets('adicionar, concluir e remover atualiza o progresso', (
    tester,
  ) async {
    final sessao = Sessao();
    sessao.cadastrar('Joana Teste', 'joana@example.com', 'joana', 'teste123');
    sessao.entrar('joana', 'teste123');
    await tester.pumpWidget(
      MaterialApp(
        home: CadernoPage(sessao: sessao, tarefas: []),
      ),
    );

    await tester.tap(find.text('Nova tarefa'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Revisar Dart');
    await tester.tap(find.text('Adicionar tarefa'));
    await tester.pumpAndSettle();
    expect(find.text('0 de 1 tarefas concluídas'), findsOneWidget);
    await tester.tap(find.text('Revisar Dart'));
    await tester.pumpAndSettle();
    expect(find.text('1 de 1 tarefas concluídas'), findsOneWidget);

    await tester.tap(find.byTooltip('Remover tarefa'));
    await tester.pumpAndSettle();
    expect(find.text('Revisar Dart'), findsNothing);
    expect(find.text('0 de 0 tarefas concluídas'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    sessao.dispose();
  });
}
