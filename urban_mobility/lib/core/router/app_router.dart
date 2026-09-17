import 'package:go_router/go_router.dart';

import '../../presentation/screens/account/account_screen.dart';
import '../../presentation/screens/activity/activity_screen.dart';
import '../../presentation/screens/home/home_screen.dart';
import '../../presentation/widgets/app_shell.dart';

/// Centraliza as rotas do aplicativo.
class AppRouter {
  /// Previne instância direta do roteador.
  AppRouter._();

  /// Instância do GoRouter com navegação em abas.
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      ShellRoute(
        builder: (context, state, child) {
          // Mantém o layout com Bottom Navigation e conteúdo atual.
          return AppShell(
            currentLocation: state.uri.toString(),
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: '/',
            pageBuilder: (context, state) {
              // Define a tela inicial.
              return const NoTransitionPage(child: HomeScreen());
            },
          ),
          GoRoute(
            path: '/activity',
            pageBuilder: (context, state) {
              // Define a tela de atividade.
              return const NoTransitionPage(child: ActivityScreen());
            },
          ),
          GoRoute(
            path: '/account',
            pageBuilder: (context, state) {
              // Define a tela de conta.
              return const NoTransitionPage(child: AccountScreen());
            },
          ),
        ],
      ),
    ],
  );
}
