import 'package:flutter/material.dart';

import 'formularios.dart';
import 'sessao.dart';

class PerfilConta extends StatelessWidget {
  const PerfilConta({required this.sessao, super.key});

  final Sessao sessao;

  @override
  Widget build(BuildContext context) {
    final conta = sessao.conta!;
    final cores = Theme.of(context).colorScheme;
    final partes = conta.nome.split(RegExp(r'\s+'));
    final iniciais = partes
        .take(2)
        .map((parte) => parte.characters.first.toUpperCase())
        .join();
    final usuario = conta.usuario;

    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 40,
                    backgroundColor: cores.primaryContainer,
                    foregroundColor: cores.onPrimaryContainer,
                    child: Text(iniciais, style: const TextStyle(fontSize: 26)),
                  ),
                ),
                Text(
                  conta.nome,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                Text('@$usuario', textAlign: TextAlign.center),
                Text(
                  conta.bio.isEmpty ? 'Sem descrição.' : conta.bio,
                  textAlign: TextAlign.center,
                ),
                FilledButton.tonalIcon(
                  onPressed: () async {
                    final salvo = await Navigator.of(context).push<bool>(
                      MaterialPageRoute(
                        builder: (_) => EditarPerfilPage(sessao: sessao),
                      ),
                    );
                    if (salvo == true && context.mounted) {
                      mostrarFeedback(context, 'Dados atualizados.');
                    }
                  },
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Editar perfil'),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    sessao.sair();
                    mostrarFeedback(context, 'Você saiu da conta.');
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text('Sair'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class EditarPerfilPage extends StatefulWidget {
  const EditarPerfilPage({required this.sessao, super.key});
  final Sessao sessao;

  @override
  State<EditarPerfilPage> createState() => _EditarPerfilPageState();
}

class _EditarPerfilPageState extends State<EditarPerfilPage> {
  final _chave = GlobalKey<FormState>();
  late final TextEditingController _nome;
  late final TextEditingController _usuario;
  late final TextEditingController _bio;

  @override
  void initState() {
    super.initState();
    final conta = widget.sessao.conta!;
    _nome = TextEditingController(text: conta.nome);
    _usuario = TextEditingController(text: conta.usuario);
    _bio = TextEditingController(text: conta.bio);
  }

  @override
  void dispose() {
    _nome.dispose();
    _usuario.dispose();
    _bio.dispose();
    super.dispose();
  }

  void _salvar() {
    if (!_chave.currentState!.validate()) return;
    try {
      widget.sessao.editarPerfil(_nome.text, _usuario.text, _bio.text);
      Navigator.of(context).pop(true);
    } on FormatException catch (erro) {
      mostrarFeedback(context, erro.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PaginaFormulario(
      titulo: 'Editar perfil',
      chave: _chave,
      campos: [
        TextFormField(
          controller: _nome,
          decoration: const InputDecoration(labelText: 'Nome'),
          textInputAction: TextInputAction.next,
          validator: obrigatorio,
        ),
        TextFormField(
          controller: _usuario,
          decoration: const InputDecoration(labelText: 'Nome de usuário'),
          textInputAction: TextInputAction.next,
          validator: validarUsuario,
        ),
        TextFormField(
          controller: _bio,
          decoration: const InputDecoration(labelText: 'Biografia'),
          maxLines: 3,
          maxLength: 140,
        ),
        FilledButton(onPressed: _salvar, child: const Text('Salvar perfil')),
      ],
    );
  }
}
