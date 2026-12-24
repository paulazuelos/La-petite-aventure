package io.github.paulazuelos.lapetiteaventure

import android.app.Activity
import android.app.KeyguardManager
import android.content.Intent
import android.database.ContentObserver
import android.media.AudioManager
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import java.io.IOException
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val audio get() = getSystemService(AUDIO_SERVICE) as AudioManager
    private var volumeObserver: ContentObserver? = null

    /** Reponse attendue par Dart, pendant qu'un ecran du systeme est ouvert. */
    private var pending: MethodChannel.Result? = null
    private var pendingContent: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Sans cela, les touches de volume reglent la sonnerie entre deux
        // consignes, alors que la voix utilise le volume multimedia.
        volumeControlStream = AudioManager.STREAM_MUSIC
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        configureVolume(flutterEngine)
        configureDevice(flutterEngine)
    }

    /**
     * Canal utilise par PlatformDeviceService (lib/services/family/device_service.dart). Les
     * fichiers passent par le selecteur du systeme : aucune permission n'est necessaire.
     */
    private fun configureDevice(flutterEngine: FlutterEngine) {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "petite_aventure/device")
            .setMethodCallHandler { call, result ->
                if (pending != null) {
                    result.error("busy", "Un autre ecran est deja ouvert.", null)
                    return@setMethodCallHandler
                }
                when (call.method) {
                    "saveFile" -> {
                        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT)
                            .addCategory(Intent.CATEGORY_OPENABLE)
                            .setType("application/octet-stream")
                            .putExtra(Intent.EXTRA_TITLE, call.argument<String>("name"))
                        pendingContent = call.argument<String>("content")
                        open(intent, SAVE_FILE, result)
                    }
                    "openFile" -> {
                        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT)
                            .addCategory(Intent.CATEGORY_OPENABLE)
                            .setType("*/*")
                        open(intent, OPEN_FILE, result)
                    }
                    "confirmOwner" -> {
                        val keyguard = getSystemService(KEYGUARD_SERVICE) as KeyguardManager
                        @Suppress("DEPRECATION")
                        val intent = keyguard.createConfirmDeviceCredentialIntent(
                            call.argument<String>("title"),
                            null,
                        )
                        // Sans code ni schema, le telephone ne peut rien confirmer.
                        if (intent == null) result.success(null)
                        else open(intent, CONFIRM_OWNER, result)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun open(intent: Intent, code: Int, result: MethodChannel.Result) {
        pending = result
        try {
            startActivityForResult(intent, code)
        } catch (error: android.content.ActivityNotFoundException) {
            pending = null
            result.error("unavailable", error.message, null)
        }
    }

    @Deprecated("Remplace par ActivityResult, que FlutterActivity ne propose pas.")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode !in listOf(SAVE_FILE, OPEN_FILE, CONFIRM_OWNER)) {
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        val result = pending ?: return
        pending = null
        val accepted = resultCode == Activity.RESULT_OK
        val uri = data?.data
        try {
            when (requestCode) {
                CONFIRM_OWNER -> result.success(accepted)
                SAVE_FILE -> {
                    if (accepted && uri != null) {
                        // "wt" vide d'abord un fichier existant.
                        val output = contentResolver.openOutputStream(uri, "wt")
                            ?: throw IOException("Fichier inaccessible")
                        output.use { it.write(pendingContent.orEmpty().toByteArray()) }
                    }
                    result.success(accepted && uri != null)
                }
                OPEN_FILE -> {
                    val input = if (accepted && uri != null) {
                        contentResolver.openInputStream(uri)
                    } else {
                        null
                    }
                    result.success(input?.use { it.readBytes().toString(Charsets.UTF_8) })
                }
            }
        } catch (error: IOException) {
            result.error("io", error.message, null)
        } finally {
            pendingContent = null
        }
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

    private companion object {
        const val SAVE_FILE = 101
        const val OPEN_FILE = 102
        const val CONFIRM_OWNER = 103
    }
}
