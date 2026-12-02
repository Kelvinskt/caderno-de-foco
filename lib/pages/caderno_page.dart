import 'package:flutter/material.dart';

import '../auth/formularios.dart';
import '../auth/perfil.dart';
import '../auth/sessao.dart';
import 'nova_tarefa_page.dart';

class Tarefa {
  Tarefa(this.titulo);
  final String titulo;
  bool concluida = false;
}

class CadernoPage extends StatefulWidget {
  const CadernoPage({required this.sessao, required this.tarefas, super.key});

  final Sessao sessao;
  final List<Tarefa> tarefas;

  @override
  State<CadernoPage> createState() => _CadernoPageState();
}

class _CadernoPageState extends State<CadernoPage> {
  int _aba = 0;

  Future<void> _adicionarTarefa() async {
    final titulo = await Navigator.of(
      context,
    ).push<String>(MaterialPageRoute(builder: (_) => const NovaTarefaPage()));
    if (!mounted || titulo == null) return;
    setState(() => widget.tarefas.add(Tarefa(titulo)));
    mostrarFeedback(context, 'Tarefa adicionada.');
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.tarefas.length;
    final concluidas = widget.tarefas
        .where((tarefa) => tarefa.concluida)
        .length;
    final cores = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(_aba == 0 ? 'Caderno de Foco' : 'Meu perfil')),
      body: _aba == 1
          ? PerfilConta(sessao: widget.sessao)
          : SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 96),
                    children: [
                      Card(
                        color: cores.primaryContainer,
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: 10,
                            children: [
                              Text(
                                'Plano de estudos',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall,
                              ),
                              Text('$concluidas de $total tarefas concluídas'),
                              LinearProgressIndicator(
                                value: total == 0 ? 0 : concluidas / total,
                                semanticsLabel: 'Progresso das tarefas',
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (total == 0)
                        const ListTile(
                          title: Text('Adicione sua primeira tarefa.'),
                        ),
                      for (final tarefa in widget.tarefas)
                        Card(
                          key: ObjectKey(tarefa),
                          child: CheckboxListTile(
                            secondary: IconButton(
                              tooltip: 'Remover tarefa',
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () {
                                setState(() => widget.tarefas.remove(tarefa));
                                mostrarFeedback(context, 'Tarefa removida.');
                              },
                            ),
                            value: tarefa.concluida,
                            title: Text(
                              tarefa.titulo,
                              style: TextStyle(
                                decoration: tarefa.concluida
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            onChanged: (valor) {
                              setState(() => tarefa.concluida = valor ?? false);
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
      floatingActionButton: _aba == 0
          ? FloatingActionButton.extended(
              onPressed: _adicionarTarefa,
              icon: const Icon(Icons.add),
              label: const Text('Nova tarefa'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _aba,
        onDestinationSelected: (aba) => setState(() => _aba = aba),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.checklist), label: 'Estudos'),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
