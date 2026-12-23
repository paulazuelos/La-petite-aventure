package io.github.paulazuelos.lapetiteaventure

import android.database.ContentObserver
import android.media.AudioManager
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val audio get() = getSystemService(AUDIO_SERVICE) as AudioManager
    private var volumeObserver: ContentObserver? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Sans cela, les touches de volume reglent la sonnerie entre deux
        // consignes, alors que la voix utilise le volume multimedia.
        volumeControlStream = AudioManager.STREAM_MUSIC
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        configureVolume(flutterEngine)
    }

    /** Canal utilise par DeviceSpeechService (lib/services/session/speech_service.dart). */
    private fun configureVolume(flutterEngine: FlutterEngine) {
        val channel =
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "petite_aventure/volume")
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "isMuted" ->
                    result.success(audio.getStreamVolume(AudioManager.STREAM_MUSIC) == 0)
                "raise" -> {
                    audio.setStreamVolume(
                        AudioManager.STREAM_MUSIC,
                        audio.getStreamMaxVolume(AudioManager.STREAM_MUSIC) / 2,
                        AudioManager.FLAG_SHOW_UI,
                    )
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
        // Android enregistre les volumes dans ses reglages systeme : les observer
        // previent des changements faits avec les touches ou le curseur.
        volumeObserver = object : ContentObserver(Handler(Looper.getMainLooper())) {
            override fun onChange(selfChange: Boolean) = channel.invokeMethod("changed", null)
        }.also { contentResolver.registerContentObserver(Settings.System.CONTENT_URI, true, it) }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        volumeObserver?.let { contentResolver.unregisterContentObserver(it) }
        volumeObserver = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
