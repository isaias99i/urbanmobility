import '../../domain/entities/map_config.dart';
import '../../domain/repositories/map_config_repository.dart';

/// Implementacao local das configuracoes iniciais do mapa.
class LocalMapConfigRepository implements MapConfigRepository {
  /// Retorna um centro inicial mockado.
  @override
  Future<MapConfig> getInitialConfig() async {
    return const MapConfig(
      latitude: -23.561684,
      longitude: -46.655981,
      zoom: 13.5,
    );
  }
}
