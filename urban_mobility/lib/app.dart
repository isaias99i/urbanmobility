import 'package:flutter/material.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_mode_controller.dart';

/// Define a configuração principal do aplicativo.
class UrbanMobilityApp extends StatefulWidget {
  /// Constrói o widget raiz com tema e roteamento.
  const UrbanMobilityApp({super.key});

  /// Constrói a árvore principal com tema e rotas.
  @override
  State<UrbanMobilityApp> createState() => _UrbanMobilityAppState();
}

class _UrbanMobilityAppState extends State<UrbanMobilityApp> {
  @override
  /// Carrega as preferências persistidas (ex.: tema).
  void initState() {
    // Inicializa preferências antes de desenhar a árvore final.
    super.initState();
    ThemeModeController.instance.load();
  }

  @override
  /// Constrói a árvore principal com tema e rotas.
  Widget build(BuildContext context) {
    // Reage a mudanças no ThemeMode e atualiza o MaterialApp.
    return AnimatedBuilder(
      animation: ThemeModeController.instance,
      builder: (context, _) {
        return MaterialApp.router(
          title: 'Mobilidade Urbana',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeModeController.instance.themeMode,
          routerConfig: AppRouter.router,
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}
