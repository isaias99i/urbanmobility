import 'package:flutter/material.dart';

/// Representa um card promocional exibido no app.
class Promo {
  /// Cria a promoção com título e estilo.
  const Promo({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.accentColor,
  });

  /// Título principal do card.
  final String title;

  /// Texto de apoio do card.
  final String subtitle;

  /// Selo curto do card.
  final String badge;

  /// Cor de destaque do card.
  final Color accentColor;
}
