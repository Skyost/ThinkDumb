package fr.skyost.thinkdumb

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject

/** Hosts only the ForUI settings screen requested by the Android launcher. */
class WidgetConfigurationActivity : FlutterActivity() {
    /** The launcher owns this ID. Flutter cannot choose another widget to modify. */
    private val widgetId by lazy {
        intent.getIntExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, AppWidgetManager.INVALID_APPWIDGET_ID)
    }

    /** Back or cancellation must leave existing settings unchanged. */
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setResult(RESULT_CANCELED)
        val info = AppWidgetManager.getInstance(this).getAppWidgetInfo(widgetId)
        if (info?.provider != ComponentName(this, NoteWidgetProvider::class.java)) finish()
    }

    /** Avoids opening an editor session while a widget is being configured. */
    override fun getDartEntrypointFunctionName() = "widgetMain"

    /** Loads the previous appearance, or applies a draft explicitly confirmed by the user. */
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "fr.skyost.thinkdumb/widget").setMethodCallHandler { call, result ->
            when (call.method) {
                "load" -> result.success(WidgetOptions.read(this, widgetId).toMap())
                "save" -> {
                    WidgetOptions.decode(JSONObject(call.arguments as Map<*, *>)).save(this, widgetId)
                    refreshWidget()
                    setResult(RESULT_OK, Intent().putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId))
                    result.success(null)
                    finish()
                }
                else -> result.notImplemented()
            }
        }
    }

    /** Android skips the first provider update when an initial configuration is required. */
    private fun refreshWidget() {
        sendBroadcast(Intent(this, NoteWidgetProvider::class.java).apply {
            action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
            putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, intArrayOf(widgetId))
        })
    }
}
