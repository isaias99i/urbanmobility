import '../entities/place_suggestion.dart';

/// Contrato para buscar sugestoes de destinos.
abstract class SearchRepository {
  /// Retorna sugestoes baseadas no texto digitado.
  Future<List<PlaceSuggestion>> getSuggestions({
    required String query,
    double? latitude,
    double? longitude,
  });

  /// Retorna detalhes de um destino para obter coordenadas precisas.
  Future<PlaceSuggestion?> getPlaceDetails({
    required String query,
    double? latitude,
    double? longitude,
  });
}
