import 'package:flutter/foundation.dart';

class Conta {
  const Conta(this.nome, this.email, this.usuario, [this.bio = '']);

  final String nome;
  final String email;
  final String usuario;
  final String bio;
}

class Sessao extends ChangeNotifier {
  final _contas = <String, Conta>{};
  final _senhas = <String, String>{};
  String? _emailAtivo;

  Conta? get conta => _contas[_emailAtivo];

  void cadastrar(String nome, String email, String usuario, String senha) {
    final emailNormalizado = email.trim().toLowerCase();
    final usuarioLimpo = usuario.trim();

    if (_contas.containsKey(emailNormalizado)) {
      throw const FormatException('Já existe uma conta com esse e-mail.');
    }
    _validarUsuarioDisponivel(usuarioLimpo);
    _contas[emailNormalizado] = Conta(
      nome.trim(),
      emailNormalizado,
      usuarioLimpo,
    );
    _senhas[emailNormalizado] = senha;
  }

  bool entrar(String identificador, String senha) {
    final procurar = identificador.trim().toLowerCase();
    for (final conta in _contas.values) {
      final reconhecido =
          conta.email == procurar || conta.usuario.toLowerCase() == procurar;
      if (reconhecido && _senhas[conta.email] == senha) {
        _emailAtivo = conta.email;
        notifyListeners();
        return true;
      }
    }
    return false;
  }

  void editarPerfil(String nome, String usuario, String bio) {
    final atual = conta!;
    final usuarioLimpo = usuario.trim();
    _validarUsuarioDisponivel(usuarioLimpo, excetoEmail: atual.email);
    _contas[atual.email] = Conta(
      nome.trim(),
      atual.email,
      usuarioLimpo,
      bio.trim(),
    );
    notifyListeners();
  }

  void sair() {
    _emailAtivo = null;
    notifyListeners();
  }

  void _validarUsuarioDisponivel(String usuario, {String? excetoEmail}) {
    final existe = _contas.values.any(
      (conta) =>
          conta.email != excetoEmail &&
          conta.usuario.toLowerCase() == usuario.toLowerCase(),
    );
    if (existe) {
      throw const FormatException('Esse nome de usuário já está em uso.');
    }
  }
}
