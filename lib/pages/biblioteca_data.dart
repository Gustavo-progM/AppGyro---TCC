import 'package:flutter/foundation.dart';

import 'api_service.dart';

class Arquivo {
  final String id;
  final String pastaId;
  final String nome; // com extensão: 'manual.pdf'
  final String arquivoUrl; // ex.: /arquivos/ab12...pdf (guardado no servidor)
  final int tamanhoBytes;
  final int? enviadoPor; // id do usuário que enviou
  final DateTime adicionadoEm;

  const Arquivo({
    required this.id,
    required this.pastaId,
    required this.nome,
    required this.arquivoUrl,
    required this.tamanhoBytes,
    required this.enviadoPor,
    required this.adicionadoEm,
  });

  /// Se os nomes dos campos da API forem outros, ajuste aqui.
  factory Arquivo.fromJson(Map<String, dynamic> json) => Arquivo(
        id: json['id'].toString(),
        pastaId: json['pasta_id'].toString(),
        nome: (json['nome'] ?? '').toString(),
        arquivoUrl: (json['arquivo_url'] ?? '').toString(),
        tamanhoBytes: (json['tamanho_bytes'] as num?)?.toInt() ?? 0,
        enviadoPor: (json['enviado_por'] as num?)?.toInt(),
        adicionadoEm: DateTime.parse(json['criado_em'].toString()).toLocal(),
      );

  String get extensao {
    final i = nome.lastIndexOf('.');
    return i == -1 ? '' : nome.substring(i + 1).toLowerCase();
  }
}

class Pasta {
  final String id;
  final String nome;

  const Pasta({required this.id, required this.nome});

  factory Pasta.fromJson(Map<String, dynamic> json) => Pasta(
        id: json['id'].toString(),
        nome: (json['nome'] ?? '').toString(),
      );
}

String formatarTamanho(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

String formatarDataCurta(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

/// Fonte única de dados da biblioteca, agora vinda da API (e do MySQL).
///
/// Rotas da API Python (backend/main.py):
///   GET    /pastas                -> lista de pastas
///   POST   /pastas                -> cria pasta {"nome": "..."}
///   GET    /documentos            -> todos os documentos (mais novos primeiro)
///   POST   /arquivos/upload       -> envia o arquivo (multipart, campo "arquivo")
///   POST   /documentos            -> registra o arquivo enviado numa pasta
///   DELETE /documentos/{id}       -> remove (só quem enviou)
///   GET    /arquivos/{id}         -> baixa o arquivo (com token)
class BibliotecaRepository {
  BibliotecaRepository._();

  /// Tipos que a API aceita (e o seletor de arquivos mostra).
  static const extensoesPermitidas = [
    'pdf', 'png', 'jpg', 'jpeg', 'txt', 'docx', 'xlsx', 'csv',
  ];

  static final ValueNotifier<List<Pasta>> pastas = ValueNotifier<List<Pasta>>([]);
  static final ValueNotifier<List<Arquivo>> documentos =
      ValueNotifier<List<Arquivo>>([]);

  static final ValueNotifier<bool> carregando = ValueNotifier<bool>(false);
  static final ValueNotifier<String?> erro = ValueNotifier<String?>(null);

  /// Busca pastas e documentos na API.
  static Future<void> carregar() async {
    carregando.value = true;
    erro.value = null;
    try {
      final dadosPastas = await ApiService.get('/pastas') as List;
      final dadosDocs = await ApiService.get('/documentos') as List;

      pastas.value = [
        for (final p in dadosPastas) Pasta.fromJson(p as Map<String, dynamic>),
      ];
      documentos.value = [
        for (final d in dadosDocs) Arquivo.fromJson(d as Map<String, dynamic>),
      ];
    } on ApiException catch (e) {
      erro.value = e.mensagem;
    } catch (_) {
      erro.value = 'Resposta inesperada do servidor.';
    } finally {
      carregando.value = false;
    }
  }

  static Pasta? pastaPorId(String id) {
    for (final p in pastas.value) {
      if (p.id == id) return p;
    }
    return null;
  }

  static List<Arquivo> documentosDaPasta(String pastaId) =>
      documentos.value.where((a) => a.pastaId == pastaId).toList();

  /// Os 15 arquivos mais recentes, de todas as pastas.
  static List<Arquivo> get recentes {
    final todos = [...documentos.value]
      ..sort((a, b) => b.adicionadoEm.compareTo(a.adicionadoEm));
    return todos.take(15).toList();
  }

  // Os métodos abaixo devolvem null se deu certo,
  // ou o texto do erro para mostrar ao usuário.

  static Future<String?> criarPasta(String nome) async {
    try {
      await ApiService.post('/pastas', {'nome': nome});
      await carregar();
      return null;
    } on ApiException catch (e) {
      return e.mensagem;
    } catch (_) {
      return 'Não foi possível criar a pasta.';
    }
  }

  /// Envia o arquivo para o servidor e registra no banco, dentro da pasta.
  static Future<String?> enviarArquivo({
    required String pastaId,
    required String caminhoLocal,
    required String nome,
  }) async {
    try {
      final up = await ApiService.enviarArquivo(
        '/arquivos/upload',
        caminhoLocal,
        nome,
      ) as Map<String, dynamic>;

      await ApiService.post('/documentos', {
        'pasta_id': int.parse(pastaId),
        'nome': up['nome'],
        'tamanho_bytes': up['tamanho_bytes'],
        'arquivo_url': up['arquivo_url'],
      });

      await carregar();
      return null;
    } on ApiException catch (e) {
      return e.mensagem;
    } catch (_) {
      return 'Não foi possível enviar o arquivo.';
    }
  }

  static Future<String?> removerDocumento(String id) async {
    try {
      await ApiService.delete('/documentos/$id');
      documentos.value = documentos.value.where((a) => a.id != id).toList();
      return null;
    } on ApiException catch (e) {
      return e.mensagem;
    } catch (_) {
      return 'Não foi possível excluir o arquivo.';
    }
  }
}