import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

/// Configuração da API Python (FastAPI). É o ÚNICO lugar para trocar o endereço.
class ApiConfig {
  ApiConfig._();

  // A API do backend roda na porta 8000.
  //
  // Emulador Android:   http://10.0.2.2:8000   (10.0.2.2 = o seu computador)
  // Celular por CABO:    http://127.0.0.1:8000  (rode conectar_celular_usb.bat)
  // Celular por Wi-Fi:   http://IP_DO_COMPUTADOR:8000  (ex.: http://192.168.0.10:8000)
  //                      celular e computador no MESMO Wi-Fi.
  static const baseUrl = 'http://10.0.2.2:8000';

  static const timeout = Duration(seconds: 10);

  /// Tempo maior para enviar e baixar arquivos.
  static const timeoutArquivos = Duration(seconds: 60);

  /// Token de login (JWT). É preenchido pelo AuthService.entrar().
  static String? token;
}

class ApiException implements Exception {
  final String mensagem;
  final int? statusCode;
  ApiException(this.mensagem, [this.statusCode]);

  @override
  String toString() => mensagem;
}

/// Faz as chamadas HTTP e devolve o JSON já convertido.
class ApiService {
  ApiService._();

  static Map<String, String> get _autorizacao => {
        if (ApiConfig.token != null) 'Authorization': 'Bearer ${ApiConfig.token}',
      };

  static Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        ..._autorizacao,
      };

  static Uri _uri(String caminho) => Uri.parse('${ApiConfig.baseUrl}$caminho');

  static Future<dynamic> get(String caminho) =>
      _enviar(() => http.get(_uri(caminho), headers: _headers));

  static Future<dynamic> post(String caminho, Map<String, dynamic> corpo) =>
      _enviar(() => http.post(
            _uri(caminho),
            headers: _headers,
            body: jsonEncode(corpo),
          ));

  static Future<dynamic> patch(String caminho, Map<String, dynamic> corpo) =>
      _enviar(() => http.patch(
            _uri(caminho),
            headers: _headers,
            body: jsonEncode(corpo),
          ));

  static Future<dynamic> delete(String caminho) =>
      _enviar(() => http.delete(_uri(caminho), headers: _headers));

  /// Envia um arquivo do celular (multipart, campo "arquivo").
  static Future<dynamic> enviarArquivo(
    String caminho,
    String arquivoLocal,
    String nome,
  ) =>
      _enviar(
        () async {
          final req = http.MultipartRequest('POST', _uri(caminho))
            ..headers.addAll(_autorizacao);
          req.files.add(
            await http.MultipartFile.fromPath(
              'arquivo',
              arquivoLocal,
              filename: nome,
            ),
          );
          return http.Response.fromStream(await req.send());
        },
        limite: ApiConfig.timeoutArquivos,
      );

  /// Baixa um arquivo (já com o token) e devolve os bytes.
  static Future<List<int>> baixar(String caminho) async {
    final r = await _requisitar(
      () => http.get(_uri(caminho), headers: _autorizacao),
      limite: ApiConfig.timeoutArquivos,
    );
    return r.bodyBytes;
  }

  /// A API (FastAPI) devolve erros assim: {"detail": "mensagem"}.
  static String _mensagemDeErro(http.Response r) {
    try {
      final corpo = jsonDecode(utf8.decode(r.bodyBytes));
      if (corpo is Map && corpo['detail'] is String) {
        return corpo['detail'] as String;
      }
      if (corpo is Map && corpo['detail'] is List) {
        return 'Dados inválidos. Confira o que foi preenchido.';
      }
    } catch (_) {}
    return 'Erro do servidor (${r.statusCode}).';
  }

  /// Faz a chamada e traduz as falhas de rede em ApiException.
  static Future<http.Response> _requisitar(
    Future<http.Response> Function() requisicao, {
    Duration? limite,
  }) async {
    try {
      final r = await requisicao().timeout(limite ?? ApiConfig.timeout);
      if (r.statusCode >= 200 && r.statusCode < 300) return r;
      throw ApiException(_mensagemDeErro(r), r.statusCode);
    } on TimeoutException {
      throw ApiException(
        'O servidor demorou para responder. Confira se a API está ligada '
        'e se o endereço em api_service.dart está certo.',
      );
    } on SocketException {
      throw ApiException(
        'Sem conexão com o servidor. Confira se a API está ligada '
        'e se o endereço em api_service.dart está certo.',
      );
    } on http.ClientException {
      throw ApiException('Sem conexão com o servidor.');
    }
  }

  /// Igual ao _requisitar, mas já converte a resposta de JSON.
  static Future<dynamic> _enviar(
    Future<http.Response> Function() requisicao, {
    Duration? limite,
  }) async {
    final r = await _requisitar(requisicao, limite: limite);
    if (r.bodyBytes.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(r.bodyBytes));
    } on FormatException {
      throw ApiException('Resposta inesperada do servidor.');
    }
  }
}