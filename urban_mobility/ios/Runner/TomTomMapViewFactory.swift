import Flutter
import UIKit

/// Cria instancias da PlatformView do mapa TomTom no iOS.
class TomTomMapViewFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  /// Inicializa a factory com o messenger do Flutter.
  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  /// Codec usado para os parametros iniciais do mapa.
  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    return FlutterStandardMessageCodec.sharedInstance()
  }

  /// Cria a PlatformView do mapa TomTom.
  func create(
    withFrame frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?
  ) -> FlutterPlatformView {
    return TomTomMapView(frame: frame, viewId: viewId, args: args, messenger: messenger)
  }
}
