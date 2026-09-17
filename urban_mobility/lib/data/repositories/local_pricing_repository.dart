import '../../domain/entities/fare_estimate.dart';
import '../../domain/repositories/pricing_repository.dart';

/// Implementacao local para estimar tarifa de corrida.
class LocalPricingRepository implements PricingRepository {
  /// Cria a implementacao local com parametros basicos.
  LocalPricingRepository({
    this.baseFare = 4.5,
    this.perKmRate = 2.2,
    this.perMinuteRate = 0.55,
    this.minimumFare = 8.0,
    this.surgeMultiplier = 1.0,
    this.currency = 'BRL',
  });

  /// Tarifa base inicial.
  final double baseFare;

  /// Valor por km rodado.
  final double perKmRate;

  /// Valor por minuto.
  final double perMinuteRate;

  /// Tarifa minima.
  final double minimumFare;

  /// Multiplicador dinamico.
  final double surgeMultiplier;

  /// Moeda utilizada.
  final String currency;

  @override
  /// Calcula a estimativa usando os parametros locais.
  Future<FareEstimate> estimateFare({
    required int distanceMeters,
    required int durationSeconds,
  }) async {
    final distanceKm = distanceMeters / 1000;
    final durationMinutes = durationSeconds / 60;

    final rawFare = baseFare + (distanceKm * perKmRate) + (durationMinutes * perMinuteRate);
    final surgedFare = rawFare * surgeMultiplier;
    final total = surgedFare < minimumFare ? minimumFare : surgedFare;

    return FareEstimate(
      total: _roundCurrency(total),
      currency: currency,
      baseFare: baseFare,
      perKmRate: perKmRate,
      perMinuteRate: perMinuteRate,
      surgeMultiplier: surgeMultiplier,
      distanceKm: distanceKm,
      durationMinutes: durationMinutes,
      minimumFare: minimumFare,
    );
  }

  /// Arredonda o valor para duas casas decimais.
  double _roundCurrency(double value) {
    return double.parse(value.toStringAsFixed(2));
  }
}
