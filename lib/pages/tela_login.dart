import 'package:flutter/material.dart';

import 'api_service.dart';
import 'auth_service.dart';
import 'maquinas_data.dart';
import 'menu_page.dart';
import 'reunioes_data.dart';

/// Tela de login. Deve ser a primeira tela do app.
/// O login e a senha são fornecidos pela empresa: não existe "criar conta".
class TelaLoginPage extends StatefulWidget {
  const TelaLoginPage({super.key});

  @override
  State<TelaLoginPage> createState() => _TelaLoginPageState();
}

class _TelaLoginPageState extends State<TelaLoginPage> {
  final _email = TextEditingController();
  final _senha = TextEditingController();

  bool _carregando = false;
  bool _verSenha = false;
  String? _erro;

  @override
  void dispose() {
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    final email = _email.text.trim();
    final senha = _senha.text;

    if (email.isEmpty || !email.contains('@')) {
      setState(() => _erro = 'Digite o seu e-mail de acesso.');
      return;
    }
    if (senha.isEmpty) {
      setState(() => _erro = 'Digite a sua senha.');
      return;
    }

    setState(() {
      _carregando = true;
      _erro = null;
    });

    try {
      await AuthService.entrar(email, senha);

      // Agora que existe token, busca os dados no banco
      MaquinasRepository.carregar();
      ReunioesRepository.carregar();

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MenuPage()),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _carregando = false;
        _erro = e.mensagem;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _carregando = false;
        _erro = 'Algo deu errado. Tente novamente.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 31, 140, 120),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Image.asset(
                      'assets/img/img02.png',
                      height: 90,
                      width: 90,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Entrar',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Use o login fornecido pela sua empresa.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 24),
                  _campo(
                    _email,
                    'E-mail',
                    Icons.email_outlined,
                    teclado: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 12),
                  _campo(
                    _senha,
                    'Senha',
                    Icons.lock_outline,
                    esconder: !_verSenha,
                    sufixo: IconButton(
                      icon: Icon(
                        _verSenha ? Icons.visibility_off : Icons.visibility,
                        color: Colors.white70,
                      ),
                      onPressed: () => setState(() => _verSenha = !_verSenha),
                    ),
                  ),
                  if (_erro != null) ...[
                    const SizedBox(height: 14),
                    Text(
                      _erro!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.amber,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _carregando ? null : _entrar,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 36, 157, 116),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: _carregando
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Entrar'),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Esqueceu a senha? Fale com o administrador da sua empresa.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _campo(
    TextEditingController controller,
    String rotulo,
    IconData icone, {
    bool esconder = false,
    TextInputType? teclado,
    Widget? sufixo,
  }) {
    return TextField(
      controller: controller,
      obscureText: esconder,
      keyboardType: teclado,
      style: const TextStyle(color: Colors.white),
      cursorColor: Colors.white,
      onSubmitted: (_) => _carregando ? null : _entrar(),
      decoration: InputDecoration(
        labelText: rotulo,
        labelStyle: const TextStyle(color: Colors.white70),
        prefixIcon: Icon(icone, color: Colors.white70),
        suffixIcon: sufixo,
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.white54),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.white),
        ),
      ),
    );
  }
}