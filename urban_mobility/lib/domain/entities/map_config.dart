/// Define configuracoes iniciais do mapa.
class MapConfig {
  /// Cria a configuracao do mapa com camera inicial.
  const MapConfig({
    required this.latitude,
    required this.longitude,
    required this.zoom,
  });

  /// Latitude inicial do mapa.
  final double latitude;

  /// Longitude inicial do mapa.
  final double longitude;

  /// Zoom inicial do mapa.
  final double zoom;
}
