import 'api_service.dart';

/// Login e logout na API.
/// Não existe cadastro no app: os logins são criados pela empresa.
/// Depois do login, o token fica em ApiConfig.token e é enviado
/// automaticamente em todas as chamadas.
class AuthService {
  AuthService._();

  /// id do usuário logado (serve, por exemplo, para saber quais mensagens
  /// do chat são "minhas").
  static int? usuarioId;

  /// 'admin' ou 'funcionario'.
  static String? papel;

  static bool get logado => ApiConfig.token != null;
  static bool get ehAdmin => papel == 'admin';

  static Future<void> entrar(String email, String senha) async {
    final dados = await ApiService.post('/auth/login', {
      'email': email.trim(),
      'senha': senha,
    }) as Map<String, dynamic>;

    ApiConfig.token = dados['access_token'] as String;
    usuarioId = dados['usuario_id'] as int;
    papel = dados['papel']?.toString() ?? 'funcionario';
  }

  /// Marca o usuário como offline na API e esquece o token.
  static Future<void> sair() async {
    try {
      await ApiService.post('/auth/logout', {});
    } catch (_) {
      // mesmo que falhe, o login local é apagado
    }
    ApiConfig.token = null;
    usuarioId = null;
    papel = null;
  }
}