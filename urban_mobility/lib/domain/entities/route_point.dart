/// Representa um ponto da rota.
class RoutePoint {
  /// Cria um ponto com latitude e longitude.
  const RoutePoint({
    required this.latitude,
    required this.longitude,
  });

  /// Latitude do ponto.
  final double latitude;

  /// Longitude do ponto.
  final double longitude;
}
