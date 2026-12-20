package com.sakeenah.sakeenah

import android.app.AlarmManager
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.hardware.GeomagneticField
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.view.Surface
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : AudioServiceActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        MethodChannel(messenger, "sakeenah/native").setMethodCallHandler { call, result ->
            when (call.method) {
                "hasDndAccess" ->
                    result.success(getSystemService(NotificationManager::class.java).isNotificationPolicyAccessGranted)
                "openDndSettings" -> {
                    open(Settings.ACTION_NOTIFICATION_POLICY_ACCESS_SETTINGS, false)
                    result.success(null)
                }
                "canScheduleExact" -> result.success(canScheduleExact(this))
                "openExactAlarmSettings" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) open(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM, true)
                    result.success(null)
                }
                "openBatterySettings" -> {
                    open(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, true)
                    result.success(null)
                }
                "setSilentWindows" -> {
                    val flat = (call.arguments as List<*>).map { (it as Number).toLong() }
                    SilentMode.store(this, flat.chunked(2).map { it[0] to it[1] })
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
        EventChannel(messenger, "sakeenah/compass").setStreamHandler(Compass(this))
    }

    private fun open(action: String, withPackage: Boolean) {
        val intent = Intent(action)
        if (withPackage) intent.data = Uri.fromParts("package", packageName, null)
        // A few manufacturers remove individual settings screens.
        try {
            startActivity(intent)
        } catch (_: android.content.ActivityNotFoundException) {
            startActivity(Intent(Settings.ACTION_SETTINGS))
        }
    }
}

fun canScheduleExact(context: Context) =
    Build.VERSION.SDK_INT < Build.VERSION_CODES.S ||
        context.getSystemService(AlarmManager::class.java).canScheduleExactAlarms()

/** Streams the heading relative to true north, corrected for declination and screen rotation. */
private class Compass(private val activity: MainActivity) : EventChannel.StreamHandler, SensorEventListener {
    private val sensors = activity.getSystemService(SensorManager::class.java)
    private var sink: EventChannel.EventSink? = null
    private var declination = 0f
    private var accuracy = SensorManager.SENSOR_STATUS_UNRELIABLE
    private var lastSent = 0L

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        val rotation = sensors.getDefaultSensor(Sensor.TYPE_ROTATION_VECTOR)
        val magnet = sensors.getDefaultSensor(Sensor.TYPE_MAGNETIC_FIELD)
        if (rotation == null || magnet == null) {
            events.error("NO_SENSOR", "This device has no compass sensor", null)
            return
        }
        val at = arguments as Map<*, *>
        declination = GeomagneticField(
            (at["lat"] as Double).toFloat(), (at["lng"] as Double).toFloat(), 0f, System.currentTimeMillis()
        ).declination
        sink = events
        sensors.registerListener(this, rotation, SensorManager.SENSOR_DELAY_UI)
        // The magnetometer is registered only because it reports calibration accuracy.
        sensors.registerListener(this, magnet, SensorManager.SENSOR_DELAY_NORMAL)
    }

    override fun onCancel(arguments: Any?) {
        sensors.unregisterListener(this)
        sink = null
    }

    override fun onAccuracyChanged(sensor: Sensor, value: Int) {
        if (sensor.type == Sensor.TYPE_MAGNETIC_FIELD) accuracy = value
    }

    override fun onSensorChanged(event: SensorEvent) {
        if (event.sensor.type == Sensor.TYPE_MAGNETIC_FIELD) {
            accuracy = event.accuracy
            return
        }
        val now = System.currentTimeMillis()
        if (now - lastSent < 40) return
        lastSent = now
        val raw = FloatArray(9)
        val mapped = FloatArray(9)
        SensorManager.getRotationMatrixFromVector(raw, event.values)
        @Suppress("DEPRECATION")
        val (x, y) = when (activity.windowManager.defaultDisplay.rotation) {
            Surface.ROTATION_90 -> SensorManager.AXIS_Y to SensorManager.AXIS_MINUS_X
            Surface.ROTATION_180 -> SensorManager.AXIS_MINUS_X to SensorManager.AXIS_MINUS_Y
            Surface.ROTATION_270 -> SensorManager.AXIS_MINUS_Y to SensorManager.AXIS_X
            else -> SensorManager.AXIS_X to SensorManager.AXIS_Y
        }
        SensorManager.remapCoordinateSystem(raw, x, y, mapped)
        val azimuth = Math.toDegrees(SensorManager.getOrientation(mapped, FloatArray(3))[0].toDouble())
        sink?.success(
            mapOf("heading" to (azimuth + declination + 360) % 360, "accuracy" to maxOf(0, accuracy), "trueNorth" to true)
        )
    }
}
