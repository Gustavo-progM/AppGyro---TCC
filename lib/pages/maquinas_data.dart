import 'package:flutter/material.dart';

import 'api_service.dart';

enum StatusMaquina { operando, manutencao, parada }

/// Converte o texto vindo da API para o enum.
/// Aceita "operando", "OPERANDO", "manutenção", "parada"...
StatusMaquina statusDeTexto(String? texto) {
  final t = (texto ?? '').toLowerCase();
  if (t.contains('manut')) return StatusMaquina.manutencao;
  if (t.contains('par')) return StatusMaquina.parada;
  return StatusMaquina.operando;
}

/// Texto enviado para a API: "operando", "manutencao" ou "parada".
String statusParaTexto(StatusMaquina status) => status.name;

/// Texto e cores do selo de cada status (usado nas máquinas e no histórico).
class StatusStyle {
  final String texto;
  final Color cor;
  final Color fundo;

  const StatusStyle(this.texto, this.cor, this.fundo);

  static StatusStyle de(StatusMaquina status) {
    switch (status) {
      case StatusMaquina.operando:
        return const StatusStyle(
          'OPERANDO',
          Color.fromARGB(255, 32, 78, 33),
          Colors.lightGreenAccent,
        );
      case StatusMaquina.parada:
        return const StatusStyle(
          'PARADA',
          Color.fromARGB(255, 206, 57, 57),
          Color.fromARGB(255, 247, 179, 179),
        );
      case StatusMaquina.manutencao:
        return const StatusStyle(
          'MANUTENÇÃO',
          Color.fromARGB(255, 155, 146, 20),
          Color.fromARGB(255, 243, 242, 162),
        );
    }
  }
}

class Maquina {
  final String id;
  final String nome;
  final String setor;
  final StatusMaquina status;

  const Maquina({
    required this.id,
    required this.nome,
    required this.setor,
    required this.status,
  });

  /// Converte um item do JSON da API.
  /// Se os nomes dos campos da sua API forem outros, ajuste aqui.
  factory Maquina.fromJson(Map<String, dynamic> json) => Maquina(
        id: json['id'].toString(),
        nome: (json['nome'] ?? '').toString(),
        setor: (json['setor'] ?? '').toString(),
        status: statusDeTexto(json['status']?.toString()),
      );

  Maquina copyWith({StatusMaquina? status}) => Maquina(
        id: id,
        nome: nome,
        setor: setor,
        status: status ?? this.status,
      );

  /// Texto usado nos avisos do menu.
  String get avisoMenu {
    switch (status) {
      case StatusMaquina.operando:
        return 'Maquina operando';
      case StatusMaquina.manutencao:
        return 'Maquina em manutenção';
      case StatusMaquina.parada:
        return 'Maquina Parada';
    }
  }
}

/// Uma linha do histórico: a máquina mudou de status em certo momento.
class RegistroMaquina {
  final String maquinaId;
  final StatusMaquina? anterior; // null = status inicial (primeiro registro)
  final StatusMaquina novo;
  final DateTime dataHora;

  const RegistroMaquina({
    required this.maquinaId,
    required this.anterior,
    required this.novo,
    required this.dataHora,
  });

  /// Se os nomes dos campos da sua API forem outros, ajuste aqui.
  factory RegistroMaquina.fromJson(String maquinaId, Map<String, dynamic> json) {
    final ant = json['anterior'];
    return RegistroMaquina(
      maquinaId: maquinaId,
      anterior: ant == null ? null : statusDeTexto(ant.toString()),
      novo: statusDeTexto(json['novo']?.toString()),
      dataHora: DateTime.parse(json['data_hora'].toString()).toLocal(),
    );
  }
}

/// Fonte única de dados das máquinas, agora vinda da API.
/// As telas continuam lendo daqui e se atualizam sozinhas.
///
/// Rotas da API Python (backend/main.py):
///   GET   /maquinas                    -> lista de máquinas
///   PATCH /maquinas/{id}/status        -> body {"status": "parada"}
///   GET   /historico?maquina_id={id}   -> mudanças de status da máquina
class MaquinasRepository {
  MaquinasRepository._();

  static final ValueNotifier<List<Maquina>> maquinas =
      ValueNotifier<List<Maquina>>([]);

  static final ValueNotifier<List<RegistroMaquina>> registros =
      ValueNotifier<List<RegistroMaquina>>([]);

  static final ValueNotifier<bool> carregando = ValueNotifier<bool>(false);
  static final ValueNotifier<String?> erro = ValueNotifier<String?>(null);

  static int get total => maquinas.value.length;

  static int get operando => maquinas.value
      .where((m) => m.status == StatusMaquina.operando)
      .length;

  static int get emManutencao => maquinas.value
      .where((m) => m.status == StatusMaquina.manutencao)
      .length;

  /// Busca a lista de máquinas na API.
  static Future<void> carregar() async {
    carregando.value = true;
    erro.value = null;
    try {
      final dados = await ApiService.get('/maquinas');
      maquinas.value = [
        for (final item in dados as List)
          Maquina.fromJson(item as Map<String, dynamic>),
      ];
    } on ApiException catch (e) {
      erro.value = e.mensagem;
    } catch (_) {
      erro.value = 'Resposta inesperada do servidor.';
    } finally {
      carregando.value = false;
    }
  }

  /// Busca o histórico de uma máquina na API.
  static Future<void> carregarHistorico(String id) async {
    try {
      final dados = await ApiService.get('/historico?maquina_id=$id');
      final novos = [
        for (final item in dados as List)
          RegistroMaquina.fromJson(id, item as Map<String, dynamic>),
      ];
      registros.value = [
        ...registros.value.where((r) => r.maquinaId != id),
        ...novos,
      ];
    } catch (_) {
      // Se falhar, mantém o que já estava na tela.
    }
  }

  /// Troca o status: atualiza a tela na hora e envia para a API.
  /// Se a API falhar, volta ao status anterior e devolve false.
  static Future<bool> atualizarStatus(String id, StatusMaquina novo) async {
    final atual = maquinas.value.firstWhere((m) => m.id == id);
    if (atual.status == novo) return true;

    _aplicarStatus(id, novo);
    try {
      await ApiService.patch('/maquinas/$id/status', {
        'status': statusParaTexto(novo),
      });
      carregarHistorico(id); // atualiza o histórico sem esperar
      return true;
    } catch (_) {
      _aplicarStatus(id, atual.status); // desfaz
      return false;
    }
  }

  static void _aplicarStatus(String id, StatusMaquina status) {
    maquinas.value = [
      for (final m in maquinas.value)
        if (m.id == id) m.copyWith(status: status) else m,
    ];
  }

  /// Histórico de uma máquina, do mais recente para o mais antigo.
  static List<RegistroMaquina> historicoDe(String id) {
    return registros.value.where((r) => r.maquinaId == id).toList()
      ..sort((a, b) => b.dataHora.compareTo(a.dataHora));
  }
}