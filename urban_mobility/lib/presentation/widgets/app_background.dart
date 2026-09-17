import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';

/// Exibe o background com gradiente e formas suaves.
class AppBackground extends StatelessWidget {
  /// Constrói o background visual do app.
  const AppBackground({super.key});

  /// Desenha o fundo com gradiente e formas.
  @override
  Widget build(BuildContext context) {
    // Cria um fundo com gradiente e círculos translúcidos.
    final palette = context.palette;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [palette.gradientStart, palette.background],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -40,
            right: -30,
            child: _GlowingCircle(
              color: palette.secondary.withValues(alpha: 0.22),
              size: 160,
            ),
          ),
          Positioned(
            bottom: -60,
            left: -20,
            child: _GlowingCircle(
              color: palette.primary.withValues(alpha: 0.18),
              size: 200,
            ),
          ),
        ],
      ),
    );
  }
}

/// Desenha um círculo suave para decorar o fundo.
class _GlowingCircle extends StatelessWidget {
  /// Cria o círculo com cor e tamanho definidos.
  const _GlowingCircle({required this.color, required this.size});

  final Color color;
  final double size;

  /// Desenha o círculo decorativo.
  @override
  Widget build(BuildContext context) {
    // Aplica um contorno suave em forma de círculo.
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}
