import 'package:flutter/material.dart';

import 'formularios.dart';
import 'sessao.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({
    required this.sessao,
    required this.aplicativo,
    required this.icone,
    super.key,
  });

  final Sessao sessao;
  final String aplicativo;
  final IconData icone;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _chave = GlobalKey<FormState>();
  final _identificador = TextEditingController();
  final _senha = TextEditingController();

  @override
  void dispose() {
    _identificador.dispose();
    _senha.dispose();
    super.dispose();
  }

  void _entrar() {
    if (!_chave.currentState!.validate()) return;
    if (widget.sessao.entrar(_identificador.text, _senha.text)) {
      mostrarFeedback(context, 'Login realizado.');
    } else {
      mostrarFeedback(context, 'Usuário, e-mail ou senha incorretos.');
    }
  }

  Future<void> _abrirCadastro() async {
    final usuario = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => CadastroPage(sessao: widget.sessao)),
    );
    if (!mounted || usuario == null) return;
    _identificador.text = usuario;
    mostrarFeedback(context, 'Cadastro realizado. Entre com sua senha.');
  }

  @override
  Widget build(BuildContext context) {
    return PaginaFormulario(
      titulo: widget.aplicativo,
      chave: _chave,
      campos: [
        Icon(
          widget.icone,
          color: Theme.of(context).colorScheme.primary,
          size: 46,
        ),
        Text(
          'Entre na sua conta',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        TextFormField(
          controller: _identificador,
          decoration: const InputDecoration(labelText: 'E-mail ou usuário'),
          textInputAction: TextInputAction.next,
          autocorrect: false,
          validator: obrigatorio,
        ),
        CampoSenha(
          controller: _senha,
          rotulo: 'Senha',
          validar: obrigatorio,
          aoEnviar: _entrar,
        ),
        FilledButton(onPressed: _entrar, child: const Text('Entrar')),
        TextButton(onPressed: _abrirCadastro, child: const Text('Criar conta')),
        TextButton(
          onPressed: () => Navigator.of(context).push<void>(
            MaterialPageRoute(builder: (_) => const RecuperarSenhaPage()),
          ),
          child: const Text('Esqueci minha senha'),
        ),
      ],
    );
  }
}

class CadastroPage extends StatefulWidget {
  const CadastroPage({required this.sessao, super.key});
  final Sessao sessao;

  @override
  State<CadastroPage> createState() => _CadastroPageState();
}

class _CadastroPageState extends State<CadastroPage> {
  final _chave = GlobalKey<FormState>();
  final _nome = TextEditingController();
  final _email = TextEditingController();
  final _usuario = TextEditingController();
  final _senha = TextEditingController();
  final _confirmacao = TextEditingController();

  @override
  void dispose() {
    for (final campo in [_nome, _email, _usuario, _senha, _confirmacao]) {
      campo.dispose();
    }
    super.dispose();
  }

  void _cadastrar() {
    if (!_chave.currentState!.validate()) return;
    try {
      widget.sessao.cadastrar(
        _nome.text,
        _email.text,
        _usuario.text,
        _senha.text,
      );
      Navigator.of(context).pop(_usuario.text.trim());
    } on FormatException catch (erro) {
      mostrarFeedback(context, erro.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PaginaFormulario(
      titulo: 'Cadastro',
      chave: _chave,
      campos: [
        TextFormField(
          controller: _nome,
          decoration: const InputDecoration(labelText: 'Nome'),
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          validator: obrigatorio,
        ),
        TextFormField(
          controller: _email,
          decoration: const InputDecoration(labelText: 'E-mail'),
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          validator: validarEmail,
        ),
        TextFormField(
          controller: _usuario,
          decoration: const InputDecoration(labelText: 'Nome de usuário'),
          textInputAction: TextInputAction.next,
          validator: validarUsuario,
        ),
        CampoSenha(controller: _senha, rotulo: 'Senha', validar: validarSenha),
        CampoSenha(
          controller: _confirmacao,
          rotulo: 'Confirmar senha',
          validar: (valor) =>
              valor == _senha.text ? null : 'As senhas devem ser iguais.',
          aoEnviar: _cadastrar,
        ),
        FilledButton(onPressed: _cadastrar, child: const Text('Cadastrar')),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Voltar ao login'),
        ),
      ],
    );
  }
}

class RecuperarSenhaPage extends StatefulWidget {
  const RecuperarSenhaPage({super.key});

  @override
  State<RecuperarSenhaPage> createState() => _RecuperarSenhaPageState();
}

class _RecuperarSenhaPageState extends State<RecuperarSenhaPage> {
  final _chave = GlobalKey<FormState>();
  bool _enviada = false;

  void _recuperar() {
    if (!_chave.currentState!.validate()) return;
    setState(() => _enviada = true);
  }

  @override
  Widget build(BuildContext context) {
    return PaginaFormulario(
      titulo: 'Recuperação de senha',
      chave: _chave,
      campos: [
        TextFormField(
          decoration: const InputDecoration(labelText: 'E-mail'),
          keyboardType: TextInputType.emailAddress,
          validator: validarEmail,
          onChanged: (_) {
            if (_enviada) setState(() => _enviada = false);
          },
          onFieldSubmitted: (_) => _recuperar(),
        ),
        FilledButton(
          onPressed: _recuperar,
          child: const Text('Recuperar senha'),
        ),
        if (_enviada)
          Semantics(
            liveRegion: true,
            child: const Text(
              'Solicitação de recuperação realizada em modo de demonstração.',
            ),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Voltar ao login'),
        ),
      ],
    );
  }
}
