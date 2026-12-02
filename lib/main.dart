import 'package:flutter/material.dart';

import 'auth/acesso.dart';
import 'auth/sessao.dart';
import 'pages/caderno_page.dart';

void main() => runApp(const CadernoDeFocoApp());

class CadernoDeFocoApp extends StatefulWidget {
  const CadernoDeFocoApp({super.key});

  @override
  State<CadernoDeFocoApp> createState() => _CadernoDeFocoAppState();
}

class _CadernoDeFocoAppState extends State<CadernoDeFocoApp> {
  final _sessao = Sessao();
  final _tarefasPorConta = <String, List<Tarefa>>{};

  @override
  void dispose() {
    _sessao.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Caderno de Foco',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff5f452e)),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: ListenableBuilder(
        listenable: _sessao,
        builder: (context, child) {
          final conta = _sessao.conta;
          if (conta == null) {
            return LoginPage(
              sessao: _sessao,
              aplicativo: 'Caderno de Foco',
              icone: Icons.auto_stories_outlined,
            );
          }
          return CadernoPage(
            key: ValueKey(conta.email),
            sessao: _sessao,
            tarefas: _tarefasPorConta.putIfAbsent(
              conta.email,
              () => [Tarefa('Revisar anotações da última aula')],
            ),
          );
        },
      ),
    );
  }
}
