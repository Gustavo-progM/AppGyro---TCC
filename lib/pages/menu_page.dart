import 'package:flutter/material.dart';
import 'calendario.dart';
import 'contrato.dart';
import 'chat.dart';
import 'reunioes.dart';
import 'reunioes_data.dart';
import 'maquinas.dart';
import 'maquinas_data.dart';
import 'biblioteca.dart';
import 'perfil.dart';

const Color kBg = Color.fromARGB(255, 31, 140, 120);
const Color kAppBar = Color.fromARGB(255, 8, 76, 65);
const Color kButton = Color.fromARGB(255, 36, 157, 116);
const Color kCard = Color.fromARGB(255, 46, 158, 140);

class MenuPage extends StatelessWidget {
  const MenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kAppBar,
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
              Text('Menu', style: TextStyle(color: Colors.white, fontSize: 14)),
            ],
          ),
        ),
        title: Image.asset('assets/img/img01.png', height: 70, width: 50),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const PerfilPage()),
              );
            },
            icon: const Icon(Icons.person),
            color: Colors.white,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Coluna esquerda: menu fixo
            SizedBox(
              width: 150,
              child: Column(
                children: [
                  _MenuButton(
                    label: 'Biblioteca de Documentos',
                    onTap: () => _go(context, const BibliotecaPage()),
                  ),
                  _MenuButton(
                    label: 'Chat',
                    onTap: () => _go(context, const ChatPage()),
                  ),
                  _MenuButton(
                    label: 'Máquinas',
                    onTap: () => _go(context, const MaquinasPage()),
                  ),
                  _MenuButton(
                    label: 'Calendário Compartilhado',
                    onTap: () => _go(context, const CalendarioPage()),
                  ),
                  _MenuButton(
                    label: 'Reuniões',
                    onTap: () => _go(context, const ReunioesPage()),
                  ),
                  _MenuButton(
                    label: 'Contrato',
                    onTap: () => _go(context, const ContratoPage()),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Coluna direita: cards de status (agora ligados às máquinas)
            Expanded(
              child: ValueListenableBuilder<List<Maquina>>(
                valueListenable: MaquinasRepository.maquinas,
                builder: (context, maquinas, _) {
                  final avisos = maquinas
                      .where((m) => m.status != StatusMaquina.operando)
                      .toList();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Toque no card para abrir a página de máquinas
                      GestureDetector(
                        onTap: () => _go(context, const MaquinasPage()),
                        child: _StatCard(
                          title: 'Maquinas Operando',
                          value:
                              '${MaquinasRepository.operando}/${MaquinasRepository.total}',
                          subtitleIcon: Icons.check_circle,
                          subtitleText:
                              '${MaquinasRepository.emManutencao} em Manutenção',
                          subtitleColor: Colors.greenAccent,
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Toque no card para abrir a página de reuniões
                      ValueListenableBuilder<List<Reuniao>>(
                        valueListenable: ReunioesRepository.reunioes,
                        builder: (context, _, __) {
                          final totalHoje = ReunioesRepository.hoje.length;
                          final proxima = ReunioesRepository.proximaHoje;

                          String subtitulo;
                          if (totalHoje == 0) {
                            subtitulo = 'Nenhuma reunião hoje';
                          } else if (proxima != null) {
                            subtitulo =
                                'Próxima: ${formatarHora(proxima.dataHora)}';
                          } else {
                            subtitulo = 'Todas já realizadas';
                          }

                          return GestureDetector(
                            onTap: () => _go(context, const ReunioesPage()),
                            child: _StatCard(
                              title: 'Reuniões hoje',
                              value: '$totalHoje',
                              subtitleText: subtitulo,
                              subtitleItalic: true,
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 10),
                      _ListCard(
                        items: [
                          for (final m in avisos)
                            _ListItemData(
                              dotColor: m.status == StatusMaquina.parada
                                  ? Colors.redAccent
                                  : Colors.amber,
                              title: m.nome,
                              subtitle: m.avisoMenu,
                            ),
                          const _ListItemData(
                            dotColor: Colors.tealAccent,
                            title: 'Aniversário!',
                            subtitle: 'Aniversário de Edward',
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _go(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => page));
  }
}

// Botão do menu lateral fixo
class _MenuButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _MenuButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 70),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
          decoration: BoxDecoration(
            color: kButton,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

// Card de estatística (Maquinas Operando / Reuniões hoje)
class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData? subtitleIcon;
  final String subtitleText;
  final Color subtitleColor;
  final bool subtitleItalic;

  const _StatCard({
    required this.title,
    required this.value,
    this.subtitleIcon,
    required this.subtitleText,
    this.subtitleColor = Colors.white,
    this.subtitleItalic = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 13)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              if (subtitleIcon != null) ...[
                Icon(subtitleIcon, color: subtitleColor, size: 14),
                const SizedBox(width: 4),
              ],
              Text(
                subtitleText,
                style: TextStyle(
                  color: subtitleColor,
                  fontSize: 12,
                  fontStyle: subtitleItalic ? FontStyle.italic : FontStyle.normal,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Card com lista de avisos/status das máquinas e eventos
class _ListItemData {
  final Color dotColor;
  final String title;
  final String subtitle;

  const _ListItemData({
    required this.dotColor,
    required this.title,
    required this.subtitle,
  });
}

class _ListCard extends StatelessWidget {
  final List<_ListItemData> items;

  const _ListCard({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: items
            .map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: CircleAvatar(radius: 4, backgroundColor: item.dotColor),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            item.subtitle,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}