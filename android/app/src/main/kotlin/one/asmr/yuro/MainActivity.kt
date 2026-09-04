package one.asmr.yuro

import android.content.Intent
import android.os.Bundle
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import one.asmr.yuro.lyric.LyricOverlayPlugin

class MainActivity: AudioServiceActivity() {
    companion object {
        const val SHORTCUT_CHANNEL = "one.asmr.yuro/shortcuts"
        const val ACTION_RESUME = "one.asmr.yuro.action.RESUME"
        const val SHORTCUT_RESUME = "resume"
    }

    private var pendingShortcutAction: String? = null
    private var shortcutChannel: MethodChannel? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        extractShortcutAction(intent)
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "one.asmr.yuro/lyric_overlay"
        ).setMethodCallHandler(LyricOverlayPlugin(this))

        shortcutChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            SHORTCUT_CHANNEL
        )
        shortcutChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "getInitialShortcutAction" -> {
                    result.success(pendingShortcutAction)
                    pendingShortcutAction = null
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        extractShortcutAction(intent)
        pendingShortcutAction?.let { action ->
            shortcutChannel?.invokeMethod("onShortcutAction", action)
            pendingShortcutAction = null
        }
    }

    private fun extractShortcutAction(intent: Intent?) {
        if (intent?.action == ACTION_RESUME) {
            pendingShortcutAction = SHORTCUT_RESUME
        }
    }
} 
