/// Representa a estimativa de preco de uma corrida.
class FareEstimate {
  /// Cria uma estimativa com detalhes basicos da tarifa.
  const FareEstimate({
    required this.total,
    required this.currency,
    required this.baseFare,
    required this.perKmRate,
    required this.perMinuteRate,
    required this.surgeMultiplier,
    required this.distanceKm,
    required this.durationMinutes,
    required this.minimumFare,
  });

  /// Valor total estimado.
  final double total;

  /// Moeda utilizada na exibicao.
  final String currency;

  /// Tarifa base aplicada.
  final double baseFare;

  /// Valor cobrado por km.
  final double perKmRate;

  /// Valor cobrado por minuto.
  final double perMinuteRate;

  /// Multiplicador dinamico aplicado.
  final double surgeMultiplier;

  /// Distancia total em km.
  final double distanceKm;

  /// Duracao total em minutos.
  final double durationMinutes;

  /// Tarifa minima aplicada.
  final double minimumFare;
}
