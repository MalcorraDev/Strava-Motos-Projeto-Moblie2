import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/strava_api.dart';
import '../services/app_preferences.dart';
import 'home_page.dart';
import 'legal_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Map<String, dynamic>? _profile;
  Map<String, dynamic>? _premiumSummary;
  bool _loading = true;
  bool _activatingPremium = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await StravaApi.perfil();
      Map<String, dynamic>? summary;
      if (data['premium'] == true) {
        try {
          summary = await StravaApi.resumoPremium();
        } catch (_) {
          // Keep account/profile available if the report endpoint is not deployed yet.
        }
      }
      if (!mounted) return;
      setState(() {
        _profile = data;
        _premiumSummary = summary;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _activatePremiumTest() async {
    if (_activatingPremium) return;
    setState(() => _activatingPremium = true);
    try {
      await StravaApi.ativarPremiumTeste();
      await _loadProfile();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Premium de teste ativado por R\$ 0,00.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    } finally {
      if (mounted) setState(() => _activatingPremium = false);
    }
  }

  Future<void> _showPremiumPaywall() async {
    final activate = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.workspace_premium_rounded,
          color: HomePage.laranja,
          size: 34,
        ),
        title: const Text('Conheça o Moto Ride Premium'),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _paywallComparisonHeader(),
                _paywallComparisonRow(
                  'Registrar viagens GPS',
                  free: true,
                  premium: true,
                ),
                _paywallComparisonRow(
                  'Histórico e métricas básicas',
                  free: true,
                  premium: true,
                ),
                _paywallComparisonRow(
                  'Cadastro de motocicletas',
                  free: true,
                  premium: true,
                ),
                _paywallComparisonRow(
                  'Consumo médio km/L',
                  free: false,
                  premium: true,
                ),
                _paywallComparisonRow(
                  'Estimativa de combustível',
                  free: false,
                  premium: true,
                ),
                _paywallComparisonRow(
                  'Salvar viagens para consultar offline',
                  free: false,
                  premium: true,
                ),
                _paywallComparisonRow(
                  'Relatório de desempenho · 6 meses',
                  free: false,
                  premium: true,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Demonstração: R\$ 0,00, sem cobrança. A ativação depende da liberação da conta pela API. Ainda não há assinatura ou pagamento pela loja.',
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Agora não'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: HomePage.laranja,
              foregroundColor: Colors.white,
            ),
            child: const Text('Ativar teste · R\$ 0,00'),
          ),
        ],
      ),
    );
    if (activate == true && mounted) await _activatePremiumTest();
  }

  Widget _paywallComparisonHeader() => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      children: [
        const Expanded(flex: 6, child: Text('RECURSO')),
        _paywallPlanLabel('FREE'),
        _paywallPlanLabel('PREMIUM'),
      ],
    ),
  );

  Widget _paywallPlanLabel(String label) => SizedBox(
    width: 58,
    child: Text(
      label,
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: HomePage.laranja,
        fontSize: 9,
        fontWeight: FontWeight.w900,
        letterSpacing: .5,
      ),
    ),
  );

  Widget _paywallComparisonRow(
    String feature, {
    required bool free,
    required bool premium,
  }) => Container(
    padding: const EdgeInsets.symmetric(vertical: 9),
    decoration: BoxDecoration(
      border: Border(
        top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
    ),
    child: Row(
      children: [
        Expanded(
          flex: 6,
          child: Text(feature, style: const TextStyle(fontSize: 12)),
        ),
        _paywallCheck(free),
        _paywallCheck(premium),
      ],
    ),
  );

  Widget _paywallCheck(bool available) => SizedBox(
    width: 58,
    child: Icon(
      available ? Icons.check_circle_rounded : Icons.remove_circle_outline,
      color: available ? HomePage.verde : Colors.white38,
      size: 18,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final authUser = Supabase.instance.client.auth.currentUser;
    final metadata = authUser?.userMetadata ?? const <String, dynamic>{};
    final googleName = (metadata['full_name'] ?? metadata['name'])
        ?.toString()
        .trim();
    final storedName = _profile?['nome']?.toString().trim();
    final isPlaceholder =
        storedName == null ||
        storedName.isEmpty ||
        RegExp(
          r'^(usuario teste|usuário teste|nome não informado)$',
          caseSensitive: false,
        ).hasMatch(storedName);
    final name = isPlaceholder && googleName?.isNotEmpty == true
        ? googleName
        : storedName;
    final email = _profile?['email']?.toString().trim();
    final photoUrl =
        (_profile?['foto_url'] ?? metadata['avatar_url'] ?? metadata['picture'])
            ?.toString();
    final premium = _profile?['premium'] == true;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meu Perfil'),
        actions: [
          IconButton(
            onPressed: _loadProfile,
            tooltip: 'Atualizar perfil',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off,
                      size: 48,
                      color: Colors.redAccent,
                    ),
                    const SizedBox(height: 12),
                    Text(_error!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _loadProfile,
                      child: const Text('Tentar novamente'),
                    ),
                  ],
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadProfile,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color:
                          Theme.of(context).cardTheme.color ??
                          Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? const Color(0xFF35302E)
                            : const Color(0xFFF0E8E4),
                      ),
                    ),
                    child: Row(
                      children: [
                        ClipOval(
                          child: photoUrl != null && photoUrl.isNotEmpty
                              ? Image.network(
                                  photoUrl,
                                  width: 68,
                                  height: 68,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => _avatarFallback(),
                                )
                              : _avatarFallback(),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'SEU PERFIL',
                                style: TextStyle(
                                  color: HomePage.laranja,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                name?.isNotEmpty == true
                                    ? name!
                                    : 'Nome não informado',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                email?.isNotEmpty == true
                                    ? email!
                                    : 'E-mail não informado',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFF827B77),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(19),
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? const Color(0xFF1A1C20)
                          : HomePage.laranja,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? const Color(0xFF30343A)
                            : HomePage.laranja,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.workspace_premium,
                              color: HomePage.laranja,
                              size: 30,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                premium
                                    ? 'Moto Ride Premium'
                                    : 'Moto Ride Gratuito',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          premium
                              ? 'Sua conta possui acesso Premium.'
                              : 'Sua conta ainda não possui assinatura Premium.',
                          style: TextStyle(
                            color:
                                Theme.of(context).brightness == Brightness.dark
                                ? const Color(0xFFB6BBC4)
                                : Colors.white,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 14),
                        if (!premium) ...[
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _activatingPremium
                                  ? null
                                  : _showPremiumPaywall,
                              icon: _activatingPremium
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.workspace_premium_outlined,
                                      size: 18,
                                    ),
                              label: Text(
                                _activatingPremium
                                    ? 'ATIVANDO...'
                                    : 'ATIVAR PREMIUM DE TESTE · R\$ 0,00',
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: HomePage.laranja,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Disponível somente para contas autorizadas na Vercel enquanto o modo de teste estiver ligado.',
                            style: TextStyle(
                              fontSize: 11,
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (premium && _premiumSummary != null) ...[
                    _premiumInsightsCard(context, _premiumSummary!),
                    const SizedBox(height: 22),
                  ],
                  const Text(
                    'Aparência',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  Card(
                    child: SwitchListTile.adaptive(
                      secondary: Icon(
                        AppPreferences.themeMode.value == ThemeMode.dark
                            ? Icons.dark_mode_rounded
                            : Icons.light_mode_rounded,
                        color: HomePage.laranja,
                      ),
                      title: const Text('Modo escuro'),
                      subtitle: const Text(
                        'Salvar esta preferência neste dispositivo.',
                      ),
                      value: AppPreferences.themeMode.value == ThemeMode.dark,
                      activeThumbColor: HomePage.laranja,
                      onChanged: AppPreferences.setDarkMode,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: ListTile(
                      leading: const Icon(
                        Icons.watch_rounded,
                        color: HomePage.laranja,
                      ),
                      title: const Text('Prévia de smartwatch'),
                      subtitle: const Text(
                        'Exibir a navegação em uma área quadrada compacta.',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => AppPreferences.setWatchMode(true),
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Legal e privacidade',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.description_outlined),
                      title: const Text('Termos de uso'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const LegalPage(kind: LegalDocumentKind.terms),
                        ),
                      ),
                    ),
                  ),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.privacy_tip_outlined),
                      title: const Text('Política de privacidade'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const LegalPage(kind: LegalDocumentKind.privacy),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Conta',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 5,
                      ),
                      leading: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF0E9),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.verified_user_outlined,
                          color: HomePage.laranja,
                        ),
                      ),
                      title: const Text(
                        'Conta Google conectada',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        email?.isNotEmpty == true
                            ? email!
                            : 'E-mail não informado',
                      ),
                      trailing: const Icon(
                        Icons.check_circle,
                        color: Color(0xFF42A75A),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 5,
                      ),
                      leading: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEEEE),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.logout,
                          color: Colors.redAccent,
                        ),
                      ),
                      title: const Text(
                        'Sair da conta',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: const Text(
                        'Encerrar a sessão neste dispositivo.',
                      ),
                      onTap: () async {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (dialogContext) => AlertDialog(
                            title: const Text('Sair da conta?'),
                            content: const Text(
                              'Você precisará entrar novamente para acessar o aplicativo.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.pop(dialogContext, false),
                                child: const Text('Cancelar'),
                              ),
                              FilledButton(
                                onPressed: () =>
                                    Navigator.pop(dialogContext, true),
                                child: const Text('Sair'),
                              ),
                            ],
                          ),
                        );
                        if (confirmed == true) {
                          await Supabase.instance.client.auth.signOut();
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _avatarFallback() => Container(
    width: 68,
    height: 68,
    color: HomePage.preto,
    alignment: Alignment.center,
    child: const Icon(Icons.person, size: 38, color: Colors.white),
  );

  Widget _premiumInsightsCard(
    BuildContext context,
    Map<String, dynamic> summary,
  ) {
    final months =
        (summary['meses'] as List?)
            ?.whereType<Map>()
            .map((month) => Map<String, dynamic>.from(month))
            .toList() ??
        const <Map<String, dynamic>>[];
    final maxDistance = months.fold<double>(
      0,
      (max, month) => max > ((month['distancia_km'] as num?)?.toDouble() ?? 0)
          ? max
          : ((month['distancia_km'] as num?)?.toDouble() ?? 0),
    );

    String number(String key, {int decimals = 1}) =>
        ((summary[key] as num?)?.toDouble() ?? 0)
            .toStringAsFixed(decimals)
            .replaceAll('.', ',');
    final totalMinutes =
        ((summary['duracao_total_segundos'] as num?)?.toInt() ?? 0) ~/ 60;
    final durationText = totalMinutes >= 60
        ? '${totalMinutes ~/ 60}h ${totalMinutes % 60}min'
        : '${totalMinutes}min';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.insights_rounded, color: HomePage.laranja),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Desempenho Premium',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                ),
                Text(
                  '6 MESES',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .8,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _insightMetric(
                  context,
                  'DISTÂNCIA',
                  '${number('distancia_total_km')} km',
                ),
                _insightMetric(
                  context,
                  'VIAGENS',
                  '${summary['total_viagens'] ?? 0}',
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _insightMetric(
                  context,
                  'MÉDIA EM MOVIMENTO',
                  '${number('velocidade_media_kmh')} km/h',
                ),
                _insightMetric(
                  context,
                  'COMBUSTÍVEL ESTIMADO',
                  '${number('combustivel_total_litros', decimals: 2)} L',
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _insightMetric(
                  context,
                  'VELOCIDADE MÁXIMA',
                  '${number('velocidade_maxima_kmh')} km/h',
                ),
                _insightMetric(context, 'TEMPO EM VIAGEM', durationText),
              ],
            ),
            const SizedBox(height: 17),
            Text(
              'Quilômetros por mês',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            for (final month in months) ...[
              _monthDistanceRow(context, month, maxDistance),
              if (month != months.last) const SizedBox(height: 8),
            ],
            const SizedBox(height: 10),
            Text(
              'Inclui relatório de pilotagem, estimativa de combustível e viagens salvas offline.',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 11,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _insightMetric(BuildContext context, String label, String value) =>
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: .3,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      );

  Widget _monthDistanceRow(
    BuildContext context,
    Map<String, dynamic> month,
    double maximum,
  ) {
    final key = month['mes']?.toString() ?? '';
    final parts = key.split('-');
    const labels = [
      'JAN',
      'FEV',
      'MAR',
      'ABR',
      'MAI',
      'JUN',
      'JUL',
      'AGO',
      'SET',
      'OUT',
      'NOV',
      'DEZ',
    ];
    final monthNumber = parts.length == 2 ? int.tryParse(parts[1]) ?? 0 : 0;
    final label = monthNumber >= 1 && monthNumber <= 12
        ? labels[monthNumber - 1]
        : key;
    final distance = (month['distancia_km'] as num?)?.toDouble() ?? 0;
    final fraction = maximum > 0 ? (distance / maximum).clamp(0.0, 1.0) : 0.0;
    return Row(
      children: [
        SizedBox(
          width: 34,
          child: Text(
            label,
            style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 7,
              backgroundColor: Theme.of(
                context,
              ).colorScheme.surfaceContainerHighest,
              color: HomePage.laranja,
            ),
          ),
        ),
        SizedBox(
          width: 58,
          child: Text(
            '${distance.toStringAsFixed(1).replaceAll('.', ',')} km',
            textAlign: TextAlign.end,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}
