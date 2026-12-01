import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'perfil.dart';
import 'menu_page.dart';
import 'reunioes_data.dart';
import 'estadovazio.dart';

class ReunioesPage extends StatelessWidget {
  const ReunioesPage({super.key});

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
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color.fromARGB(255, 36, 157, 116),
        foregroundColor: Colors.white,
        onPressed: () => _novaReuniao(context),
        icon: const Icon(Icons.add),
        label: const Text('Nova reunião'),
      ),
      body: ValueListenableBuilder<List<Reuniao>>(
        valueListenable: ReunioesRepository.reunioes,
        builder: (context, reunioes, _) {
          if (reunioes.isEmpty) {
            return EstadoVazio(
              mensagemVazio:
                  'Nenhuma reunião marcada.\nToque em "Nova reunião" para criar.',
              carregando: ReunioesRepository.carregando,
              erro: ReunioesRepository.erro,
              onTentarNovamente: ReunioesRepository.carregar,
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
            itemCount: reunioes.length,
            itemBuilder: (context, i) => _ReuniaoCard(reuniao: reunioes[i]),
          );
        },
      ),
    );
  }

  void _novaReuniao(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true, // sobe junto com o teclado
      backgroundColor: const Color.fromARGB(255, 8, 76, 65),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => const _NovaReuniaoForm(),
    );
  }
}

// ---------------------------------------------------------------------------
// Card de uma reunião
// ---------------------------------------------------------------------------
class _ReuniaoCard extends StatelessWidget {
  final Reuniao reuniao;
  const _ReuniaoCard({required this.reuniao});

  @override
  Widget build(BuildContext context) {
    final hoje = mesmoDia(reuniao.dataHora, DateTime.now());
    final passou = reuniao.dataHora.isBefore(DateTime.now());

    return Opacity(
      opacity: passou ? 0.6 : 1,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 86, 88, 127),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    reuniao.titulo,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${hoje ? 'Hoje' : formatarData(reuniao.dataHora)}'
                    ' às ${formatarHora(reuniao.dataHora)}',
                    style: const TextStyle(color: Colors.white),
                  ),
                  if (reuniao.local.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      reuniao.local,
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                  if (reuniao.link.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    FilledButton.icon(
                      onPressed: () => _entrar(context),
                      icon: const Icon(Icons.videocam, size: 18),
                      label: const Text('Entrar na reunião'),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.lightGreenAccent,
                        foregroundColor: const Color.fromARGB(255, 32, 78, 33),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              tooltip: 'Excluir',
              icon: const Icon(Icons.delete_outline, color: Colors.white),
              onPressed: () => _confirmarExclusao(context),
            ),
          ],
        ),
      ),
    );
  }

  /// Abre o link da reunião (app do Jitsi/Meet/Zoom ou navegador).
  Future<void> _entrar(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final ok = await launchUrl(
        Uri.parse(reuniao.link),
        mode: LaunchMode.externalApplication,
      );
      if (!ok) throw Exception('não abriu');
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Não foi possível abrir o link da reunião.')),
      );
    }
  }

  void _confirmarExclusao(BuildContext context) {
    final messenger = ScaffoldMessenger.of(context);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Excluir reunião?'),
        content: Text(reuniao.titulo),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              final ok = await ReunioesRepository.remover(reuniao.id);
              if (!ok) {
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text('Não foi possível excluir. Verifique a conexão.'),
                  ),
                );
              }
            },
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Formulário para criar reunião
// ---------------------------------------------------------------------------
class _NovaReuniaoForm extends StatefulWidget {
  const _NovaReuniaoForm();

  @override
  State<_NovaReuniaoForm> createState() => _NovaReuniaoFormState();
}

class _NovaReuniaoFormState extends State<_NovaReuniaoForm> {
  final _tituloController = TextEditingController();
  final _localController = TextEditingController();
  final _linkController = TextEditingController();
  bool _criarSala = true; // cria uma sala de vídeo automática
  DateTime _data = DateTime.now();
  TimeOfDay _hora = TimeOfDay.now();
  String? _erro;
  bool _salvando = false;

  @override
  void dispose() {
    _tituloController.dispose();
    _localController.dispose();
    _linkController.dispose();
    super.dispose();
  }

  Future<void> _escolherData() async {
    final hoje = DateTime.now();
    final escolhida = await showDatePicker(
      context: context,
      initialDate: _data,
      firstDate: DateTime(hoje.year, hoje.month, hoje.day),
      lastDate: DateTime(hoje.year + 2),
    );
    if (escolhida != null) setState(() => _data = escolhida);
  }

  Future<void> _escolherHora() async {
    final escolhida = await showTimePicker(context: context, initialTime: _hora);
    if (escolhida != null) setState(() => _hora = escolhida);
  }

  Future<void> _salvar() async {
    final titulo = _tituloController.text.trim();
    if (titulo.isEmpty) {
      setState(() => _erro = 'Digite o título da reunião.');
      return;
    }

    final dataHora = DateTime(
      _data.year,
      _data.month,
      _data.day,
      _hora.hour,
      _hora.minute,
    );
    if (dataHora.isBefore(DateTime.now())) {
      setState(() => _erro = 'Escolha uma data e hora que ainda não passaram.');
      return;
    }

    // Número usado só para dar nome único à sala de vídeo.
    // O id da reunião em si é criado pelo banco de dados.
    final codigoSala = DateTime.now().microsecondsSinceEpoch.toString();
    final link =
        _criarSala ? salaJitsi(codigoSala) : normalizarLink(_linkController.text);

    final navigator = Navigator.of(context);
    setState(() {
      _salvando = true;
      _erro = null;
    });

    final ok = await ReunioesRepository.adicionar(
      Reuniao(
        id: '',
        titulo: titulo,
        local: _localController.text.trim(),
        link: link,
        dataHora: dataHora,
      ),
    );

    if (!mounted) return;
    if (ok) {
      navigator.pop();
    } else {
      setState(() {
        _salvando = false;
        _erro = 'Não foi possível salvar. Verifique a conexão.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Empurra o formulário para cima quando o teclado abre
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Nova reunião',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _campo(_tituloController, 'Título'),
            const SizedBox(height: 12),
            _campo(_localController, 'Local (opcional)'),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _criarSala,
              onChanged: (v) => setState(() => _criarSala = v),
              activeColor: Colors.lightGreenAccent,
              title: const Text(
                'Criar sala de vídeo automática',
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
              subtitle: const Text(
                'Usa o Jitsi Meet (grátis, sem conta)',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ),
            if (!_criarSala) ...[
              _campo(_linkController, 'Link da reunião (Meet, Zoom, Teams...)'),
              const SizedBox(height: 4),
            ],
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _escolherData,
                    icon: const Icon(Icons.calendar_today, size: 18),
                    label: Text(formatarData(_data)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white54),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _escolherHora,
                    icon: const Icon(Icons.access_time, size: 18),
                    label: Text(_hora.format(context)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white54),
                    ),
                  ),
                ),
              ],
            ),
            if (_erro != null) ...[
              const SizedBox(height: 10),
              Text(_erro!, style: const TextStyle(color: Colors.amber)),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _salvando ? null : _salvar,
              style: FilledButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 36, 157, 116),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text(_salvando ? 'Salvando...' : 'Salvar reunião'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _campo(TextEditingController controller, String rotulo) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      cursorColor: Colors.white,
      decoration: InputDecoration(
        labelText: rotulo,
        labelStyle: const TextStyle(color: Colors.white70),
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