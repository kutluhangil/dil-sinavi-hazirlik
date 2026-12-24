package app.dilsinavihazirlik

import android.app.Activity
import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.view.Surface
import io.flutter.plugin.common.EventChannel

/**
 * Streams [tiltX, tiltY, forceX, forceY] from the accelerometer.
 * Tilt is in [-1, 1], for the wallpaper parallax. Force is what a loose object on the screen feels,
 * in g with y pointing down: gravity, less the push of the hand that moves the phone.
 */
class MotionStream(private val activity: Activity) : EventChannel.StreamHandler, SensorEventListener {
    private val sensors = activity.getSystemService(Context.SENSOR_SERVICE) as? SensorManager
    private var events: EventChannel.EventSink? = null
    private var started = false
    private var gravityX = 0f
    private var gravityY = 0f
    private var baseX = 0f
    private var baseY = 0f

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        val sensor = sensors?.getDefaultSensor(Sensor.TYPE_ACCELEROMETER) ?: return
        this.events = events
        started = false
        sensors.registerListener(this, sensor, SensorManager.SENSOR_DELAY_GAME)
    }

    override fun onCancel(arguments: Any?) {
        sensors?.unregisterListener(this)
        events = null
    }

    override fun onSensorChanged(event: SensorEvent) {
        val x = event.values[0]
        val y = event.values[1]
        if (!started) {
            started = true
            gravityX = x
            gravityY = y
            baseX = x
            baseY = y
        }
        // The slow part of the signal is gravity; the wallpaper follows only that.
        gravityX += (x - gravityX) * 0.12f
        gravityY += (y - gravityY) * 0.12f
        // The resting position slowly follows the hand, so the parallax keeps its full range.
        baseX += (gravityX - baseX) * 0.008f
        baseY += (gravityY - baseY) * 0.008f
        val tiltX = (-(gravityX - baseX) / 4.2f).coerceIn(-1f, 1f)
        val tiltY = ((gravityY - baseY) / 4.2f).coerceIn(-1f, 1f)

        val (screenX, screenY) = onScreen(x, y)
        // The sensor reports the push against gravity, so the force on a loose object is its opposite.
        val g = SensorManager.GRAVITY_EARTH
        events?.success(listOf(tiltX.toDouble(), tiltY.toDouble(), (-screenX / g).toDouble(), (screenY / g).toDouble()))
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}

    /** Turns a vector from the axes of the phone to the axes of the screen as it is held now. */
    @Suppress("DEPRECATION")
    private fun onScreen(x: Float, y: Float): Pair<Float, Float> = when (activity.windowManager.defaultDisplay.rotation) {
        Surface.ROTATION_90 -> Pair(-y, x)
        Surface.ROTATION_180 -> Pair(-x, -y)
        Surface.ROTATION_270 -> Pair(y, -x)
        else -> Pair(x, y)
    }
}
