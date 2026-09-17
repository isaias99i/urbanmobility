/// Representa uma sugestao de destino.
class PlaceSuggestion {
  /// Cria uma sugestao com dados minimos.
  const PlaceSuggestion({
    required this.id,
    required this.title,
    required this.subtitle,
    this.latitude,
    this.longitude,
  });

  /// Identificador unico da sugestao.
  final String id;

  /// Titulo principal exibido.
  final String title;

  /// Subtitulo com endereco ou detalhe.
  final String subtitle;

  /// Latitude sugerida quando disponivel.
  final double? latitude;

  /// Longitude sugerida quando disponivel.
  final double? longitude;
}
