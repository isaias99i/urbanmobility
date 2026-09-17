/// Representa a localizacao atual do usuario.
class LocationPosition {
  /// Cria uma posicao com latitude e longitude.
  const LocationPosition({
    required this.latitude,
    required this.longitude,
    required this.accuracy,
  });

  /// Latitude atual.
  final double latitude;

  /// Longitude atual.
  final double longitude;

  /// Precisao informada pelo dispositivo.
  final double accuracy;
}
