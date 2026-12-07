import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../services/app_preferences.dart';
import 'active_ride_page.dart';
import 'home_page.dart';
import 'routes_page.dart';
import 'bikes_page.dart';
import 'profile_page.dart';

class MainNavigationWrapper extends StatefulWidget {
  const MainNavigationWrapper({super.key, this.watchPreview = false});

  final bool watchPreview;

  @override
  State<MainNavigationWrapper> createState() => _MainNavigationWrapperState();
}

class _MainNavigationWrapperState extends State<MainNavigationWrapper> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    HomePage(),
    RoutesPage(),
    BikesPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    if (!widget.watchPreview) {
      return ValueListenableBuilder<bool>(
        valueListenable: AppPreferences.watchMode,
        builder: (context, watchMode, _) =>
            watchMode ? const _WatchPreviewShell() : _buildPhoneLayout(context),
      );
    }
    return _buildPhoneLayout(context);
  }

  Widget _buildPhoneLayout(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: HomePage.laranja,
        unselectedItemColor: Theme.of(context).colorScheme.onSurfaceVariant,
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF1A1C20)
            : const Color(0xFFFFF8F5),
        elevation: 12,
        iconSize: 23,
        selectedFontSize: 12,
        unselectedFontSize: 11,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.route), label: 'Rotas'),
          BottomNavigationBarItem(
            icon: Icon(Icons.two_wheeler),
            label: 'Motos',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }
}

class _WatchPreviewShell extends StatelessWidget {
  const _WatchPreviewShell();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090A0C),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final side = math
                .min(
                  320.0,
                  math.min(
                    constraints.maxWidth - 24,
                    constraints.maxHeight - 88,
                  ),
                )
                .clamp(160.0, 320.0)
                .toDouble();
            final compactSize = Size.square(side);
            final compactMedia = MediaQuery.of(context).copyWith(
              size: compactSize,
              padding: EdgeInsets.zero,
              viewPadding: EdgeInsets.zero,
              viewInsets: EdgeInsets.zero,
            );

            return Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(18, 8, 18, 10),
                  child: Row(
                    children: [
                      Icon(Icons.watch_rounded, color: HomePage.laranja),
                      SizedBox(width: 9),
                      Text(
                        'PRÉVIA SMARTWATCH',
                        style: TextStyle(
                          color: HomePage.laranja,
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1,
                        ),
                      ),
                      Spacer(),
                      Text(
                        '${side.round()} × ${side.round()}',
                        style: TextStyle(color: Colors.white54, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: Container(
                      width: side,
                      height: side,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: const Color(0xFF121316),
                        borderRadius: BorderRadius.circular(38),
                        border: Border.all(
                          color: const Color(0xFF464A52),
                          width: 3,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black54,
                            blurRadius: 25,
                            offset: Offset(0, 10),
                          ),
                        ],
                      ),
                      child: MediaQuery(
                        data: compactMedia,
                        child: SizedBox(
                          width: side,
                          height: side,
                          child: const _WatchRidePreview(),
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => AppPreferences.setWatchMode(false),
                      icon: const Icon(Icons.phone_android_rounded),
                      label: const Text('VOLTAR À RESOLUÇÃO NORMAL'),
                      style: FilledButton.styleFrom(
                        backgroundColor: HomePage.laranja,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(48),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _WatchRidePreview extends StatelessWidget {
  const _WatchRidePreview();

  @override
  Widget build(BuildContext context) {
    return Navigator(
      onGenerateRoute: (_) => MaterialPageRoute<void>(
        builder: (_) => const _WatchRideStartScreen(),
      ),
    );
  }
}

class _WatchRideStartScreen extends StatelessWidget {
  const _WatchRideStartScreen();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(15),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.two_wheeler_rounded,
          color: HomePage.laranja,
          size: 30,
        ),
        const SizedBox(height: 9),
        const Text(
          'MOTO RIDE',
          style: TextStyle(
            color: HomePage.laranja,
            fontSize: 10,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Pronto para rodar?',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'A viagem será registrada pelo GPS do celular.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white60, fontSize: 9, height: 1.3),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const ActiveRidePage(initialWatchLayout: true),
              ),
            ),
            icon: const Icon(Icons.play_arrow_rounded, size: 16),
            label: const Text(
              'INICIAR VIAGEM',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: HomePage.laranja,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(40),
              padding: EdgeInsets.zero,
            ),
          ),
        ),
      ],
    ),
  );
}
