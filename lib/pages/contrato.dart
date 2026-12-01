import 'package:flutter/material.dart';
import 'perfil.dart';
import 'menu_page.dart';

/// Dados do contrato: altere aqui e o texto da página muda sozinho.
class _Dados {
  static const empregador = 'TechNova Soluções LTDA';
  static const cnpj = '12.345.678/0001-90';
  static const enderecoEmpresa =
      'Avenida Paulista, nº 1000, Bela Vista, São Paulo - SP, CEP 01310-100';

  static const empregado = 'Edward Santana';
  static const rg = '98.765.432-1';
  static const cpf = '111.222.333-44';
  static const enderecoEmpregado =
      'Rua das Flores, nº 123, Bairro Jardim, São Paulo - SP';

  static const cargo = 'Analista de Sistemas Pleno';
  static const dataInicio = '01 de junho de 2026';
  static const salario = 'R\$ 5.500,00 (Cinco mil e quinhentos reais)';
  static const valeRefeicao = 'R\$ 35,00';
  static const dataAssinatura = 'São Paulo - SP, 01 de junho de 2026';
}

class ContratoPage extends StatelessWidget {
  const ContratoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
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
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Center(
                child: Text(
                  'CONTRATO DE TRABALHO',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              SizedBox(height: 12),

              // Partes
              _Item(
                'Empregador:',
                '${_Dados.empregador}, inscrita no CNPJ sob o nº ${_Dados.cnpj}, '
                    'com sede na ${_Dados.enderecoEmpresa}, neste ato '
                    'representada por seu Diretor de Recursos Humanos.',
              ),
              _Item(
                'Empregado:',
                '${_Dados.empregado}, brasileiro, solteiro, portador da cédula de '
                    'identidade RG nº ${_Dados.rg} e inscrito no CPF/MF sob o nº '
                    '${_Dados.cpf}, residente e domiciliado na '
                    '${_Dados.enderecoEmpregado}.',
              ),

              // Objeto
              _Secao('Objeto do Contrato (O Cargo)'),
              _Item('Título do cargo:', '${_Dados.cargo}.'),
              _Item(
                'Atribuições:',
                'Desenvolver e implantar sistemas computacionais; dimensionar '
                    'requisitos e funcionalidades; especificar a arquitetura de '
                    'software; prestar suporte técnico aos usuários e realizar a '
                    'manutenção de sistemas já existentes, além de outras '
                    'atividades compatíveis com suas competências e com a natureza '
                    'do cargo.',
              ),

              // Vigência
              _Secao('Vigência e Tipo de Contrato (O Prazo)'),
              _Item('Data de início:', '${_Dados.dataInicio}.'),
              _Item(
                'Modalidade:',
                'Contrato de Trabalho por Tempo Indeterminado (antecedido por um '
                    'período de experiência de 90 dias, conforme o artigo 445, '
                    'parágrafo único da CLT).',
              ),

              // Jornada
              _Secao('Jornada de Trabalho (O Horário)'),
              _Item(
                'Carga horária:',
                '44 horas semanais e 220 horas mensais.',
              ),
              _Item(
                'Horário:',
                'De segunda a sexta-feira, das 09:00 às 18:00, com 1 hora de '
                    'intervalo para almoço e descanso.',
              ),
              _Item(
                'Horas Extras e Banco de Horas:',
                'Eventuais horas extras trabalhadas além da jornada normal '
                    'deverão ser previamente autorizadas e serão compensadas por '
                    'meio de regime de banco de horas, observando-se a legislação '
                    'vigente e os acordos coletivos da categoria.',
              ),

              // Remuneração
              _Secao('Remuneração e Benefícios (O Pagamento)'),
              _Item('Salário base:', '${_Dados.salario} por mês.'),
              _Item(
                'Forma de pagamento:',
                'Mediante depósito bancário na conta corrente do empregado, a ser '
                    'realizado até o 5º (quinto) dia útil do mês subsequente ao '
                    'trabalhado.',
              ),
              _Item(
                'Benefícios:',
                'Vale-Transporte (com o desconto legal de até 6% do salário '
                    'base, caso optante).',
              ),
              _Topico(
                'Vale-Refeição/Alimentação no valor de ${_Dados.valeRefeicao} '
                'por dia útil trabalhado.',
              ),
              _Topico('Plano de Saúde e Odontológico coparticipativo.'),

              // Local
              _Secao('Local de Trabalho'),
              _Item(
                'Modelo de Trabalho:',
                'Híbrido. O empregado exercerá suas funções na modalidade '
                    'presencial na sede da empresa (Avenida Paulista, nº 1000, '
                    'São Paulo - SP) por 3 (três) dias na semana, e em modalidade '
                    'de teletrabalho (Home Office) nos outros 2 (dois) dias '
                    'restantes, conforme escala alinhada com a gestão de sua área.',
              ),

              // Direitos e deveres
              _Secao('Direitos e Deveres (Cláusulas Gerais)'),
              _Paragrafo(
                'O empregado se compromete a cumprir as normas internas da '
                'empresa, agindo com ética, zelo e confidencialidade sobre as '
                'informações da contratante.',
              ),
              _Item(
                'Autorização para Descontos:',
                'Fica expressamente autorizado o empregador a efetuar descontos '
                    'em folha de pagamento referentes a faltas não justificadas, '
                    'atrasos, bem como a parcelas de benefícios de sua '
                    'coparticipação. Nos termos do artigo 462, § 1º da CLT, o '
                    'empregador também poderá descontar os valores correspondentes '
                    'a danos materiais causados pelo funcionário decorrentes de '
                    'dolo ou culpa (negligência, imprudência ou imperícia).',
              ),

              // Rescisão
              _Secao('Rescisão (O Fim do Contrato)'),
              _Paragrafo(
                'A rescisão contratual poderá ocorrer por iniciativa de qualquer '
                'uma das partes, a qualquer momento, mediante aviso prévio '
                'trabalhado ou indenizado de 30 dias, nos moldes da legislação '
                'trabalhista vigente (CLT).',
              ),
              _Paragrafo(
                'O contrato poderá ser rescindido de imediato, por justa causa, '
                'caso o empregado incorra em uma das hipóteses previstas no '
                'artigo 482 da CLT.',
              ),

              // Encerramento
              _Secao('Encerramento e Assinaturas'),
              _Paragrafo(
                'E, por estarem assim justos e contratados, assinam o presente '
                'instrumento em 2 (duas) vias de igual teor e forma. '
                '${_Dados.dataAssinatura}.',
              ),
              SizedBox(height: 8),
              _Paragrafo('${_Dados.empregador} (Empregador)'),
              _Paragrafo('${_Dados.empregado} (Empregado)'),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Blocos de texto reutilizáveis
// ---------------------------------------------------------------------------

const _estiloTexto = TextStyle(color: Colors.black, fontSize: 13, height: 1.3);

/// Título de seção, em negrito (ex.: "Objeto do Contrato (O Cargo)").
class _Secao extends StatelessWidget {
  final String titulo;
  const _Secao(this.titulo);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 2),
      child: Text(
        titulo,
        style: _estiloTexto.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }
}

/// "Rótulo:" em negrito seguido do texto normal.
class _Item extends StatelessWidget {
  final String rotulo;
  final String texto;
  const _Item(this.rotulo, this.texto);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: RichText(
        textAlign: TextAlign.justify,
        text: TextSpan(
          style: _estiloTexto,
          children: [
            TextSpan(
              text: '$rotulo ',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: texto),
          ],
        ),
      ),
    );
  }
}

/// Parágrafo simples, justificado.
class _Paragrafo extends StatelessWidget {
  final String texto;
  const _Paragrafo(this.texto);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(texto, textAlign: TextAlign.justify, style: _estiloTexto),
    );
  }
}

/// Item de lista com marcador (•).
class _Topico extends StatelessWidget {
  final String texto;
  const _Topico(this.texto);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 14, bottom: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('•  ', style: _estiloTexto),
          Expanded(
            child: Text(
              texto,
              textAlign: TextAlign.justify,
              style: _estiloTexto,
            ),
          ),
        ],
      ),
    );
  }
}