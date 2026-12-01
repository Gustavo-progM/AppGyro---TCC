import 'package:flutter/material.dart';

/// Mostra "carregando", a mensagem de erro (com botão para tentar de novo)
/// ou a mensagem de lista vazia, conforme o estado do repositório.
class EstadoVazio extends StatelessWidget {
  final String mensagemVazio;
  final ValueNotifier<bool> carregando;
  final ValueNotifier<String?> erro;
  final Future<void> Function() onTentarNovamente;

  const EstadoVazio({
    super.key,
    required this.mensagemVazio,
    required this.carregando,
    required this.erro,
    required this.onTentarNovamente,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: ValueListenableBuilder<bool>(
          valueListenable: carregando,
          builder: (context, estaCarregando, _) {
            if (estaCarregando) {
              return const CircularProgressIndicator(color: Colors.white);
            }
            return ValueListenableBuilder<String?>(
              valueListenable: erro,
              builder: (context, mensagemErro, _) {
                if (mensagemErro == null) {
                  return Text(
                    mensagemVazio,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  );
                }
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off, color: Colors.white, size: 40),
                    const SizedBox(height: 12),
                    Text(
                      mensagemErro,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: onTentarNovamente,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color.fromARGB(255, 36, 157, 116),
                      ),
                      child: const Text('Tentar novamente'),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}