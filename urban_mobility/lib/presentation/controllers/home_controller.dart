import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/entities/promo.dart';
import '../../domain/entities/user.dart';
import '../../domain/entities/map_config.dart';
import '../../domain/entities/location_position.dart';
import '../../domain/entities/place_suggestion.dart';
import '../../domain/entities/route_result.dart';
import '../../core/config/tomtom_config.dart';
import '../../domain/entities/fare_estimate.dart';
import '../../domain/repositories/location_repository.dart';
import '../../domain/repositories/map_config_repository.dart';
import '../../domain/repositories/pricing_repository.dart';
import '../../domain/repositories/promo_repository.dart';
import '../../domain/repositories/routing_repository.dart';
import '../../domain/repositories/search_repository.dart';
import '../../domain/repositories/user_repository.dart';

/// Controla o estado da tela inicial.
class HomeController extends ChangeNotifier {
  /// Cria o controller com seus repositórios.
  HomeController({
    required UserRepository userRepository,
    required PromoRepository promoRepository,
    required MapConfigRepository mapConfigRepository,
    required LocationRepository locationRepository,
    required SearchRepository searchRepository,
    required RoutingRepository routingRepository,
    required PricingRepository pricingRepository,
  })  : _userRepository = userRepository,
        _promoRepository = promoRepository,
        _mapConfigRepository = mapConfigRepository,
        _locationRepository = locationRepository,
        _searchRepository = searchRepository,
        _routingRepository = routingRepository,
        _pricingRepository = pricingRepository;

  final UserRepository _userRepository;
  final PromoRepository _promoRepository;
  final MapConfigRepository _mapConfigRepository;
  final LocationRepository _locationRepository;
  final SearchRepository _searchRepository;
  final RoutingRepository _routingRepository;
  final PricingRepository _pricingRepository;

  User? _user;
  MapConfig? _mapConfig;
  List<Promo> _promos = [];
  LocationPosition? _currentPosition;
  List<PlaceSuggestion> _suggestions = [];
  PlaceSuggestion? _selectedSuggestion;
  String _searchQuery = '';
  bool _isSearching = false;
  String? _searchError;
  RouteResult? _activeRoute;
  FareEstimate? _fareEstimate;
  bool _isRouting = false;
  String? _routingError;
  Timer? _searchDebounce;
  bool _isExpanded = false;
  double _sheetExtent = 0.42;

  /// Retorna o usuário carregado.
  User? get user => _user;

  /// Retorna a lista de promoções.
  List<Promo> get promos => _promos;

  /// Retorna as configuracoes do mapa.
  MapConfig? get mapConfig => _mapConfig;

  /// Retorna a posicao atual quando disponivel.
  LocationPosition? get currentPosition => _currentPosition;

  /// Retorna a lista de sugestoes atuais.
  List<PlaceSuggestion> get suggestions => _suggestions;

  /// Retorna a sugestao selecionada.
  PlaceSuggestion? get selectedSuggestion => _selectedSuggestion;

  /// Retorna o texto digitado no campo de busca.
  String get searchQuery => _searchQuery;

  /// Indica se a busca de sugestoes esta ativa.
  bool get isSearching => _isSearching;

  /// Retorna um erro de busca quando ocorre.
  String? get searchError => _searchError;

  /// Retorna a rota atual quando disponivel.
  RouteResult? get activeRoute => _activeRoute;

  /// Retorna a estimativa de preco atual.
  FareEstimate? get fareEstimate => _fareEstimate;

  /// Indica se a rota esta sendo calculada.
  bool get isRouting => _isRouting;

  /// Retorna um erro ao calcular rota.
  String? get routingError => _routingError;

  /// Indica se o painel está expandido.
  bool get isExpanded => _isExpanded;

  /// Retorna o tamanho atual do painel como proporção da tela.
  double get sheetExtent => _sheetExtent;

  /// Carrega os dados mockados da tela inicial.
  Future<void> load() async {
    await TomTomConfig.hydrateFromNative();
    _user = await _userRepository.getLoggedUser();
    _promos = await _promoRepository.getPromos();
    _mapConfig = await _mapConfigRepository.getInitialConfig();
    // Tenta obter a localização antes de notificar para evitar o mapa iniciar no centro mockado.
    await _loadCurrentLocation(notify: false);
    notifyListeners();
  }

  /// Atualiza a localizacao atual e o centro do mapa.
  Future<void> _loadCurrentLocation({required bool notify}) async {
    final position = await _locationRepository.getCurrentPosition();
    if (position == null) {
      return;
    }

    _currentPosition = position;
    final currentZoom = _mapConfig?.zoom ?? 14.5;
    _mapConfig = MapConfig(
      latitude: position.latitude,
      longitude: position.longitude,
      zoom: currentZoom,
    );
    if (notify) {
      notifyListeners();
    }
  }

