import 'package:flutter/material.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/repositories/geolocator_location_repository.dart';
import '../../../data/repositories/mock_promo_repository.dart';
import '../../../data/repositories/mock_user_repository.dart';
import '../../../data/repositories/local_map_config_repository.dart';
import '../../../data/repositories/local_pricing_repository.dart';
import '../../../data/repositories/tomtom_routing_repository.dart';
import '../../../data/repositories/tomtom_search_repository.dart';
import '../../controllers/home_controller.dart';
import '../../widgets/promo_card.dart';
import '../../widgets/map_mock.dart';
import '../../widgets/tomtom_map_view.dart';
import '../../widgets/section_header.dart';
import '../../../domain/entities/place_suggestion.dart';

/// Tela inicial com mapa mockado e painel inferior.
class HomeScreen extends StatefulWidget {
  /// Cria a tela inicial.
  const HomeScreen({super.key});

  @override
  /// Cria o estado responsável por controlar a tela.
  State<HomeScreen> createState() => _HomeScreenState();
}

/// Estado da tela inicial com dados mockados.
class _HomeScreenState extends State<HomeScreen> {
  late final HomeController _controller;
  late final TextEditingController _destinationController;
  late final FocusNode _destinationFocusNode;
  TomTomMapController? _mapController;
  String? _lastPositionKey;
  String? _lastDestinationKey;
  String? _lastRouteKey;

  @override
  /// Inicializa o controller e o carregamento inicial.
  void initState() {
    // Inicializa o controller e carrega os dados da tela.
    super.initState();
    _controller = HomeController(
      userRepository: MockUserRepository(),
      promoRepository: MockPromoRepository(),
      mapConfigRepository: LocalMapConfigRepository(),
      locationRepository: GeolocatorLocationRepository(),
      searchRepository: TomTomSearchRepository(),
      routingRepository: TomTomRoutingRepository(),
      pricingRepository: LocalPricingRepository(),
    )..load();
    _destinationController = TextEditingController();
    _destinationFocusNode = FocusNode();
    _destinationFocusNode.addListener(() {
      // Atualiza o layout quando o foco do campo muda.
      setState(() {});
    });
  }

  @override
  /// Descarta recursos do controller.
  void dispose() {
    // Libera o controller ao sair da tela.
    _controller.dispose();
    _destinationController.dispose();
    _destinationFocusNode.dispose();
    super.dispose();
  }

