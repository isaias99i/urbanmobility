import '../entities/map_config.dart';

/// Contrato para obter configuracoes iniciais do mapa.
abstract class MapConfigRepository {
  /// Retorna as configuracoes iniciais do mapa.
  Future<MapConfig> getInitialConfig();
}
