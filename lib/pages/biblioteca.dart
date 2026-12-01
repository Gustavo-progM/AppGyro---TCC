import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

import 'api_service.dart';
import 'auth_service.dart';
import 'biblioteca_data.dart';
import 'estadovazio.dart';
import 'menu_page.dart';
import 'perfil.dart';

const _fundo = Color.fromARGB(255, 31, 140, 120);
const _corAppBar = Color.fromARGB(255, 8, 76, 65);
const _corBotao = Color.fromARGB(255, 36, 157, 116);

AppBar _appBar(BuildContext context) {
  return AppBar(
    backgroundColor: _corAppBar,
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
  );
}

// ===========================================================================
// Tela 1: grade de pastas
// ===========================================================================
class BibliotecaPage extends StatefulWidget {
  const BibliotecaPage({super.key});

  @override
  State<BibliotecaPage> createState() => _BibliotecaPageState();
}

class _BibliotecaPageState extends State<BibliotecaPage> {
  @override
  void initState() {
    super.initState();
    // Busca as pastas e documentos atualizados no banco ao abrir a tela
    BibliotecaRepository.carregar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _fundo,
      appBar: _appBar(context),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _corBotao,
        foregroundColor: Colors.white,
        onPressed: () => _novaPasta(context),
        icon: const Icon(Icons.create_new_folder),
        label: const Text('Nova pasta'),
      ),
      body: ValueListenableBuilder<List<Pasta>>(
        valueListenable: BibliotecaRepository.pastas,
        builder: (context, pastas, _) {
          if (pastas.isEmpty) {
            return EstadoVazio(
              mensagemVazio: 'Nenhuma pasta criada ainda.',
              carregando: BibliotecaRepository.carregando,
              erro: BibliotecaRepository.erro,
              onTentarNovamente: BibliotecaRepository.carregar,
            );
          }

          return GridView.count(
            crossAxisCount: 2,
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 100),
            mainAxisSpacing: 28,
            childAspectRatio: 1.25,
            children: [
              // Pasta especial: arquivos mais recentes de todas as pastas
              _PastaTile(
                nome: 'Documentos Recentes',
                onTap: () => _abrirPasta(context, null),
              ),
              for (final p in pastas)
                _PastaTile(
                  nome: p.nome,
                  onTap: () => _abrirPasta(context, p.id),
                ),
            ],
          );
        },
      ),
    );
  }

  void _abrirPasta(BuildContext context, String? pastaId) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PastaPage(pastaId: pastaId)),
    );
  }

  void _novaPasta(BuildContext context) {
    final controller = TextEditingController();
    final messenger = ScaffoldMessenger.of(context);

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Nova pasta'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(hintText: 'Nome da pasta'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              final nome = controller.text.trim();
              Navigator.pop(dialogContext);
              if (nome.isEmpty) return;

              final erro = await BibliotecaRepository.criarPasta(nome);
              if (erro != null) {
                messenger.showSnackBar(SnackBar(content: Text(erro)));
              }
            },
            child: const Text('Criar'),
          ),
        ],
      ),
    );
  }
}

class _PastaTile extends StatelessWidget {
  final String nome;
  final VoidCallback onTap;

