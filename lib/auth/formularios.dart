import 'package:flutter/material.dart';

String? obrigatorio(String? valor) {
  return valor == null || valor.trim().isEmpty ? 'Preencha este campo.' : null;
}

String? validarEmail(String? valor) {
  if (obrigatorio(valor) != null) return 'Informe seu e-mail.';
  final formato = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  return formato.hasMatch(valor!.trim()) ? null : 'E-mail inválido.';
}

String? validarUsuario(String? valor) {
  if (obrigatorio(valor) != null) return 'Informe o nome de usuário.';
  final formato = RegExp(r'^[a-zA-Z0-9._]{3,24}$');
  return formato.hasMatch(valor!.trim())
      ? null
      : 'Use 3 a 24 letras, números, pontos ou sublinhados.';
}

String? validarSenha(String? valor) {
  if (valor == null || valor.trim().length < 6) {
    return 'Digite uma senha de pelo menos 6 caracteres.';
  }
  return null;
}

void mostrarFeedback(BuildContext context, String mensagem) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(mensagem)));
}

class CampoSenha extends StatefulWidget {
  const CampoSenha({
    required this.controller,
    required this.rotulo,
    required this.validar,
    this.aoEnviar,
    super.key,
  });

  final TextEditingController controller;
  final String rotulo;
  final FormFieldValidator<String> validar;
  final VoidCallback? aoEnviar;

  @override
  State<CampoSenha> createState() => _CampoSenhaState();
}

class _CampoSenhaState extends State<CampoSenha> {
  bool ocultar = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      validator: widget.validar,
      obscureText: ocultar,
      autocorrect: false,
      enableSuggestions: false,
      textInputAction: widget.aoEnviar == null
          ? TextInputAction.next
          : TextInputAction.done,
      onFieldSubmitted: (_) => widget.aoEnviar?.call(),
      decoration: InputDecoration(
        labelText: widget.rotulo,
        suffixIcon: IconButton(
          tooltip: ocultar ? 'Mostrar senha' : 'Ocultar senha',
          onPressed: () => setState(() => ocultar = !ocultar),
          icon: Icon(
            ocultar ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          ),
        ),
      ),
    );
  }
}

class PaginaFormulario extends StatelessWidget {
  const PaginaFormulario({
    required this.titulo,
    required this.chave,
    required this.campos,
    super.key,
  });

  final String titulo;
  final GlobalKey<FormState> chave;
  final List<Widget> campos;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(titulo)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.all(22),
              child: Form(
                key: chave,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 14,
                  children: campos,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
