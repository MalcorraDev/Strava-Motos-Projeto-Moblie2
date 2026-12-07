import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/app_preferences.dart';
import 'home_page.dart';
import 'legal_page.dart';

class TermsAcceptanceGate extends StatefulWidget {
  const TermsAcceptanceGate({super.key, required this.child});

  final Widget child;

  @override
  State<TermsAcceptanceGate> createState() => _TermsAcceptanceGateState();
}

class _TermsAcceptanceGateState extends State<TermsAcceptanceGate> {
  final ScrollController _termsScrollController = ScrollController();
  bool _hasReadToEnd = false;
  bool _accepted = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _termsScrollController.addListener(_checkScrollPosition);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkScrollPosition());
  }

  void _checkScrollPosition() {
    if (!mounted || !_termsScrollController.hasClients || _hasReadToEnd) return;
    final position = _termsScrollController.position;
    if (position.maxScrollExtent <= 24 || position.extentAfter <= 24) {
      setState(() => _hasReadToEnd = true);
    }
  }

  Future<void> _accept() async {
    if (!_accepted || !_hasReadToEnd || _saving) return;
    setState(() => _saving = true);
    await AppPreferences.acceptCurrentTerms();
    if (mounted) setState(() => _saving = false);
  }

  Future<void> _decline() async {
    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('É necessário concordar para continuar usando o app.'),
        ),
      );
      return;
    }
    await SystemNavigator.pop();
  }

  @override
  void dispose() {
    _termsScrollController
      ..removeListener(_checkScrollPosition)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (AppPreferences.hasAcceptedCurrentTerms) return widget.child;
    return PopScope<Object?>(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text('Antes de começar'),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: LegalDocumentContent(
                  kind: LegalDocumentKind.terms,
                  controller: _termsScrollController,
                  onReadToEnd: (_) {
                    if (!_hasReadToEnd && mounted) {
                      setState(() => _hasReadToEnd = true);
                    }
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  border: Border(
                    top: BorderSide(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _hasReadToEnd
                          ? 'Marque a caixa para confirmar seu aceite.'
                          : 'Role os termos até o final para continuar.',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                    CheckboxListTile.adaptive(
                      value: _accepted,
                      onChanged: _hasReadToEnd
                          ? (value) =>
                                setState(() => _accepted = value ?? false)
                          : null,
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Li e concordo com os termos de uso'),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: _decline,
                            child: const Text('Não concordo'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: FilledButton.icon(
                            onPressed: _accepted && _hasReadToEnd && !_saving
                                ? _accept
                                : null,
                            icon: _saving
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.check_rounded),
                            label: Text(_saving ? 'SALVANDO...' : 'CONCORDO'),
                            style: FilledButton.styleFrom(
                              backgroundColor: HomePage.laranja,
                              foregroundColor: Colors.white,
                              minimumSize: const Size.fromHeight(48),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
