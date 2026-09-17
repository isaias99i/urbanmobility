import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/config/tomtom_config.dart';
import '../../domain/entities/route_point.dart';
import '../../domain/entities/route_result.dart';
import '../../domain/repositories/routing_repository.dart';

/// Implementacao de rotas usando a API de Routing da TomTom.
class TomTomRoutingRepository implements RoutingRepository {
  /// Cria o repositorio com um cliente HTTP opcional.
  TomTomRoutingRepository({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  @override
  /// Calcula a rota entre origem e destino.
  Future<RouteResult?> getRoute({
    required double originLat,
    required double originLon,
    required double destinationLat,
    required double destinationLon,
  }) async {
    if (TomTomConfig.apiKey == 'TOMTOM_API_KEY') {
      return null;
    }

    final routePlanningLocations =
        '$originLat,$originLon:$destinationLat,$destinationLon';
    final uri = Uri.parse(
      '${TomTomConfig.routingBaseUrl}/routing/1/calculateRoute/$routePlanningLocations/json',
    ).replace(
      queryParameters: {
        'key': TomTomConfig.apiKey,
        'routeRepresentation': 'polyline',
        'computeTravelTimeFor': 'all',
      },
    );

    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      return null;
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final routes = decoded['routes'];
    if (routes is! List || routes.isEmpty) {
      return null;
    }

    final firstRoute = routes.first as Map<String, dynamic>;
    final summary = firstRoute['summary'] as Map<String, dynamic>?;
    final legs = firstRoute['legs'];
    if (legs is! List || legs.isEmpty) {
      return null;
    }

    final points = <RoutePoint>[];
    for (final leg in legs) {
      if (leg is! Map<String, dynamic>) {
        continue;
      }
      final legPoints = leg['points'];
      if (legPoints is! List) {
        continue;
      }
      for (final point in legPoints) {
        if (point is! Map<String, dynamic>) {
          continue;
        }
        final lat = (point['latitude'] as num?)?.toDouble();
        final lon = (point['longitude'] as num?)?.toDouble();
        if (lat == null || lon == null) {
          continue;
        }
        points.add(RoutePoint(latitude: lat, longitude: lon));
      }
    }

    if (points.isEmpty) {
      return null;
    }

    return RouteResult(
      points: points,
      distanceMeters: (summary?['lengthInMeters'] as num?)?.toInt(),
      travelTimeSeconds: (summary?['travelTimeInSeconds'] as num?)?.toInt(),
    );
  }
}
