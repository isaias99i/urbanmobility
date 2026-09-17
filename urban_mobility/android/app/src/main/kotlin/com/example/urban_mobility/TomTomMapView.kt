package com.example.urban_mobility

import android.content.Context
import android.util.Log
import android.view.View
import android.widget.FrameLayout
import androidx.fragment.app.FragmentActivity
import com.tomtom.sdk.location.GeoPoint
import com.tomtom.sdk.location.GeoBounds
import com.tomtom.sdk.map.display.MapOptions
import com.tomtom.sdk.map.display.TomTomMap
import com.tomtom.sdk.map.display.camera.CameraOptions
import com.tomtom.sdk.map.display.camera.CameraOptionsFactory
import com.tomtom.sdk.map.display.common.WidthByZoom
import com.tomtom.sdk.map.display.image.ImageFactory
import com.tomtom.sdk.map.display.marker.Marker
import com.tomtom.sdk.map.display.marker.MarkerOptions
import com.tomtom.sdk.map.display.polyline.Polyline
import com.tomtom.sdk.map.display.polyline.PolylineOptions
import com.tomtom.sdk.map.display.ui.MapFragment
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.platform.PlatformView

// Implementa o mapa TomTom como PlatformView no Android.
class TomTomMapView(
    context: Context,
    private val activity: FragmentActivity,
    messenger: BinaryMessenger,
    private val viewId: Int,
    creationParams: Map<*, *>
) : PlatformView, MethodChannel.MethodCallHandler {

    private val containerView: FrameLayout = FrameLayout(context).apply {
        id = View.generateViewId()
        layoutParams = FrameLayout.LayoutParams(
            FrameLayout.LayoutParams.MATCH_PARENT,
            FrameLayout.LayoutParams.MATCH_PARENT
        )
    }

    private val channel = MethodChannel(messenger, "tomtom_map_view_$viewId")
    private var tomTomMap: TomTomMap? = null
    private var userMarker: Marker? = null
    private var destinationMarker: Marker? = null
    private var routePolyline: Polyline? = null
    private var pendingUserLocation: GeoPoint? = null
    private var pendingDestination: GeoPoint? = null
    private var pendingRoute: List<GeoPoint>? = null

    init {
        val latitude = (creationParams["latitude"] as? Number)?.toDouble() ?: 0.0
        val longitude = (creationParams["longitude"] as? Number)?.toDouble() ?: 0.0
        val zoom = (creationParams["zoom"] as? Number)?.toDouble() ?: 13.0
        val apiKey = BuildConfig.TOMTOM_API_KEY
        Log.d(
            "TomTomMapView",
            "API key length=${apiKey.length}, prefix=${apiKey.take(4)}"
        )

        channel.setMethodCallHandler(this)

        val mapOptions = MapOptions(
            mapKey = apiKey,
            cameraOptions = CameraOptions(
                position = GeoPoint(latitude, longitude),
                zoom = zoom
            ),
            renderToTexture = true
        )

        val mapFragment = MapFragment.newInstance(mapOptions)
        activity.supportFragmentManager.beginTransaction()
            .replace(containerView.id, mapFragment, "TomTomMapFragment-$viewId")
            .commit()

        mapFragment.getMapAsync { map ->
            tomTomMap = map
            applyPendingUpdates()
        }
    }

    // Retorna a view nativa do mapa.
    override fun getView(): View = containerView

    // Libera recursos do mapa ao destruir a view.
    override fun dispose() {
        channel.setMethodCallHandler(null)
        val fragment = activity.supportFragmentManager
            .findFragmentByTag("TomTomMapFragment-$viewId")
        if (fragment != null) {
            activity.supportFragmentManager.beginTransaction()
                .remove(fragment)
                .commitAllowingStateLoss()
        }
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "setUserLocation" -> {
                val point = readPoint(call)
                if (point != null) {
                    setUserLocation(point)
                }
                result.success(null)
            }
            "setDestination" -> {
                val point = readPoint(call)
                if (point != null) {
                    setDestination(point)
                }
                result.success(null)
            }
            "setRoute" -> {
                val points = readPoints(call)
                if (points.isNotEmpty()) {
                    setRoute(points)
                }
                result.success(null)
            }
            "clearRoute" -> {
                clearRoute()
                result.success(null)
            }
            "clearDestination" -> {
                clearDestination()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun readPoint(call: MethodCall): GeoPoint? {
        val latitude = (call.argument<Number>("latitude"))?.toDouble()
        val longitude = (call.argument<Number>("longitude"))?.toDouble()
        if (latitude == null || longitude == null) {
            return null
        }
        return GeoPoint(latitude, longitude)
    }

    private fun readPoints(call: MethodCall): List<GeoPoint> {
        val rawPoints = call.argument<List<Map<String, Any?>>>("points") ?: emptyList()
        return rawPoints.mapNotNull { raw ->
            val lat = (raw["latitude"] as? Number)?.toDouble()
            val lon = (raw["longitude"] as? Number)?.toDouble()
            if (lat == null || lon == null) null else GeoPoint(lat, lon)
        }
    }

    private fun applyPendingUpdates() {
        pendingUserLocation?.let { setUserLocation(it) }
        pendingDestination?.let { setDestination(it) }
        pendingRoute?.let { setRoute(it) }
        pendingUserLocation = null
        pendingDestination = null
        pendingRoute = null
    }

    private fun setUserLocation(point: GeoPoint) {
        val map = tomTomMap
        if (map == null) {
            pendingUserLocation = point
            return
        }
        userMarker?.remove()
        val markerOptions = MarkerOptions(
            coordinate = point,
            pinImage = ImageFactory.fromResource(R.drawable.ic_marker_user)
        )
        userMarker = map.addMarker(markerOptions)
    }

    private fun setDestination(point: GeoPoint) {
        val map = tomTomMap
        if (map == null) {
            pendingDestination = point
            return
        }
        destinationMarker?.remove()
        val markerOptions = MarkerOptions(
            coordinate = point,
            pinImage = ImageFactory.fromResource(R.drawable.ic_marker_destination)
        )
        destinationMarker = map.addMarker(markerOptions)
    }

    private fun clearDestination() {
        destinationMarker?.remove()
        destinationMarker = null
    }

    private fun setRoute(points: List<GeoPoint>) {
        val map = tomTomMap
        if (map == null) {
            pendingRoute = points
            return
        }
        if (points.size < 2) return
        if (routePolyline == null) {
            val polylineOptions = PolylineOptions(
                coordinates = points,
                lineColor = 0xFF1F7A8C.toInt(),
                outlineColor = 0x00000000.toInt()
            )
            routePolyline = map.addPolyline(polylineOptions)
        } else {
            routePolyline?.coordinates = points
            routePolyline?.lineColor = 0xFF1F7A8C.toInt()
            routePolyline?.outlineColor = 0x00000000.toInt()
        }
        fitRoute(points)
    }

    private fun clearRoute() {
        routePolyline?.remove()
        routePolyline = null
    }

    private fun fitRoute(points: List<GeoPoint>) {
        if (points.isEmpty()) {
            return
        }
        val map = tomTomMap ?: return
        val bounds = GeoBounds(points)
        val cameraOptions = CameraOptionsFactory.lookAt(
            bounds,
            null,
            64
        )
        map.moveCamera(cameraOptions)
    }
}
