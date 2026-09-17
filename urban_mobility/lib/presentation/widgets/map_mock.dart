import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';

/// Exibe um mock visual de mapa.
class MapMock extends StatelessWidget {
  /// Cria a área visual simulando um mapa.
  const MapMock({super.key});

  /// Desenha o mock do mapa com linhas e pins.
  @override
  Widget build(BuildContext context) {
    // Monta camadas com linhas e pontos simulando ruas.
    final palette = context.palette;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [palette.mapLand, palette.mapWater],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 30,
            left: 20,
            right: 60,
            child: _MapLine(angle: -0.2),
          ),
          Positioned(
            top: 80,
            left: 60,
            right: 20,
            child: _MapLine(angle: 0.15),
          ),
          Positioned(
            bottom: 60,
            left: 30,
            right: 40,
            child: _MapLine(angle: -0.12),
          ),
          Positioned(
            bottom: 20,
            left: 80,
            right: 80,
            child: _MapLine(angle: 0.05),
          ),
          Positioned(
            top: 60,
            right: 40,
            child: _PinMarker(color: palette.primary),
          ),
          Positioned(
            bottom: 40,
            left: 60,
            child: _PinMarker(color: palette.secondary),
          ),
        ],
      ),
    );
  }
}

/// Desenha linhas simples representando ruas.
class _MapLine extends StatelessWidget {
  /// Cria a linha com rotação simulando ruas.
  const _MapLine({required this.angle});

  final double angle;

  /// Desenha a linha rotacionada do mapa.
  @override
  Widget build(BuildContext context) {
    // Aplica rotação leve para dar dinamismo ao mapa.
    final palette = context.palette;
    return Transform.rotate(
      angle: angle,
      child: Container(
        height: 6,
        decoration: BoxDecoration(
          color: palette.textPrimary.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}

/// Desenha um marcador circular simples.
class _PinMarker extends StatelessWidget {
  /// Cria o marcador colorido.
  const _PinMarker({required this.color});

  final Color color;

  /// Desenha o marcador circular.
  @override
  Widget build(BuildContext context) {
    // Exibe um ponto com aura suave.
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 12,
            spreadRadius: 2,
          ),
        ],
      ),
    );
  }
}
