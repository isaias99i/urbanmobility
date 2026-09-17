/// Representa uma viagem no histórico.
class Trip {
  /// Cria uma viagem com dados essenciais.
  const Trip({
    required this.origin,
    required this.destination,
    required this.dateTimeLabel,
    required this.status,
    required this.priceLabel,
  });

  /// Origem da viagem.
  final String origin;

  /// Destino da viagem.
  final String destination;

  /// Data e horário exibidos.
  final String dateTimeLabel;

  /// Status atual da viagem.
  final String status;

  /// Valor exibido da viagem.
  final String priceLabel;
}
