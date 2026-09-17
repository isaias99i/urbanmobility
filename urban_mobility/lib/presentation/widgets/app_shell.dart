import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/app_spacing.dart';
import 'app_background.dart';

/// Mantém a estrutura comum com Bottom Navigation.
class AppShell extends StatelessWidget {
  /// Constrói o shell com localização atual e conteúdo.
  const AppShell({
    super.key,
    required this.child,
    required this.currentLocation,
  });

  final Widget child;
  final String currentLocation;

  /// Calcula o índice da aba a partir da rota atual.
  int _currentIndex() {
    // Converte a rota atual no índice da aba.
    if (currentLocation.startsWith('/activity')) {
      return 1;
    }
    if (currentLocation.startsWith('/account')) {
      return 2;
    }
    return 0;
  }

  @override
  /// Constrói o layout com navegação inferior.
  Widget build(BuildContext context) {
    // Exibe o layout com background e bottom navigation.
    final palette = context.palette;
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: Stack(
        children: [
          const AppBackground(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: child,
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: palette.shadow,
              blurRadius: 16,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: BottomNavigationBar(
            currentIndex: _currentIndex(),
            onTap: (index) {
              // Atualiza a rota ao trocar de aba.
              switch (index) {
                case 1:
                  context.go('/activity');
                  break;
                case 2:
                  context.go('/account');
                  break;
                default:
                  context.go('/');
              }
            },
            backgroundColor: Colors.transparent,
            elevation: 0,
            selectedItemColor: palette.primary,
            unselectedItemColor: palette.textSecondary,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_rounded),
                label: 'Início',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.receipt_long_rounded),
                label: 'Atividade',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_rounded),
                label: 'Conta',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
