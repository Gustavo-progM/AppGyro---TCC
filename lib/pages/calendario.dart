import 'package:flutter/material.dart';
import 'perfil.dart';
import 'menu_page.dart';
import 'reunioes_data.dart';

const _meses = [
  'Janeiro',
  'Fevereiro',
  'Março',
  'Abril',
  'Maio',
  'Junho',
  'Julho',
  'Agosto',
  'Setembro',
  'Outubro',
  'Novembro',
  'Dezembro',
];

const _diasSemana = ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'];

// Cores usadas nas marcações de cada reunião
const _paleta = [
  Color(0xFF9C27B0), // roxo
  Color(0xFF64FFDA), // ciano
  Color(0xFFFFC107), // amarelo
  Color(0xFFFF7043), // laranja
  Color(0xFFF06292), // rosa
];

const _corCard = Color.fromARGB(255, 86, 88, 127);
const _corHoje = Color(0xFF5BA9D6);
const _corDomingo = Color(0xFFFF6B81);

Color _corDaReuniao(Reuniao r) => _paleta[r.id.hashCode.abs() % _paleta.length];

String _doisDigitos(int n) => n.toString().padLeft(2, '0');

class CalendarioPage extends StatefulWidget {
  const CalendarioPage({super.key});

  @override
  State<CalendarioPage> createState() => _CalendarioPageState();
}

class _CalendarioPageState extends State<CalendarioPage> {
  late DateTime _mes; // sempre o dia 1 do mês exibido
  DateTime? _selecionado; // dia tocado (filtra as marcações)

  @override
  void initState() {
    super.initState();
    final hoje = DateTime.now();
    _mes = DateTime(hoje.year, hoje.month, 1);
  }

  void _mudarMes(int delta) {
    setState(() {
      _mes = DateTime(_mes.year, _mes.month + delta, 1);
      _selecionado = null;
    });
  }

  void _tocarDia(DateTime dia) {
    setState(() {
      // tocar de novo no mesmo dia limpa o filtro
      _selecionado =
          (_selecionado != null && mesmoDia(_selecionado!, dia)) ? null : dia;
    });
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
      // Lê as reuniões do repositório: criou/apagou, o calendário atualiza.
      body: ValueListenableBuilder<List<Reuniao>>(
        valueListenable: ReunioesRepository.reunioes,
        builder: (context, todas, _) {
          final doMes = todas
              .where((r) =>
                  r.dataHora.year == _mes.year &&
                  r.dataHora.month == _mes.month)
              .toList();

          final marcacoes = _selecionado == null
              ? doMes
              : doMes.where((r) => mesmoDia(r.dataHora, _selecionado!)).toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _cabecalho(),
                const SizedBox(height: 8),
                _calendario(doMes),
                const SizedBox(height: 24),
                _marcacoes(marcacoes),
              ],
            ),
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------------
  // "Maio" + setas para trocar de mês
  // ---------------------------------------------------------------------
  Widget _cabecalho() {
    return Row(
      children: [
        Text(
          _meses[_mes.month - 1],
          style: const TextStyle(
            color: Colors.white,
            fontSize: 30,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${_mes.year}',
          style: const TextStyle(color: Colors.white70, fontSize: 16),
        ),
        const Spacer(),
        IconButton(
          tooltip: 'Mês anterior',
          onPressed: () => _mudarMes(-1),
          icon: const Icon(Icons.chevron_left, color: Colors.white),
        ),
        IconButton(
          tooltip: 'Próximo mês',
          onPressed: () => _mudarMes(1),
          icon: const Icon(Icons.chevron_right, color: Colors.white),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------
  // Card roxo com os dias da semana e a grade de dias
  // ---------------------------------------------------------------------
  Widget _calendario(List<Reuniao> reunioesDoMes) {
    final diasNoMes = DateTime(_mes.year, _mes.month + 1, 0).day;
    // DateTime.weekday: segunda=1 ... domingo=7. Queremos domingo = 0.
    final espacosIniciais = _mes.weekday % 7;
    final hoje = DateTime.now();

    return Container(
      padding: const EdgeInsets.fromLTRB(8, 14, 8, 14),
      decoration: BoxDecoration(
        color: _corCard,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          // D S T Q Q S S
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (var i = 0; i < 7; i++)
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i == 0 ? _corDomingo : const Color(0xFFD9D9D9),
                  ),
                  child: Text(
                    _diasSemana[i],
                    style: TextStyle(
                      fontSize: 13,
                      color: i == 0 ? Colors.white : Colors.black87,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: espacosIniciais + diasNoMes,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisExtent: 56,
            ),
            itemBuilder: (context, index) {
              if (index < espacosIniciais) return const SizedBox.shrink();

              final dia = DateTime(
                _mes.year,
                _mes.month,
                index - espacosIniciais + 1,
              );
              final reunioesDoDia = reunioesDoMes
                  .where((r) => mesmoDia(r.dataHora, dia))
                  .toList();

              return _celulaDia(
                dia: dia,
                ehHoje: mesmoDia(dia, hoje),
                selecionado:
                    _selecionado != null && mesmoDia(_selecionado!, dia),
                reunioes: reunioesDoDia,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _celulaDia({
    required DateTime dia,
    required bool ehHoje,
    required bool selecionado,
    required List<Reuniao> reunioes,
  }) {
    final domingo = dia.weekday == DateTime.sunday;

    return InkWell(
      onTap: () => _tocarDia(dia),
      borderRadius: BorderRadius.circular(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          const SizedBox(height: 2),
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: ehHoje ? _corHoje : Colors.transparent,
              border: selecionado
                  ? Border.all(color: Colors.white, width: 2)
                  : null,
            ),
            child: Text(
              '${dia.day}',
              style: TextStyle(
                fontSize: 19,
                color: domingo && !ehHoje ? _corDomingo : Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 3),
          // barrinhas coloridas: uma por reunião (máximo 3)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final r in reunioes.take(3))
                Container(
                  width: reunioes.length == 1 ? 24 : 10,
                  height: 5,
                  margin: const EdgeInsets.symmetric(horizontal: 1),
                  decoration: BoxDecoration(
                    color: _corDaReuniao(r),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------
  // Card "MARCAÇÕES": data, bolinha colorida e horário
  // ---------------------------------------------------------------------
  Widget _marcacoes(List<Reuniao> marcacoes) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 16),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 46, 158, 120),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black54),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(
            child: Text(
              'MARCAÇÕES',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
          ),
          if (_selecionado != null)
            Center(
              child: Text(
                'Dia ${_doisDigitos(_selecionado!.day)}/'
                '${_doisDigitos(_selecionado!.month)} (toque de novo para ver o mês todo)',
                style: const TextStyle(color: Colors.white70, fontSize: 11),
              ),
            ),
          const SizedBox(height: 10),
          if (marcacoes.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Nenhuma marcação.',
                style: TextStyle(color: Colors.white),
              ),
            ),
          for (final r in marcacoes)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Text(
                    '${_doisDigitos(r.dataHora.day)}/'
                    '${_doisDigitos(r.dataHora.month)}',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _corDaReuniao(r),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${r.titulo} ${formatarHora(r.dataHora)}',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}