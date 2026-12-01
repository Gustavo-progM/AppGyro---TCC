import 'package:flutter/foundation.dart';

import 'api_service.dart';

class Reuniao {
  final String id; // vazio ('') enquanto a reunião ainda não foi salva na API
  final String titulo;
  final String local;
  final String link; // link da videochamada (vazio = reunião presencial)
  final DateTime dataHora;

  const Reuniao({
    required this.id,
    required this.titulo,
    required this.dataHora,
    this.local = '',
    this.link = '',
  });

  /// Se os nomes dos campos da sua API forem outros, ajuste aqui.
  factory Reuniao.fromJson(Map<String, dynamic> json) => Reuniao(
        id: json['id'].toString(),
        titulo: (json['titulo'] ?? '').toString(),
        local: (json['local'] ?? '').toString(),
        link: (json['link'] ?? '').toString(),
        dataHora: DateTime.parse(json['data_hora'].toString()).toLocal(),
      );

  /// O que é enviado para a API ao criar (o id é criado pelo banco).
  Map<String, dynamic> toJson() => {
        'titulo': titulo,
        'local': local,
        'link': link,
        'data_hora': dataHora.toIso8601String(),
      };
}

/// Cria o endereço de uma sala de vídeo no Jitsi Meet (grátis, sem conta).
String salaJitsi(String id) => 'https://meet.jit.si/ReuniaoApp-$id';

/// Garante que o link tenha http(s):// no começo.
String normalizarLink(String texto) {
  final t = texto.trim();
  if (t.isEmpty) return '';
  if (t.startsWith('http://') || t.startsWith('https://')) return t;
  return 'https://$t';
}

String _dois(int n) => n.toString().padLeft(2, '0');

String formatarHora(DateTime d) => '${_dois(d.hour)}:${_dois(d.minute)}';

String formatarData(DateTime d) => '${_dois(d.day)}/${_dois(d.month)}/${d.year}';

bool mesmoDia(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Fonte única de dados das reuniões, agora vinda da API.
///
/// Rotas da API Python (backend/main.py):
///   GET    /reunioes        -> lista de reuniões
///   POST   /reunioes        -> cria (devolve só {"id": ..., "mensagem": ...})
///   DELETE /reunioes/{id}   -> exclui (só quem criou a reunião pode excluir)
class ReunioesRepository {
  ReunioesRepository._();

  static final ValueNotifier<List<Reuniao>> reunioes =
      ValueNotifier<List<Reuniao>>([]);

  static final ValueNotifier<bool> carregando = ValueNotifier<bool>(false);
  static final ValueNotifier<String?> erro = ValueNotifier<String?>(null);

  static List<Reuniao> _ordenar(List<Reuniao> lista) =>
      lista..sort((a, b) => a.dataHora.compareTo(b.dataHora));

  /// Busca as reuniões na API.
  static Future<void> carregar() async {
    carregando.value = true;
    erro.value = null;
    try {
      final dados = await ApiService.get('/reunioes');
      reunioes.value = _ordenar([
        for (final item in dados as List)
          Reuniao.fromJson(item as Map<String, dynamic>),
      ]);
    } on ApiException catch (e) {
      erro.value = e.mensagem;
    } catch (_) {
      erro.value = 'Resposta inesperada do servidor.';
    } finally {
      carregando.value = false;
    }
  }

  /// Envia a nova reunião para a API. Devolve false se falhar.
  static Future<bool> adicionar(Reuniao nova) async {
    try {
      await ApiService.post('/reunioes', nova.toJson());
      // A API devolve só o id; recarrega a lista para trazer a reunião completa
      await carregar();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Exclui: some da tela na hora; se a API falhar, volta e devolve false.
  static Future<bool> remover(String id) async {
    final antes = reunioes.value;
    reunioes.value = antes.where((r) => r.id != id).toList();
    try {
      await ApiService.delete('/reunioes/$id');
      return true;
    } catch (_) {
      reunioes.value = antes;
      return false;
    }
  }

  /// Reuniões marcadas para hoje.
  static List<Reuniao> get hoje {
    final agora = DateTime.now();
    return reunioes.value.where((r) => mesmoDia(r.dataHora, agora)).toList();
  }

  /// Próxima reunião de HOJE que ainda não começou (null se não houver).
  static Reuniao? get proximaHoje {
    final agora = DateTime.now();
    for (final r in hoje) {
      if (!r.dataHora.isBefore(agora)) return r;
    }
    return null;
  }

  /// Próxima reunião (a mais cedo que ainda não passou), em qualquer dia.
  static Reuniao? get proxima {
    final agora = DateTime.now();
    for (final r in reunioes.value) {
      if (!r.dataHora.isBefore(agora)) return r;
    }
    return null;
  }
}