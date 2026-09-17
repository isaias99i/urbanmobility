package com.example.urban_mobility

import android.content.Context
import androidx.fragment.app.FragmentActivity
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory

// Cria instancias da PlatformView do mapa TomTom.
class TomTomMapViewFactory(
    private val activity: FragmentActivity,
    private val messenger: BinaryMessenger
) : PlatformViewFactory(StandardMessageCodec.INSTANCE) {

    // Cria a PlatformView com parametros iniciais do mapa.
    override fun create(context: Context, viewId: Int, args: Any?): PlatformView {
        val creationParams = args as? Map<*, *> ?: emptyMap<Any, Any>()
        return TomTomMapView(context, activity, messenger, viewId, creationParams)
    }
}
