import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/app_spacing.dart';

/// Exibe avaliação com estrelas e média.
class RatingRow extends StatelessWidget {
  /// Cria a linha de avaliação com nota.
  const RatingRow({super.key, required this.rating});

  final double rating;

  /// Desenha as estrelas e a nota média.
  @override
  Widget build(BuildContext context) {
    // Monta estrelas e média numérica.
    final palette = context.palette;
    return Row(
      children: [
        ...List.generate(
          5,
          (index) => Icon(
            Icons.star_rounded,
            size: 18,
            color: index < rating.floor()
                ? palette.secondary
                : palette.secondary.withValues(alpha: 0.3),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          rating.toStringAsFixed(1),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }
}
