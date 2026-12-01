// lib/pages/second_page.dart
import 'package:flutter/material.dart';
import 'first_page.dart';

class SecondPage extends StatefulWidget {
  const SecondPage({super.key});

  @override
  State<SecondPage> createState() => _SecondPageState();
}

class _SecondPageState extends State<SecondPage> {
  // Controllers guardam o texto digitado em cada campo
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();

  bool _senhaVisivel = false; // controla mostrar/ocultar senha

  @override
  void dispose() {
    // Sempre limpar os controllers quando a página for destruída
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  void _fazerLogin() {
    final email = _emailController.text;
    final senha = _senhaController.text;

    // Por enquanto só imprime no console — depois entra a lógica do banco
    debugPrint('Email: $email | Senha: $senha');

    // Navega para a próxima página
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const FirstPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 31, 140, 120),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Image.asset(
              'assets/img/img02.png',
              width: 225,
              height: 225,
              fit: BoxFit.contain,
            ),
            TextField(
              controller: _emailController,
              textAlign: TextAlign.center,
              decoration: const InputDecoration(
                labelText: 'Login',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _senhaController,
              textAlign: TextAlign.center,
              obscureText: !_senhaVisivel, // esconde os caracteres
              decoration: InputDecoration(
                labelText: 'Senha',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(
                    _senhaVisivel ? Icons.visibility_off : Icons.visibility,
                  ),
                  onPressed: () {
                    setState(() {
                      _senhaVisivel = !_senhaVisivel;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _fazerLogin,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Entrar'),
            ),
          ],
        ),
      ),
    );
  }
}
