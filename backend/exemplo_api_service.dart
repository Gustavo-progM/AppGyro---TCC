// EXEMPLO para adaptar em lib/pages/api_service.dart.
// NAO substitua o seu arquivo original sem conferir os metodos existentes.
// Antes: no terminal da raiz Flutter, execute: flutter pub add http
import 'dart:convert';
import 'package:http/http.dart' as http;

class GyroApi {
  // Android Emulator: http://10.0.2.2:8000
  // Windows / Chrome no PC: http://localhost:8000
  final String baseUrl;
  String? token;

  GyroApi({this.baseUrl = 'http://10.0.2.2:8000'});

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Future<void> cadastro(String nome, String email, String senha) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/cadastro'),
      headers: _headers,
      body: jsonEncode({'nome': nome, 'email': email, 'senha': senha}),
    );
    if (response.statusCode != 201) throw Exception(response.body);
  }

  Future<void> login(String email, String senha) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: _headers,
      body: jsonEncode({'email': email, 'senha': senha}),
    );
    if (response.statusCode != 200) throw Exception(response.body);
    token = (jsonDecode(response.body) as Map<String, dynamic>)['access_token'] as String;
    // Para lembrar a sessão ao reabrir o app, use armazenamento seguro
    // de credenciais (ex.: flutter_secure_storage) em vez de SharedPreferences.
  }

  Future<List<dynamic>> listarMaquinas() async {
    final response = await http.get(
      Uri.parse('$baseUrl/maquinas'), headers: _headers,
    );
    if (response.statusCode != 200) throw Exception(response.body);
    return jsonDecode(response.body) as List<dynamic>;
  }

  Future<void> atualizarMaquina(int id, String status, {String? descricao}) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/maquinas/$id/status'),
      headers: _headers,
      body: jsonEncode({'status': status, 'descricao': descricao}),
    );
    if (response.statusCode != 200) throw Exception(response.body);
  }

  Future<List<dynamic>> listarReunioes() async {
    final response = await http.get(
      Uri.parse('$baseUrl/reunioes'), headers: _headers,
    );
    if (response.statusCode != 200) throw Exception(response.body);
    return jsonDecode(response.body) as List<dynamic>;
  }
}
