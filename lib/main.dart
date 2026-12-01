import 'package:flutter/material.dart';

import 'package:appgyroteste/pages/tela_login.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gyro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color.fromARGB(255, 31, 140, 120),
        ),
        useMaterial3: true,
      ),
      // A primeira tela é o login. Depois de entrar, o app vai para o menu.
      home: const TelaLoginPage(),
    );
  }
}