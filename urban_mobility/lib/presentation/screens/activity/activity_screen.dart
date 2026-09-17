import 'package:flutter/material.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/repositories/mock_trip_repository.dart';
import '../../controllers/activity_controller.dart';
import '../../widgets/section_header.dart';
import '../../widgets/trip_card.dart';

/// Tela que exibe o histórico de viagens.
class ActivityScreen extends StatefulWidget {
  /// Cria a tela de atividade.
  const ActivityScreen({super.key});

  @override
  /// Cria o estado responsável pela tela.
  State<ActivityScreen> createState() => _ActivityScreenState();
}

/// Estado da tela de atividade com carregamento mockado.
class _ActivityScreenState extends State<ActivityScreen> {
  late final ActivityController _controller;

  @override
  /// Inicializa o controller e carrega o histórico.
  void initState() {
    // Inicializa o controller e carrega a lista de viagens.
    super.initState();
    _controller = ActivityController(tripRepository: MockTripRepository())
      ..load();
  }

  @override
  /// Libera o controller ao sair da tela.
  void dispose() {
    // Libera o controller ao sair da tela.
    _controller.dispose();
    super.dispose();
  }

  @override
  /// Constrói a UI da tela de atividade.
  Widget build(BuildContext context) {
    // Observa as mudanças do controller para atualizar a lista.
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final trips = _controller.trips;
        final palette = context.palette;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.md),
            Text(
              'Atividade',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Acompanhe seus deslocamentos recentes.',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: palette.textSecondary),
            ),
            const SizedBox(height: AppSpacing.lg),
            const SectionHeader(title: 'Histórico'),
            const SizedBox(height: AppSpacing.md),
            if (trips.isEmpty)
              Expanded(
                child: Center(
                  child: Text(
                    'Nenhuma viagem encontrada',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: palette.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              )
            else
              Expanded(
                child: ListView.separated(
                  itemCount: trips.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (context, index) {
                    return TripCard(trip: trips[index]);
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}
