import 'package:flutter/material.dart';

import 'home_page.dart';

enum LegalDocumentKind { terms, privacy }

class LegalPage extends StatelessWidget {
  const LegalPage({super.key, required this.kind});

  final LegalDocumentKind kind;

  bool get _isTerms => kind == LegalDocumentKind.terms;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isTerms ? 'Termos de uso' : 'Privacidade')),
      body: LegalDocumentContent(kind: kind),
    );
  }

  static const termsSections = <(String, String)>[
    (
      '1. Sobre o aplicativo',
      'O Moto Ride é um aplicativo de demonstração para registrar viagens de moto, consultar métricas e organizar motocicletas. Alguns recursos podem estar em fase de teste e podem mudar enquanto o projeto evolui.',
    ),
    (
      '2. Conta e uso',
      'O acesso é feito por uma conta Google. Você é responsável por manter o acesso à sua conta e por conferir os dados de motos e viagens que registra. Configure e inicie a gravação antes de sair; não manuseie o celular enquanto pilota.',
    ),
    (
      '3. Localização e métricas',
      'Ao iniciar uma viagem, o aplicativo coleta localização para desenhar o percurso e estimar distância, tempo e velocidade. A precisão depende do aparelho, do sinal e do ambiente; os valores não substituem instrumentos certificados.',
    ),
    (
      '4. Recursos offline e Premium',
      'Uma cópia offline salva no aplicativo fica neste dispositivo. O acesso Premium desta versão é de demonstração, pode ser restrito a contas autorizadas e não representa uma assinatura paga ou cobrança pela loja.',
    ),
    (
      '5. Disponibilidade e segurança',
      'Login, sincronização e mapas dependem de serviços externos e de conexão. O aplicativo não garante recuperação de uma gravação se o sistema encerrar o processo antes de a viagem ser finalizada e sincronizada.',
    ),
  ];

  static const privacySections = <(String, String)>[
    (
      '1. Dados utilizados',
      'O Moto Ride recebe da autenticação Google o identificador da conta e, quando fornecidos, nome, e-mail e foto. Também armazena dados da motocicleta e da viagem, como título, horários, métricas calculadas e pontos GPS.',
    ),
    (
      '2. Quando a localização é usada',
      'A permissão é solicitada ao abrir a tela de configuração da viagem. O trajeto só é gravado depois que você inicia a viagem. No Android, a localização em segundo plano é usada durante uma viagem ativa e indicada por uma notificação persistente.',
    ),
    (
      '3. Armazenamento e serviços',
      'Os dados da conta e das viagens são enviados à API do projeto e armazenados no Supabase. O login usa Google/Supabase Auth. Os mapas usam imagens de tiles do OpenStreetMap; ao carregar o mapa, o provedor pode receber dados técnicos da conexão, como o endereço IP.',
    ),
    (
      '4. Cópias offline',
      'Quando você salva uma viagem offline, uma cópia dos dados e pontos do percurso fica armazenada localmente neste aparelho. Remova a cópia pelo menu da viagem; isso não apaga o registro que está no servidor.',
    ),
    (
      '5. Acesso, sessão e exclusão',
      'Sair da conta encerra a sessão neste dispositivo, mas não apaga os dados armazenados no servidor. Esta versão ainda não oferece exclusão de conta e dados dentro do aplicativo; essa solicitação precisa ser tratada pelo responsável pelo projeto antes de uma distribuição pública.',
    ),
    (
      '6. Compartilhamento e proteção',
      'Os dados são usados para fornecer as funções do aplicativo e não são vendidos. O projeto usa autenticação e filtros por usuário na API e no banco; nenhum serviço conectado à internet pode prometer risco zero.',
    ),
  ];
}

class LegalDocumentContent extends StatelessWidget {
  const LegalDocumentContent({
    super.key,
    required this.kind,
    this.onReadToEnd,
    this.controller,
  });

  final LegalDocumentKind kind;
  final ValueChanged<bool>? onReadToEnd;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final terms = kind == LegalDocumentKind.terms;
    final sections = terms
        ? LegalPage.termsSections
        : LegalPage.privacySections;
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.extentAfter <= 24) onReadToEnd?.call(true);
        return false;
      },
      child: ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: HomePage.painel,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: HomePage.borda),
            ),
            child: const Row(
              children: [
                Icon(Icons.shield_outlined, color: HomePage.laranja, size: 28),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Moto Ride · versão de demonstração',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Texto do projeto acadêmico; revise antes de distribuir publicamente.',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            terms ? 'Termos de uso' : 'Política de privacidade',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 6),
          Text(
            'Última atualização: 6 de dezembro de 2026',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          for (final section in sections) ...[
            Text(
              section.$1,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              section.$2,
              style: TextStyle(
                height: 1.5,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
          ],
        ],
      ),
    );
  }
}
