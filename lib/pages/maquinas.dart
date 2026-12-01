import 'package:flutter/material.dart';
import 'menu_page.dart';
import 'perfil.dart';
import 'historico.dart';
import 'maquinas_data.dart';
import 'estadovazio.dart';

class MaquinasPage extends StatelessWidget {
  const MaquinasPage({super.key});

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
        title: Image.asset('assets/img/img01.png', height: 50, width: 50),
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
      // Lê a lista do repositório: quando o status muda, a tela se refaz.
      body: ValueListenableBuilder<List<Maquina>>(
        valueListenable: MaquinasRepository.maquinas,
        builder: (context, maquinas, _) {
          if (maquinas.isEmpty) {
            return EstadoVazio(
              mensagemVazio: 'Nenhuma máquina cadastrada.',
              carregando: MaquinasRepository.carregando,
              erro: MaquinasRepository.erro,
              onTentarNovamente: MaquinasRepository.carregar,
            );
          }
          return SingleChildScrollView(
            child: Column(
              children: [
                for (final m in maquinas) _MaquinaCard(maquina: m),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Card de uma máquina (o mesmo layout que você tinha, agora reutilizável).
class _MaquinaCard extends StatelessWidget {
  final Maquina maquina;

  const _MaquinaCard({required this.maquina});

  /// Abre um menu na parte de baixo da tela para escolher o novo status.
  void _escolherStatus(BuildContext context) {
    final messenger = ScaffoldMessenger.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color.fromARGB(255, 8, 76, 65),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Status de ${maquina.nome}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              for (final status in StatusMaquina.values)
                ListTile(
                  leading: Icon(
                    status == maquina.status
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: StatusStyle.de(status).fundo,
                  ),
                  title: Text(
                    StatusStyle.de(status).texto,
                    style: const TextStyle(color: Colors.white),
                  ),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    final ok = await MaquinasRepository.atualizarStatus(
                      maquina.id,
                      status,
                    );
                    if (!ok) {
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Não foi possível salvar. Verifique a conexão.',
                          ),
                        ),
                      );
                    }
                  },
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final estilo = StatusStyle.de(maquina.status);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 86, 88, 127),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Image.asset('assets/img/img01.png', height: 100, width: 100),
          Text(
            maquina.nome,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Text(
              maquina.setor,
              style: const TextStyle(color: Colors.white),
            ),
          ),
          const SizedBox(height: 10),
          // Toque no status para alterá-lo
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: InkWell(
              onTap: () => _escolherStatus(context),
              borderRadius: BorderRadius.circular(6),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: estilo.fundo,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      estilo.texto,
                      style: TextStyle(
                        color: estilo.cor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.edit, size: 14, color: estilo.cor),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => HistoricoPage(maquina: maquina)),
                );
              },
              child: const Text(
                'HISTÓRICO',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}