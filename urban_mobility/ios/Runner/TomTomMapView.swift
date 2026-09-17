import Flutter
import UIKit
import TomTomSDKMapDisplay

/// Implementa o mapa TomTom como PlatformView no iOS.
class TomTomMapView: NSObject, FlutterPlatformView {
  private let mapView: MapView
  private let channel: FlutterMethodChannel
  private var userMarker: Marker?
  private var destinationMarker: Marker?
  private var route: Route?

  /// Cria a view do mapa TomTom.
  init(frame: CGRect, viewId: Int64, args: Any?, messenger: FlutterBinaryMessenger) {
    let options = MapOptions()
    self.mapView = MapView(mapOptions: options)
    self.channel = FlutterMethodChannel(name: "tomtom_map_view_\(viewId)", binaryMessenger: messenger)
    super.init()
    mapView.frame = frame
    mapView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    channel.setMethodCallHandler(handle)
    applyInitialCamera(args: args)
  }

  /// Retorna a view nativa do mapa.
  func view() -> UIView {
    return mapView
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "setUserLocation":
      if let coordinate = parsePoint(call.arguments) {
        setUserLocation(coordinate)
      }
      result(nil)
    case "setDestination":
      if let coordinate = parsePoint(call.arguments) {
        setDestination(coordinate)
      }
      result(nil)
    case "clearDestination":
      clearDestination()
      result(nil)
    case "setRoute":
      if let coordinates = parsePoints(call.arguments), !coordinates.isEmpty {
        setRoute(coordinates)
      }
      result(nil)
    case "clearRoute":
      clearRoute()
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func applyInitialCamera(args: Any?) {
    guard
      let params = args as? [String: Any],
      let lat = params["latitude"] as? Double,
      let lon = params["longitude"] as? Double,
      let zoom = params["zoom"] as? Double
    else {
      return
    }

    let cameraOptions = CameraOptions(
      position: .init(latitude: lat, longitude: lon),
      zoom: zoom
    )
    mapView.camera.move(cameraOptions)
  }

  private func parsePoint(_ args: Any?) -> CLLocationCoordinate2D? {
    guard
      let params = args as? [String: Any],
      let lat = params["latitude"] as? Double,
      let lon = params["longitude"] as? Double
    else {
      return nil
    }
    return CLLocationCoordinate2D(latitude: lat, longitude: lon)
  }

  private func parsePoints(_ args: Any?) -> [CLLocationCoordinate2D]? {
    guard let params = args as? [String: Any],
          let rawPoints = params["points"] as? [[String: Any]] else {
      return nil
    }

    return rawPoints.compactMap { raw in
      guard let lat = raw["latitude"] as? Double,
            let lon = raw["longitude"] as? Double else {
        return nil
      }
      return CLLocationCoordinate2D(latitude: lat, longitude: lon)
    }
  }

  private func setUserLocation(_ coordinate: CLLocationCoordinate2D) {
    if let marker = userMarker {
      mapView.remove(marker)
    }
    userMarker = mapView.addMarker(.init(coordinate: coordinate))
  }

  private func setDestination(_ coordinate: CLLocationCoordinate2D) {
    if let marker = destinationMarker {
      mapView.remove(marker)
    }
    destinationMarker = mapView.addMarker(.init(coordinate: coordinate))
  }

  private func clearDestination() {
    if let marker = destinationMarker {
      mapView.remove(marker)
    }
    destinationMarker = nil
  }

  private func setRoute(_ coordinates: [CLLocationCoordinate2D]) {
    if let route = route {
      mapView.remove(route)
    }
    route = mapView.addRoute(.init(coordinates: coordinates))
    fitRouteToBounds(coordinates)
  }

  private func clearRoute() {
    if let route = route {
      mapView.remove(route)
    }
    self.route = nil
  }

  // Ajusta a camera para enquadrar a rota quando nao ha zoomToRoutes.
  private func fitRouteToBounds(_ coordinates: [CLLocationCoordinate2D]) {
    guard coordinates.count > 1 else { return }
    let latitudes = coordinates.map { $0.latitude }
    let longitudes = coordinates.map { $0.longitude }

    guard
      let minLat = latitudes.min(),
      let maxLat = latitudes.max(),
      let minLon = longitudes.min(),
      let maxLon = longitudes.max()
    else { return }

    let center = CLLocationCoordinate2D(
      latitude: (minLat + maxLat) / 2,
      longitude: (minLon + maxLon) / 2
    )

    let padding: Double = 48
    let size = mapView.bounds.size
    guard size.width > 0, size.height > 0 else { return }

    let zoom = estimateZoom(
      minLat: minLat,
      maxLat: maxLat,
      minLon: minLon,
      maxLon: maxLon,
      width: Double(size.width - padding * 2),
      height: Double(size.height - padding * 2)
    )

    let cameraOptions = CameraOptions(position: center, zoom: zoom)
    mapView.camera.move(cameraOptions)
  }

  // Estima o zoom ideal usando uma aproximacao de Web Mercator.
  private func estimateZoom(
    minLat: Double,
    maxLat: Double,
    minLon: Double,
    maxLon: Double,
    width: Double,
    height: Double
  ) -> Double {
    let latFraction = (latRad(maxLat) - latRad(minLat)) / Double.pi
    let lngDiff = maxLon - minLon
    let lngFraction = ((lngDiff < 0) ? (lngDiff + 360) : lngDiff) / 360

    let safeWidth = max(width, 1)
    let safeHeight = max(height, 1)
    let tileSize = 256.0

    let zoomLat = log2(safeHeight / tileSize / max(latFraction, 0.000001))
    let zoomLng = log2(safeWidth / tileSize / max(lngFraction, 0.000001))
    let zoom = min(zoomLat, zoomLng)

    if zoom.isNaN || zoom.isInfinite {
      return 14.0
    }

    return max(2.0, min(zoom, 20.0))
  }

  // Converte latitude para radianos com correcao mercator.
  private func latRad(_ lat: Double) -> Double {
    let sinValue = sin(lat * Double.pi / 180)
    let radX2 = log((1 + sinValue) / (1 - sinValue)) / 2
    return max(min(radX2, Double.pi), -Double.pi) / 2
  }
}
