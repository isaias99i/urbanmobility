import '../entities/route_result.dart';

/// Contrato para calcular rotas.
abstract class RoutingRepository {
  /// Calcula a rota entre origem e destino.
  Future<RouteResult?> getRoute({
    required double originLat,
    required double originLon,
    required double destinationLat,
    required double destinationLon,
  });
}
