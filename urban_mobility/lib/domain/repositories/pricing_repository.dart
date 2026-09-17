import '../entities/fare_estimate.dart';

/// Contrato para calcular estimativas de preco.
abstract class PricingRepository {
  /// Retorna a estimativa de tarifa baseada em distancia e tempo.
  Future<FareEstimate> estimateFare({
    required int distanceMeters,
    required int durationSeconds,
  });
}
