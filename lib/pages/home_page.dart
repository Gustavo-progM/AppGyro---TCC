// lib/pages/home_page.dart
import 'package:flutter/material.dart';
import 'login.dart'; // importa a nova página

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 31, 140, 120),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/img/img01.png',
              width: 250,
              height: 250,
            ),
            const SizedBox(height: 20), // espaçamento
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SecondPage()),
                );
              },
              child: const Text(
                'AppGyro',
                style: TextStyle(
                  fontSize: 34,

                ),
                ),
            ),
          ],
        ),
      ),
    );
  }
}