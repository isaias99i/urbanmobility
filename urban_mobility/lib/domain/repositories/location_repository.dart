import '../entities/location_position.dart';

/// Contrato para obter localizacao do usuario.
abstract class LocationRepository {
  /// Busca a localizacao atual do dispositivo.
  Future<LocationPosition?> getCurrentPosition();
}
