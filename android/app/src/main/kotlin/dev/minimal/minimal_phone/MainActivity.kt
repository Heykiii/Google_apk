package dev.minimal.minimal_phone

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.net.wifi.WifiManager
import android.os.BatteryManager
import android.os.Build
import android.provider.Settings
import android.speech.RecognizerIntent
import android.telephony.TelephonyManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val voiceRequest = 4201
    private var pendingNotesPackage: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "minimal_phone/bridge")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "launchApp" -> { launchApp(call.argument<String>("package") ?: ""); result.success(null) }
                    "assistant" -> { assistant(call.argument<String>("package") ?: ""); result.success(null) }
                    "dialer" -> { start(Intent(Intent.ACTION_DIAL)); result.success(null) }
                    "voiceNote" -> { voiceNote(call.argument<String>("package") ?: ""); result.success(null) }
                    "settings" -> { openPanel(call.argument<String>("panel") ?: ""); result.success(null) }
                    "status" -> result.success(status())
                    else -> result.notImplemented()
                }
            }
    }

    // ---------- helpers ----------

    private fun start(intent: Intent): Boolean = try {
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        startActivity(intent)
        true
    } catch (e: ActivityNotFoundException) {
        false
    } catch (e: SecurityException) {
        false
    }

    /** Open an installed app, or its Play Store page if it's missing. */
    private fun launchApp(pkg: String) {
        packageManager.getLaunchIntentForPackage(pkg)?.let { if (start(it)) return }
        if (!start(Intent(Intent.ACTION_VIEW, Uri.parse("market://details?id=$pkg")))) {
            start(Intent(Intent.ACTION_VIEW, Uri.parse("https://play.google.com/store/apps/details?id=$pkg")))
        }
    }

    /** Hold the Gemini tile: open the default assistant straight into voice. */
    private fun assistant(pkg: String) {
        if (start(Intent(Intent.ACTION_VOICE_COMMAND))) return
        if (start(Intent(Intent.ACTION_ASSIST))) return
        launchApp(pkg)
    }

    /** Swipe up on the clock: speech-to-text, then share the text into Notion. */
    private fun voiceNote(pkg: String) {
        val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH)
            .putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
            .putExtra(RecognizerIntent.EXTRA_PROMPT, "Speak your note")
        pendingNotesPackage = pkg
        try {
            @Suppress("DEPRECATION")
            startActivityForResult(intent, voiceRequest)
        } catch (e: ActivityNotFoundException) {
            pendingNotesPackage = null
            launchApp(pkg) // no speech engine installed: just open Notion
        }
    }

    @Suppress("OVERRIDE_DEPRECATION")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != voiceRequest) return
        val pkg = pendingNotesPackage ?: return
        pendingNotesPackage = null
        val text = data?.getStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS)?.firstOrNull()
        if (resultCode != Activity.RESULT_OK || text.isNullOrBlank()) return

        val share = Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, text)
        if (!start(Intent(share).setPackage(pkg))) {
            start(Intent.createChooser(share, "Save note"))
        }
    }

    /** Apps can't flip WiFi/BT on Android 10+, so open the system panel instead. */
    private fun openPanel(panel: String) {
        val ok = when (panel) {
            "wifi" -> if (Build.VERSION.SDK_INT >= 29) start(Intent(Settings.Panel.ACTION_WIFI))
                      else start(Intent(Settings.ACTION_WIFI_SETTINGS))
            "bluetooth" -> start(Intent(Settings.ACTION_BLUETOOTH_SETTINGS))
            "sim" -> start(Intent(Settings.ACTION_NETWORK_OPERATOR_SETTINGS)) ||
                     start(Intent(Settings.ACTION_WIRELESS_SETTINGS))
            "accounts" -> start(Intent(Settings.ACTION_SYNC_SETTINGS))
            else -> false
        }
        if (!ok) start(Intent(Settings.ACTION_SETTINGS))
    }

    /** Battery, WiFi, Bluetooth, SIM. All of these need no runtime permission. */
    private fun status(): Map<String, Any> {
        val out = HashMap<String, Any>()
        try {
            val bm = getSystemService(Context.BATTERY_SERVICE) as BatteryManager
            out["battery"] = bm.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
            if (Build.VERSION.SDK_INT >= 23) out["charging"] = bm.isCharging
        } catch (e: Exception) {}

        try {
            val wm = applicationContext.getSystemService(Context.WIFI_SERVICE) as WifiManager
            out["wifiOn"] = wm.isWifiEnabled
        } catch (e: Exception) {}

        try {
            out["bluetoothOn"] = Settings.Global.getInt(contentResolver, "bluetooth_on", 0) != 0
        } catch (e: Exception) {}

        try {
            val tm = getSystemService(Context.TELEPHONY_SERVICE) as TelephonyManager
            if (tm.simState == TelephonyManager.SIM_STATE_READY) {
                out["carrier"] = tm.networkOperatorName ?: ""
                if (Build.VERSION.SDK_INT >= 28) out["signal"] = tm.signalStrength?.level ?: 0
            }
        } catch (e: Exception) {}
        return out
    }
}
