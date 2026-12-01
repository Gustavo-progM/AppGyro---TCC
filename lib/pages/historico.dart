import 'package:flutter/material.dart';
import 'perfil.dart';
import 'menu_page.dart';
import 'maquinas_data.dart';

String _doisDigitos(int n) => n.toString().padLeft(2, '0');

String _data(DateTime d) =>
    '${_doisDigitos(d.day)}/${_doisDigitos(d.month)}/${d.year}';

String _hora(DateTime d) => '${_doisDigitos(d.hour)}:${_doisDigitos(d.minute)}';

class HistoricoPage extends StatefulWidget {
  final Maquina maquina;
  const HistoricoPage({super.key, required this.maquina});

  @override
  State<HistoricoPage> createState() => _HistoricoPageState();
}

class _HistoricoPageState extends State<HistoricoPage> {
  Maquina get maquina => widget.maquina;

  @override
  void initState() {
    super.initState();
    // Busca o histórico atualizado na API ao abrir a página
    MaquinasRepository.carregarHistorico(maquina.id);
  }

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
      // Atualiza sozinho quando o status da máquina muda
      body: AnimatedBuilder(
        animation: Listenable.merge([
          MaquinasRepository.maquinas,
          MaquinasRepository.registros,
        ]),
        builder: (context, _) {
          final atual = MaquinasRepository.maquinas.value
              .firstWhere((m) => m.id == maquina.id, orElse: () => maquina);
          final registros = MaquinasRepository.historicoDe(maquina.id);

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            children: [
              _Cabecalho(maquina: atual, totalMudancas: registros.isEmpty ? 0 : registros.length - 1),
              const SizedBox(height: 20),
              const Text(
                'Histórico de status',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              if (registros.isEmpty)
                const Text(
                  'Nenhum registro ainda.',
                  style: TextStyle(color: Colors.white),
                ),
              for (var i = 0; i < registros.length; i++)
                _ItemLinhaDoTempo(
                  registro: registros[i],
                  ultimo: i == registros.length - 1,
                ),
            ],
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Topo: nome, setor e status atual
// ---------------------------------------------------------------------------
class _Cabecalho extends StatelessWidget {
  final Maquina maquina;
  final int totalMudancas;

  const _Cabecalho({required this.maquina, required this.totalMudancas});

  @override
  Widget build(BuildContext context) {
    final estilo = StatusStyle.de(maquina.status);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 86, 88, 127),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            maquina.nome,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(maquina.setor, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 12),
          Row(
            children: [
              const Text('Status atual: ',
                  style: TextStyle(color: Colors.white)),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: estilo.fundo,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  estilo.texto,
                  style: TextStyle(
                    color: estilo.cor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            totalMudancas == 1
                ? '1 mudança de status registrada'
                : '$totalMudancas mudanças de status registradas',
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Um item da linha do tempo: bolinha + linha vertical + cartão
// ---------------------------------------------------------------------------
class _ItemLinhaDoTempo extends StatelessWidget {
  final RegistroMaquina registro;
  final bool ultimo;

  const _ItemLinhaDoTempo({required this.registro, required this.ultimo});

  @override
  Widget build(BuildContext context) {
    final novo = StatusStyle.de(registro.novo);

    final descricao = registro.anterior == null
        ? 'Status inicial'
        : 'De ${StatusStyle.de(registro.anterior!).texto} '
            'para ${novo.texto}';

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Coluna da linha do tempo
          SizedBox(
            width: 26,
            child: Column(
              children: [
                const SizedBox(height: 6),
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: novo.fundo,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
                if (!ultimo)
                  Expanded(
                    child: Container(width: 2, color: Colors.white38),
                  ),
              ],
            ),
          ),
          // Cartão com os detalhes
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 86, 88, 127),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: novo.fundo,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      novo.texto,
                      style: TextStyle(
                        color: novo.cor,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(descricao, style: const TextStyle(color: Colors.white)),
                  const SizedBox(height: 4),
                  Text(
                    '${_data(registro.dataHora)} às ${_hora(registro.dataHora)}',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}