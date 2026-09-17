import 'package:geolocator/geolocator.dart';

import '../../domain/entities/location_position.dart';
import '../../domain/repositories/location_repository.dart';

/// Implementacao de localizacao usando o Geolocator.
class GeolocatorLocationRepository implements LocationRepository {
  /// Cria o repositorio baseado no Geolocator.
  GeolocatorLocationRepository();

  @override
  /// Obtem a localizacao atual com permissao quando possivel.
  Future<LocationPosition?> getCurrentPosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return null;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );

    return LocationPosition(
      latitude: position.latitude,
      longitude: position.longitude,
      accuracy: position.accuracy,
    );
  }
}
