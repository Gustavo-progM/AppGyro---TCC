import 'package:flutter/material.dart';
import 'menu_page.dart';
import 'calendario.dart';
import 'contrato.dart';

class PerfilPage extends StatelessWidget {
  const PerfilPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 31, 140, 120),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 8, 76, 65),
        centerTitle: true,
        leadingWidth: 70,
        leading: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const MenuPage()),
            );
          },
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.menu, color: Colors.white, size: 22),
              Text(
                'Menu',
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
            ],
          ),
        ),
        title: Image.asset(
          'assets/img/img01.png', 
          height: 50, 
          width: 50,
          ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.person),
            color: Colors.white,
          ),
        ],
      ),
        body: Container(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Image.asset(
                'assets/img/img01.png',
                height: 125,
                width: 125,
              ),
            Text(
              'ADM',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            Container(
              padding: EdgeInsets.all(20),
              margin: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              decoration: BoxDecoration(
                color: Color(0xFFDFF5E1),
                borderRadius: BorderRadius.circular(10),
              ),
              
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'INFORMAÇÕES DE CONTATO',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10,),
                  Row(
                    children: [
                      Icon(Icons.email_outlined),
                      SizedBox(width: 8),
                      Text(
                        'ADM'
                      ),
                    ],
                  ),
                  const SizedBox(height: 10,),
                  Row(
                    children: [
                      Icon(Icons.phone_outlined),
                      SizedBox(width: 8,),
                      Text(
                        '+55 11 98765-4321',
                      )
                    ],
                  )
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.all(20),
              margin: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              decoration: BoxDecoration(
                color: Color(0xFFDFF5E1),
                borderRadius: BorderRadius.circular(10),
              ),
              
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'INFORMAÇÕES DA EMPRESA',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10,),
                  Row(
                    children: [
                      Icon(Icons.view_in_ar_rounded),
                      SizedBox(width: 8),
                      Text(
                        'DEPARTAMENTO : ADMINISTRATIVO'
                      ),
                    ],
                  ),
                  const SizedBox(height: 10,),
                  Row(
                    children: [
                      Icon(Icons.credit_card_rounded),
                      SizedBox(width: 8,),
                      Text(
                        'ID DE FUNCIONÁRIO: ADM02',
                      ),
                    ],
                  ),
                  const SizedBox(height: 10,),
                  Row(
                    children: [
                      Icon(Icons.calendar_month_rounded),
                      SizedBox(width: 8,),
                      Text(
                        'DATA DE EMISSÃO: 25/08/2026'
                      ),
                    ],
                  ),
                ],
              ),
            ),
              Container(
                padding: EdgeInsets.all(20),
                margin: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                decoration: BoxDecoration(
                  color: Color(0xFFDFF5E1),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'ACESSO RAPIDO',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold
                      ),
                    ),

                    const SizedBox(height: 10,),
                    Row(
                      children: [
                        InkWell(
                          onTap: (){
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder:(context) => const ContratoPage()),
                            );
                          },
                          child: const Icon(Icons.assessment_outlined),
                        ),
                        const SizedBox(width: 8,),
                        const Text('CONTRATO'),
                      ],
                    ),

                    const SizedBox(height: 10,),
                    Row(
                      children: [
                        InkWell(
                          onTap: (){
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder:(context) => const CalendarioPage()),
                            );
                          },
                          child: const Icon(Icons.calendar_month_outlined),
                        ),
                        const SizedBox(width: 8,),
                        const Text('AGENDA'),
                      ],
                    ),
                  ],
                ),
              )
            ],
          ),
        ),

    );
  }
}