  const _PastaTile({required this.nome, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.only(left: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _PastaIcone(),
            const SizedBox(height: 10),
            Text(
              nome,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ícone da pasta laranja desenhado só com Containers.
class _PastaIcone extends StatelessWidget {
  const _PastaIcone();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      height: 62,
      child: Stack(
        children: [
          // aba de trás
          Positioned(
            left: 0,
            top: 0,
            child: Container(
              width: 46,
              height: 24,
              decoration: const BoxDecoration(
                color: Color(0xFFFFD2A0),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(22),
                  topRight: Radius.circular(14),
                ),
              ),
            ),
          ),
          // corpo
          Positioned(
            left: 0,
            right: 0,
            top: 10,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFFFBE7D),
                borderRadius: BorderRadius.circular(6),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black38,
                    blurRadius: 6,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
            ),
          ),
          // faixa branca da etiqueta
          Positioned(
            left: 0,
            right: 0,
            top: 14,
            child: Container(
              height: 11,
              decoration: BoxDecoration(
                color: const Color(0xFFF7EEF0),
                border: Border.all(color: const Color(0xFFE8546B)),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ===========================================================================
// Tela 2: arquivos dentro de uma pasta (pastaId null = Documentos Recentes)
// ===========================================================================
class PastaPage extends StatefulWidget {
  final String? pastaId;
  const PastaPage({super.key, required this.pastaId});

  @override
  State<PastaPage> createState() => _PastaPageState();
}

class _PastaPageState extends State<PastaPage> {
  bool _enviando = false;

  String? get pastaId => widget.pastaId;

  /// Escolhe arquivos no celular e envia para o servidor.
  Future<void> _adicionarArquivos() async {
    final messenger = ScaffoldMessenger.of(context);
    final destino = pastaId;
    if (destino == null) return;

    try {
      final resultado = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: BibliotecaRepository.extensoesPermitidas,
      );
      if (resultado == null) return;

      setState(() => _enviando = true);

      final erros = <String>[];
      for (final f in resultado.files) {
        if (f.path == null) continue;
        final erro = await BibliotecaRepository.enviarArquivo(
          pastaId: destino,
          caminhoLocal: f.path!,
          nome: f.name,
        );
        if (erro != null) erros.add('${f.name}: $erro');
      }

      if (!mounted) return;
      setState(() => _enviando = false);

      messenger.showSnackBar(
        SnackBar(
          content: Text(
            erros.isEmpty ? 'Arquivo enviado com sucesso.' : erros.join('\n'),
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _enviando = false);
      messenger.showSnackBar(
        const SnackBar(content: Text('Não foi possível enviar o arquivo.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _fundo,
      appBar: _appBar(context),
      floatingActionButton: pastaId == null
          ? null // em "Recentes" não dá para adicionar
          : FloatingActionButton.extended(
              backgroundColor: _corBotao,
              foregroundColor: Colors.white,
              onPressed: _enviando ? null : _adicionarArquivos,
              icon: const Icon(Icons.upload_file),
              label: Text(_enviando ? 'Enviando...' : 'Adicionar arquivo'),
            ),
      body: AnimatedBuilder(
        animation: Listenable.merge([
          BibliotecaRepository.pastas,
          BibliotecaRepository.documentos,
        ]),
        builder: (context, _) {
          final titulo = pastaId == null
              ? 'Documentos Recentes'
              : (BibliotecaRepository.pastaPorId(pastaId!)?.nome ?? 'Pasta');
          final arquivos = pastaId == null
              ? BibliotecaRepository.recentes
              : BibliotecaRepository.documentosDaPasta(pastaId!);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_enviando) const LinearProgressIndicator(),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                child: Text(
                  titulo,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (pastaId != null)
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: Text(
                    'Aceita PDF, PNG, JPG, TXT, DOCX, XLSX e CSV (até 20 MB).',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ),
              Expanded(
                child: arquivos.isEmpty
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: Text(
                            'Nenhum arquivo aqui ainda.',
                            style: TextStyle(color: Colors.white, fontSize: 16),
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                        itemCount: arquivos.length,
                        itemBuilder: (context, i) =>
                            _ArquivoCard(arquivo: arquivos[i]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ArquivoCard extends StatelessWidget {
  final Arquivo arquivo;

  const _ArquivoCard({required this.arquivo});

  IconData get _icone {
    switch (arquivo.extensao) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'docx':
      case 'txt':
        return Icons.description;
      case 'xlsx':
      case 'csv':
        return Icons.table_chart;
      case 'png':
      case 'jpg':
      case 'jpeg':
        return Icons.image;
      default:
        return Icons.insert_drive_file;
    }
  }

  /// Baixa o arquivo do servidor (com o token) e abre no celular.
  Future<String?> _baixarEAbrir() async {
    try {
      final bytes = await ApiService.baixar(arquivo.arquivoUrl);
      final pasta = await getTemporaryDirectory();
      final local = File('${pasta.path}/${arquivo.id}_${arquivo.nome}');
      await local.writeAsBytes(bytes, flush: true);

      final r = await OpenFilex.open(local.path);
      if (r.type != ResultType.done) {
        return 'Não há aplicativo no celular para abrir este tipo de arquivo.';
      }
      return null;
    } on ApiException catch (e) {
      return e.mensagem;
    } catch (_) {
      return 'Não foi possível abrir o arquivo.';
    }
  }

  Future<void> _abrir(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Baixando arquivo...'),
        duration: Duration(seconds: 2),
      ),
    );
    final erro = await _baixarEAbrir();
    if (erro != null) {
      messenger.showSnackBar(SnackBar(content: Text(erro)));
    }
  }

  void _confirmarExclusao(BuildContext context) {
    final messenger = ScaffoldMessenger.of(context);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Excluir arquivo?'),
        content: Text(arquivo.nome),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              final erro =
                  await BibliotecaRepository.removerDocumento(arquivo.id);
              if (erro != null) {
                messenger.showSnackBar(SnackBar(content: Text(erro)));
              }
            },
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // A API só deixa excluir quem enviou o arquivo
    final souEu = arquivo.enviadoPor != null &&
        arquivo.enviadoPor == AuthService.usuarioId;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 86, 88, 127),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        onTap: () => _abrir(context),
        leading: Icon(_icone, color: const Color(0xFFFFBE7D), size: 30),
        title: Text(
          arquivo.nome,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Colors.white),
        ),
        subtitle: Text(
          '${formatarTamanho(arquivo.tamanhoBytes)} • '
          '${formatarDataCurta(arquivo.adicionadoEm)}',
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        trailing: souEu
            ? IconButton(
                tooltip: 'Excluir',
                icon: const Icon(Icons.delete_outline, color: Colors.white),
                onPressed: () => _confirmarExclusao(context),
              )
            : null,
      ),
    );
  }
}