import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/config/tomtom_config.dart';
import '../../domain/entities/place_suggestion.dart';
import '../../domain/repositories/search_repository.dart';

/// Implementacao de busca usando o Search API da TomTom.
class TomTomSearchRepository implements SearchRepository {
  /// Cria o repositorio com um cliente HTTP opcional.
  TomTomSearchRepository({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  @override
  /// Busca sugestoes usando o endpoint de autocomplete.
  Future<List<PlaceSuggestion>> getSuggestions({
    required String query,
    double? latitude,
    double? longitude,
  }) async {
    final sanitizedQuery = query.trim();
    if (sanitizedQuery.isEmpty || TomTomConfig.apiKey == 'TOMTOM_API_KEY') {
      return [];
    }

    // Para buscas curtas, o typeahead costuma retornar resultados melhores.
    if (sanitizedQuery.length < 4) {
      final typeahead = await _fetchTypeahead(
        query: sanitizedQuery,
        latitude: latitude,
        longitude: longitude,
      );
      if (typeahead.isNotEmpty) {
        return typeahead;
      }
    }

    final autocomplete = await _fetchAutocomplete(
      query: sanitizedQuery,
      latitude: latitude,
      longitude: longitude,
    );
    if (autocomplete.isNotEmpty) {
      return autocomplete;
    }

    return _fetchTypeahead(
      query: sanitizedQuery,
      latitude: latitude,
      longitude: longitude,
    );
  }

  @override
  /// Busca detalhes completos de um destino.
  Future<PlaceSuggestion?> getPlaceDetails({
    required String query,
    double? latitude,
    double? longitude,
  }) async {
    final sanitizedQuery = query.trim();
    if (sanitizedQuery.isEmpty || TomTomConfig.apiKey == 'TOMTOM_API_KEY') {
      return null;
    }

    final encodedQuery = Uri.encodeComponent(sanitizedQuery);
    final uri = Uri.parse(
      '${TomTomConfig.searchBaseUrl}/search/2/search/$encodedQuery.json',
    ).replace(
      queryParameters: {
        'key': TomTomConfig.apiKey,
        'limit': '1',
        'language': TomTomConfig.language,
        if (TomTomConfig.countrySet.isNotEmpty)
          'countrySet': TomTomConfig.countrySet,
        if (latitude != null) 'lat': latitude.toString(),
        if (longitude != null) 'lon': longitude.toString(),
      },
    );

    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      return null;
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final results = decoded['results'];
    if (results is! List || results.isEmpty) {
      return null;
    }

    final first = results.first;
    if (first is! Map<String, dynamic>) {
      return null;
    }

    return _mapSuggestion(first);
  }

  /// Converte o payload da TomTom em sugestao local.
  PlaceSuggestion? _mapSuggestion(Map<String, dynamic> raw) {
    final id = raw['id']?.toString();
    final poi = raw['poi'] as Map<String, dynamic>?;
    final address = raw['address'] as Map<String, dynamic>?;
    final position = raw['position'] as Map<String, dynamic>?;

    final title = (poi?['name'] ?? address?['freeformAddress'] ?? '').toString();
    final subtitle = (address?['freeformAddress'] ?? '').toString();

    if (id == null || title.isEmpty) {
      return null;
    }

    return PlaceSuggestion(
      id: id,
      title: title,
      subtitle: subtitle.isEmpty ? 'Sugestao TomTom' : subtitle,
      latitude: (position?['lat'] as num?)?.toDouble(),
      longitude: (position?['lon'] as num?)?.toDouble(),
    );
  }

  Future<List<PlaceSuggestion>> _fetchAutocomplete({
    required String query,
    double? latitude,
    double? longitude,
  }) async {
    final encodedQuery = Uri.encodeComponent(query);
    final uri = Uri.parse(
      '${TomTomConfig.searchBaseUrl}/search/2/autocomplete/$encodedQuery.json',
    ).replace(
      queryParameters: {
        'key': TomTomConfig.apiKey,
        'limit': '6',
        'language': TomTomConfig.language,
        if (TomTomConfig.countrySet.isNotEmpty)
          'countrySet': TomTomConfig.countrySet,
        if (latitude != null) 'lat': latitude.toString(),
        if (longitude != null) 'lon': longitude.toString(),
      },
    );

    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      return [];
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final results = decoded['results'];
    if (results is! List) {
      return [];
    }

    return results
        .whereType<Map<String, dynamic>>()
        .map(_mapSuggestion)
        .whereType<PlaceSuggestion>()
        .toList();
  }

  Future<List<PlaceSuggestion>> _fetchTypeahead({
    required String query,
    double? latitude,
    double? longitude,
  }) async {
    final encodedQuery = Uri.encodeComponent(query);
    final uri = Uri.parse(
      '${TomTomConfig.searchBaseUrl}/search/2/search/$encodedQuery.json',
    ).replace(
      queryParameters: {
        'key': TomTomConfig.apiKey,
        'limit': '6',
        'typeahead': 'true',
        'language': TomTomConfig.language,
        if (TomTomConfig.countrySet.isNotEmpty)
          'countrySet': TomTomConfig.countrySet,
        if (latitude != null) 'lat': latitude.toString(),
        if (longitude != null) 'lon': longitude.toString(),
      },
    );

    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      return [];
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final results = decoded['results'];
    if (results is! List) {
      return [];
    }

    return results
        .whereType<Map<String, dynamic>>()
        .map(_mapSuggestion)
        .whereType<PlaceSuggestion>()
        .toList();
  }
}
