import Flutter
import UIKit
import TomTomSDKMapDisplay

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Configura a chave da TomTom a partir do Info.plist.
    if let apiKey = Bundle.main.object(forInfoDictionaryKey: "TOMTOM_API_KEY") as? String {
      MapsDisplayService.apiKey = apiKey
    }

    GeneratedPluginRegistrant.register(with: self)

    // Disponibiliza configuracoes nativas para o Dart.
    if let controller = window?.rootViewController as? FlutterViewController {
      let channel = FlutterMethodChannel(name: "tomtom_config", binaryMessenger: controller.binaryMessenger)
      channel.setMethodCallHandler { call, result in
        if call.method == "getConfig" {
          let apiKey = Bundle.main.object(forInfoDictionaryKey: "TOMTOM_API_KEY") as? String ?? ""
          let searchBaseUrl = Bundle.main.object(forInfoDictionaryKey: "TOMTOM_SEARCH_BASE_URL") as? String ?? ""
          let routingBaseUrl = Bundle.main.object(forInfoDictionaryKey: "TOMTOM_ROUTING_BASE_URL") as? String ?? ""
          result([
            "apiKey": apiKey,
            "searchBaseUrl": searchBaseUrl,
            "routingBaseUrl": routingBaseUrl
          ])
        } else {
          result(FlutterMethodNotImplemented)
        }
      }
    }

    // Registra a PlatformView do mapa TomTom.
    if let registrar = self.registrar(forPlugin: "tomtom_map_view") {
      registrar.register(
        TomTomMapViewFactory(messenger: registrar.messenger()),
        withId: "tomtom_map_view"
      )
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
