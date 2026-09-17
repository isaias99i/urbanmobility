package com.example.urban_mobility

import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// Inicializa o Flutter com suporte a fragmentos para o mapa.
class MainActivity : FlutterFragmentActivity() {
    // Registra a PlatformView do mapa TomTom.
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        // Mantem o registro automatico dos plugins Flutter.
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "tomtom_config")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getConfig" -> result.success(
                        mapOf(
                            "apiKey" to BuildConfig.TOMTOM_API_KEY,
                            "searchBaseUrl" to BuildConfig.TOMTOM_SEARCH_BASE_URL,
                            "routingBaseUrl" to BuildConfig.TOMTOM_ROUTING_BASE_URL
                        )
                    )
                    else -> result.notImplemented()
                }
            }
        flutterEngine.platformViewsController.registry.registerViewFactory(
            "tomtom_map_view",
            TomTomMapViewFactory(this, flutterEngine.dartExecutor.binaryMessenger)
        )
    }
}