  @override
  /// Constrói a UI da tela inicial.
  Widget build(BuildContext context) {
    // Reage às mudanças do controller para atualizar o layout.
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final userName = _controller.user?.name ?? 'Usuário';
        final hasSearchQuery = _controller.searchQuery.trim().isNotEmpty;
        final showSuggestions =
            _destinationFocusNode.hasFocus &&
            (hasSearchQuery || _controller.isSearching);
        final palette = context.palette;
        final colorScheme = Theme.of(context).colorScheme;
        WidgetsBinding.instance.addPostFrameCallback((_) => _syncMap());
        return LayoutBuilder(
          builder: (context, constraints) {
            final maxHeight = constraints.maxHeight;
            // Garante altura minima para exibir alca + campo + botao sem overflow.
            const minSheetPixels = 120.0;
            final minSheetExtent = (minSheetPixels / maxHeight)
                .clamp(0.14, 0.3)
                .toDouble();
            const maxSheetExtent = 0.62;
            final sheetHeight = maxHeight * _controller.sheetExtent;

            return Column(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Olá, $userName 👋',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Pronto para sua próxima viagem?',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: palette.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Expanded(
                        child: _controller.mapConfig == null
                            ? const MapMock()
                            : TomTomMapView(
                                key: ValueKey(
                                  'tomtom_${_controller.mapConfig!.latitude.toStringAsFixed(5)}_${_controller.mapConfig!.longitude.toStringAsFixed(5)}_${_controller.mapConfig!.zoom.toStringAsFixed(2)}',
                                ),
                                config: _controller.mapConfig!,
                                onMapReady: (controller) {
                                  _mapController = controller;
                                  _lastPositionKey = null;
                                  _lastDestinationKey = null;
                                  _lastRouteKey = null;
                                  _syncMap();
                                },
                              ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: sheetHeight,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOut,
                    padding: const EdgeInsets.only(
                      top: AppSpacing.sm,
                      left: AppSpacing.md,
                      right: AppSpacing.md,
                      bottom: AppSpacing.md,
                    ),
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(28),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: palette.shadow,
                          blurRadius: 18,
                          offset: const Offset(0, -8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: () {
                            // Alterna entre tamanhos mÍnimo e mÁximo ao tocar.
                            final targetExtent =
                                _controller.sheetExtent <
                                    (minSheetExtent + maxSheetExtent) / 2
                                ? maxSheetExtent
                                : minSheetExtent;
                            _controller.setSheetExtent(
                              targetExtent,
                              min: minSheetExtent,
                              max: maxSheetExtent,
                            );
                          },
                          onVerticalDragUpdate: (details) {
                            // Ajusta a altura do painel de forma fluida durante o arrasto.
                            final delta = details.delta.dy / maxHeight;
                            final nextExtent = _controller.sheetExtent - delta;
                            _controller.setSheetExtent(
                              nextExtent,
                              min: minSheetExtent,
                              max: maxSheetExtent,
                            );
                          },
                        child: Container(
                          width: 80,
                          height: 16,
                          decoration: BoxDecoration(
                              color: palette.handle,
                              borderRadius: BorderRadius.circular(999),
                            ),
                        ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                readOnly: false,
                                controller: _destinationController,
                                focusNode: _destinationFocusNode,
                                onChanged: _controller.updateSearchQuery,
                                onSubmitted: (_) => _controller.requestRoute(),
                                textInputAction: TextInputAction.search,
                                decoration: InputDecoration(
                                  hintText: 'Para onde vamos?',
                                  prefixIcon: const Icon(
                                    Icons.search_rounded,
                                    size: 22,
                                  ),
                                  suffixIcon: hasSearchQuery
                                      ? IconButton(
                                          onPressed: () {
                                            // Limpa o texto e as sugestoes atuais.
                                            _destinationController.clear();
                                            _controller.clearSearch();
                                          },
                                          icon: const Icon(Icons.close_rounded),
                                        )
                                      : null,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            ElevatedButton(
                              onPressed: _controller.isRouting
                                  ? null
                                  : () {
                                      // Solicita o calculo da rota para o destino.
                                      _controller.requestRoute();
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: colorScheme.primary,
                                foregroundColor: colorScheme.onPrimary,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: _controller.isRouting
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text('Agendar'),
                            ),
                          ],
                        ),
                        if (_controller.routingError != null)
                          Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.sm),
                            child: Text(
                              _controller.routingError!,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: Colors.redAccent),
                            ),
                          ),
                        if (_controller.activeRoute != null)
                          Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.sm),
                            child: _buildRouteSummary(context),
                          ),
                        const SizedBox(height: AppSpacing.sm),
                        Expanded(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: showSuggestions
                                ? _buildSuggestions(
                                    context,
                                    _controller.suggestions,
                                    _controller.isSearching,
                                    _controller.searchError,
                                  )
                                : _buildHighlights(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  /// Sincroniza o estado do mapa com dados do controller.
  void _syncMap() {
    final controller = _mapController;
    if (controller == null) {
      return;
    }

    final position = _controller.currentPosition;
    if (position != null) {
      final key = '${position.latitude}_${position.longitude}';
      if (_lastPositionKey != key) {
        _lastPositionKey = key;
        controller.setUserLocation(
          latitude: position.latitude,
          longitude: position.longitude,
        );
      }
    }

    final destination = _controller.selectedSuggestion;
    final destLat = destination?.latitude;
    final destLon = destination?.longitude;
    if (destLat != null && destLon != null) {
      final key = '${destLat}_$destLon';
      if (_lastDestinationKey != key) {
        _lastDestinationKey = key;
        controller.setDestination(latitude: destLat, longitude: destLon);
      }
    } else if (_lastDestinationKey != null) {
      _lastDestinationKey = null;
      controller.clearDestination();
    }

    final route = _controller.activeRoute;
    if (route != null) {
      final first = route.points.first;
      final last = route.points.last;
      final key = '${route.points.length}_${first.latitude}_${last.longitude}';
      if (_lastRouteKey != key) {
        _lastRouteKey = key;
        controller.setRoute(route.points);
      }
    } else if (_lastRouteKey != null) {
      _lastRouteKey = null;
      controller.clearRoute();
    }
  }

  /// Constroi o resumo da rota com distancia e tempo.
  Widget _buildRouteSummary(BuildContext context) {
    final route = _controller.activeRoute;
    if (route == null) {
      return const SizedBox.shrink();
    }
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: palette.surfaceMuted,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(Icons.route_rounded, color: palette.primary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Resumo da rota',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_formatDistance(route.distanceMeters)} | ${_formatDuration(route.travelTimeSeconds)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
                if (_controller.fareEstimate != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Estimativa: ${_formatCurrency(_controller.fareEstimate!.total, _controller.fareEstimate!.currency)}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }

  /// Formata a distancia da rota em km ou metros.
  String _formatDistance(int? meters) {
    if (meters == null) {
      return 'Distancia indisponivel';
    }
    if (meters < 1000) {
      return '$meters m';
    }
    final km = meters / 1000;
    return '${km.toStringAsFixed(1)} km';
  }

  /// Formata o tempo da rota em minutos ou horas.
  String _formatDuration(int? seconds) {
    if (seconds == null) {
      return 'Tempo indisponivel';
    }
    final totalMinutes = (seconds / 60).round();
    if (totalMinutes < 60) {
      return '$totalMinutes min';
    }
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    return '${hours}h ${minutes}min';
  }

  /// Formata um valor monetario simples para exibicao.
  String _formatCurrency(double value, String currency) {
    final fixed = value.toStringAsFixed(2).replaceAll('.', ',');
    if (currency == 'BRL') {
      return 'R\$ $fixed';
    }
    return '$currency $fixed';
  }

  /// Constroi a lista de sugestoes do destino.
  Widget _buildSuggestions(
    BuildContext context,
    List<PlaceSuggestion> suggestions,
    bool isSearching,
    String? error,
  ) {
    final palette = context.palette;
    if (isSearching) {
      return const Center(child: CircularProgressIndicator());
    }

    if (error != null) {
      return Center(
        child: Text(
          error,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: palette.textSecondary),
        ),
      );
    }

    if (suggestions.isEmpty) {
      return Center(
        child: Text(
          'Nenhuma sugestao encontrada.',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: palette.textSecondary),
        ),
      );
    }

    return ListView.separated(
      itemCount: suggestions.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final suggestion = suggestions[index];
        return ListTile(
          leading: const Icon(Icons.place_outlined),
          title: Text(suggestion.title),
          subtitle: Text(suggestion.subtitle),
          onTap: () {
            // Atualiza o campo de destino com a sugestao escolhida.
            _destinationController.text = suggestion.title;
            _destinationController.selection = TextSelection.fromPosition(
              TextPosition(offset: _destinationController.text.length),
            );
            _controller.selectSuggestion(suggestion);
            _controller.requestRoute();
            _destinationFocusNode.unfocus();
          },
        );
      },
    );
  }

  /// Constroi o conteudo de destaques do painel inferior.
  Widget _buildHighlights(BuildContext context) {
    final palette = context.palette;
    return ClipRect(
      child: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: AppSpacing.lg),
            const SectionHeader(title: 'Destaques do dia'),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 130,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: _controller.promos
                    .map((promo) => PromoCard(promo: promo))
                    .toList(),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: palette.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.local_taxi_rounded,
                    color: palette.primary,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Novas rotas sustentaveis disponiveis na cidade.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
