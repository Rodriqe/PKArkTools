package dev.pkarktools.app

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.pm.PackageManager
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Pasos para el Paseo (Pokéwalker de HGSS): SOLO LEE el contador de pasos del teléfono
 * (`Sensor.TYPE_STEP_COUNTER`, pasos desde el último reinicio) con el permiso de ejecución
 * `ACTIVITY_RECOGNITION` («Actividad física», Android 10+). No usa Health Connect (no hace falta otra
 * app ni cuenta), no escribe nada y no envía nada: Dart solo recibe un número.
 *
 * Canal `dev.pkarktools/steps`:
 *  - `access`  → "unsupported" (sin podómetro) | "granted" | "denied" (ya se pidió) | "notAsked"
 *  - `request` → pide el permiso (solo al empezar el primer paseo) y devuelve el estado
 *  - `read`    → valor actual del contador (Long) o null si no se pudo leer
 */
class StepsChannel(private val activity: Activity, messenger: BinaryMessenger) {
    private val requestCode = 0x5E75
    private val prefs = activity.getSharedPreferences("pkarktools_steps", Context.MODE_PRIVATE)
    private var pending: MethodChannel.Result? = null
    private val main = Handler(Looper.getMainLooper())

    init {
        MethodChannel(messenger, "dev.pkarktools/steps").setMethodCallHandler { call, result -> onCall(call, result) }
    }

    private val sensors: SensorManager
        get() = activity.getSystemService(Context.SENSOR_SERVICE) as SensorManager

    private fun hasSensor(): Boolean = sensors.getDefaultSensor(Sensor.TYPE_STEP_COUNTER) != null

    private fun granted(): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.Q ||
            activity.checkSelfPermission(Manifest.permission.ACTIVITY_RECOGNITION) == PackageManager.PERMISSION_GRANTED

    private fun state(): String = when {
        !hasSensor() -> "unsupported"
        granted() -> "granted"
        prefs.getBoolean("asked", false) -> "denied"
        else -> "notAsked"
    }

    private fun onCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "access" -> result.success(state())
            "request" -> request(result)
            "read" -> read(result)
            else -> result.notImplemented()
        }
    }

    private fun request(result: MethodChannel.Result) {
        if (!hasSensor()) return result.success("unsupported")
        if (granted()) return result.success("granted")
        if (pending != null) return result.error("busy", "Ya hay una petición de permiso abierta", null)
        pending = result
        activity.requestPermissions(arrayOf(Manifest.permission.ACTIVITY_RECOGNITION), requestCode)
    }

    /** Lo llama `MainActivity.onRequestPermissionsResult`; devuelve true si era nuestra petición. */
    fun onResult(code: Int, grantResults: IntArray): Boolean {
        if (code != requestCode) return false
        prefs.edit().putBoolean("asked", true).apply()
        val ok = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
        pending?.success(if (ok) "granted" else "denied")
        pending = null
        return true
    }

    private fun read(result: MethodChannel.Result) {
        val sensor = sensors.getDefaultSensor(Sensor.TYPE_STEP_COUNTER)
        if (sensor == null || !granted()) return result.success(null)
        var done = false
        val listener = object : SensorEventListener {
            override fun onSensorChanged(event: SensorEvent) {
                if (done) return
                done = true
                sensors.unregisterListener(this)
                result.success(event.values[0].toLong())
            }

            override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}
        }
        // El sensor entrega enseguida el último valor; si no hay lectura en 3 s se devuelve null.
        if (!sensors.registerListener(listener, sensor, SensorManager.SENSOR_DELAY_NORMAL)) return result.success(null)
        main.postDelayed({
            if (!done) {
                done = true
                sensors.unregisterListener(listener)
                result.success(null)
            }
        }, 3000)
    }
}
