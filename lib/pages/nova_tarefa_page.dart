import 'package:flutter/material.dart';

import '../auth/formularios.dart';

class NovaTarefaPage extends StatefulWidget {
  const NovaTarefaPage({super.key});

  @override
  State<NovaTarefaPage> createState() => _NovaTarefaPageState();
}

class _NovaTarefaPageState extends State<NovaTarefaPage> {
  final _chave = GlobalKey<FormState>();
  final _titulo = TextEditingController();

  @override
  void dispose() {
    _titulo.dispose();
    super.dispose();
  }

  void _salvar() {
    if (!_chave.currentState!.validate()) return;
    Navigator.of(context).pop(_titulo.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return PaginaFormulario(
      titulo: 'Nova tarefa',
      chave: _chave,
      campos: [
        TextFormField(
          controller: _titulo,
          maxLength: 100,
          decoration: const InputDecoration(
            labelText: 'O que você quer estudar?',
          ),
          validator: obrigatorio,
          onFieldSubmitted: (_) => _salvar(),
        ),
        FilledButton(onPressed: _salvar, child: const Text('Adicionar tarefa')),
      ],
    );
  }
}
