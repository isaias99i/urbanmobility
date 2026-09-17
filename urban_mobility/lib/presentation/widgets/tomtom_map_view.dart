import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/entities/map_config.dart';
import '../../domain/entities/route_point.dart';

/// Controla a comunicacao com a Platform View do mapa.
class TomTomMapController {
  TomTomMapController._(this._channel);

  final MethodChannel _channel;

  /// Atualiza o marcador da posicao atual.
  Future<void> setUserLocation({
    required double latitude,
    required double longitude,
  }) async {
    await _channel.invokeMethod('setUserLocation', {
      'latitude': latitude,
      'longitude': longitude,
    });
  }

  /// Atualiza o marcador do destino.
  Future<void> setDestination({
    required double latitude,
    required double longitude,
  }) async {
    await _channel.invokeMethod('setDestination', {
      'latitude': latitude,
      'longitude': longitude,
    });
  }

  /// Atualiza a rota exibida no mapa.
  Future<void> setRoute(List<RoutePoint> points) async {
    await _channel.invokeMethod(
      'setRoute',
      {
        'points': points
            .map(
              (point) => {
                'latitude': point.latitude,
                'longitude': point.longitude,
              },
            )
            .toList(),
      },
    );
  }

  /// Remove a rota atual do mapa.
  Future<void> clearRoute() async {
    await _channel.invokeMethod('clearRoute');
  }

  /// Remove o marcador de destino do mapa.
  Future<void> clearDestination() async {
    await _channel.invokeMethod('clearDestination');
  }
}

/// Exibe o mapa interativo da TomTom via Platform View.
class TomTomMapView extends StatefulWidget {
  /// Cria o widget com configuracoes iniciais do mapa.
  const TomTomMapView({
    super.key,
    required this.config,
    this.onMapReady,
  });

  /// Configuracoes iniciais do mapa.
  final MapConfig config;

  /// Callback disparado quando o mapa estiver pronto.
  final ValueChanged<TomTomMapController>? onMapReady;

  @override
  /// Cria o estado para a PlatformView.
  State<TomTomMapView> createState() => _TomTomMapViewState();
}

class _TomTomMapViewState extends State<TomTomMapView> {
  void _onPlatformViewCreated(int viewId) {
    final channel = MethodChannel('tomtom_map_view_$viewId');
    widget.onMapReady?.call(TomTomMapController._(channel));
  }

  @override
  /// Constroi o widget do mapa nativo.
  Widget build(BuildContext context) {
    final creationParams = <String, dynamic>{
      'latitude': widget.config.latitude,
      'longitude': widget.config.longitude,
      'zoom': widget.config.zoom,
    };

    if (defaultTargetPlatform == TargetPlatform.android) {
      // Usa a view nativa do Android para o mapa.
      return AndroidView(
        viewType: 'tomtom_map_view',
        creationParams: creationParams,
        creationParamsCodec: const StandardMessageCodec(),
        onPlatformViewCreated: _onPlatformViewCreated,
      );
    }

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      // Usa a view nativa do iOS para o mapa.
      return UiKitView(
        viewType: 'tomtom_map_view',
        creationParams: creationParams,
        creationParamsCodec: const StandardMessageCodec(),
        onPlatformViewCreated: _onPlatformViewCreated,
      );
    }

    // Fallback simples para plataformas nao suportadas.
    return const Center(
      child: Text('Mapa indisponivel nesta plataforma'),
    );
  }
}
