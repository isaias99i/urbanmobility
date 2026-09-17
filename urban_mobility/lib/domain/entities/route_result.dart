import 'route_point.dart';

/// Representa o resultado de uma rota.
class RouteResult {
  /// Cria o resultado da rota.
  const RouteResult({
    required this.points,
    this.distanceMeters,
    this.travelTimeSeconds,
  });

  /// Lista de pontos que formam a rota.
  final List<RoutePoint> points;

  /// Distancia total em metros.
  final int? distanceMeters;

  /// Tempo total em segundos.
  final int? travelTimeSeconds;
}