  /// Atualiza a consulta e dispara o debounce de sugestoes.
  void updateSearchQuery(String query) {
    _searchQuery = query;
    _searchDebounce?.cancel();
    _selectedSuggestion = null;
    _activeRoute = null;
    _fareEstimate = null;
    _routingError = null;

    if (query.trim().isEmpty) {
      _suggestions = [];
      _selectedSuggestion = null;
      _searchError = null;
      _isSearching = false;
      notifyListeners();
      return;
    }

    _isSearching = true;
    _searchError = null;
    notifyListeners();

    _searchDebounce = Timer(const Duration(milliseconds: 320), () {
      _fetchSuggestions();
    });
  }

  /// Limpa o texto e as sugestoes atuais.
  void clearSearch() {
    _searchQuery = '';
    _suggestions = [];
    _selectedSuggestion = null;
    _searchError = null;
    _activeRoute = null;
    _fareEstimate = null;
    _routingError = null;
    _isSearching = false;
    notifyListeners();
  }

  /// Seleciona uma sugestao para uso futuro.
  void selectSuggestion(PlaceSuggestion suggestion) {
    _searchQuery = suggestion.title;
    _selectedSuggestion = suggestion;
    _suggestions = [];
    _isSearching = false;
    notifyListeners();
  }

  /// Dispara o calculo da rota para a consulta atual.
  Future<void> requestRoute() async {
    final origin = _currentPosition;
    final query = _searchQuery.trim();
    if (origin == null || query.isEmpty) {
      _routingError = 'Informe um destino valido.';
      notifyListeners();
      return;
    }

    _isRouting = true;
    _routingError = null;
    notifyListeners();

    try {
      PlaceSuggestion? destination = _selectedSuggestion;
      if (destination == null ||
          destination.latitude == null ||
          destination.longitude == null) {
        destination = await _searchRepository.getPlaceDetails(
          query: query,
          latitude: origin.latitude,
          longitude: origin.longitude,
        );
      }

      if (destination == null ||
          destination.latitude == null ||
          destination.longitude == null) {
        _routingError = 'Nao foi possivel localizar o destino.';
        _activeRoute = null;
        _isRouting = false;
        notifyListeners();
        return;
      }

      _selectedSuggestion = destination;

      final route = await _routingRepository.getRoute(
        originLat: origin.latitude,
        originLon: origin.longitude,
        destinationLat: destination.latitude!,
        destinationLon: destination.longitude!,
      );

      if (route == null) {
        _routingError = 'Nao foi possivel calcular a rota.';
        _activeRoute = null;
        _fareEstimate = null;
      } else {
        _routingError = null;
        _activeRoute = route;
        if (route.distanceMeters != null && route.travelTimeSeconds != null) {
          _fareEstimate = await _pricingRepository.estimateFare(
            distanceMeters: route.distanceMeters!,
            durationSeconds: route.travelTimeSeconds!,
          );
        } else {
          _fareEstimate = null;
        }
      }
    } catch (_) {
      _routingError = 'Erro ao calcular a rota.';
      _activeRoute = null;
    } finally {
      _isRouting = false;
      notifyListeners();
    }
  }

  /// Busca sugestoes no repositorio remoto.
  Future<void> _fetchSuggestions() async {
    final query = _searchQuery.trim();
    if (query.isEmpty) {
      _isSearching = false;
      notifyListeners();
      return;
    }

    try {
      final results = await _searchRepository.getSuggestions(
        query: query,
        latitude: _currentPosition?.latitude,
        longitude: _currentPosition?.longitude,
      );
      _suggestions = results;
      _searchError = null;
    } catch (_) {
      _searchError = 'Nao foi possivel buscar sugestoes.';
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  /// Alterna o estado expandido do painel inferior.
  void toggleExpanded() {
    _isExpanded = !_isExpanded;
    notifyListeners();
  }

  /// Define explicitamente o estado expandido do painel.
  void setExpanded(bool value) {
    if (_isExpanded == value) {
      return;
    }
    _isExpanded = value;
    notifyListeners();
  }

  /// Atualiza o tamanho do painel com limites definidos.
  void setSheetExtent(double value, {required double min, required double max}) {
    final clampedValue = value.clamp(min, max);
    if (_sheetExtent == clampedValue) {
      return;
    }
    _sheetExtent = clampedValue;
    _isExpanded = _sheetExtent >= (min + max) / 2;
    notifyListeners();
  }

  @override
  /// Libera recursos do controller e cancelamentos pendentes.
  void dispose() {
    _searchDebounce?.cancel();
    super.dispose();
  }
}
