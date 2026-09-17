import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/app_spacing.dart';
import '../../domain/entities/trip.dart';

/// Exibe um item de viagem na lista.
class TripCard extends StatelessWidget {
  /// Cria o card com os dados da viagem.
  const TripCard({super.key, required this.trip});

  final Trip trip;

  /// Define a cor do status com base no texto.
  Color _statusColor(AppPalette palette) {
    // Define a cor baseada no status da viagem.
    switch (trip.status) {
      case 'Concluída':
        return palette.success;
      case 'Cancelada':
        return palette.danger;
      default:
        return palette.warning;
    }
  }

  @override
  /// Desenha o card com dados da viagem.
  Widget build(BuildContext context) {
    // Monta o layout do card de viagem.
    final palette = context.palette;
    final statusColor = _statusColor(palette);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${trip.origin} ? ${trip.destination}',
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                trip.dateTimeLabel,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: palette.textSecondary),
              ),
              Text(
                trip.priceLabel,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              trip.status,
              style: TextStyle(
                color: statusColor,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
