package app.wasla.wasla_connect

import android.app.Application
import android.content.Intent
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

class WaslaApplication : Application() {
    var activity: MainActivity? = null
    @Volatile var background = false
        private set
    private val preferences by lazy { getSharedPreferences("wasla-connection", MODE_PRIVATE) }
    private var language = ""
    @Volatile private var translated: android.content.Context? = null
    fun label(id: Int) = (translated ?: this).getString(id)

    private fun changeLanguage(code: String) {
        require(code in setOf("ar", "en", "es", "fr", "zh"))
        if (language == code) return
        val config = android.content.res.Configuration(resources.configuration)
        config.setLocale(java.util.Locale.forLanguageTag(code))
        translated = createConfigurationContext(config)
        language = code
        ConnectionService.active?.refreshNotification()
    }

    val backgroundPreferred get() = preferences.getBoolean("keep-connected", true)
    private var paired = false
    private var sharedEngine: FlutterEngine? = null
    internal val outbox by lazy { ShareOutbox(this) }
    private val staging = Executors.newSingleThreadExecutor()
    val lastFolder get() = preferences.getString("received-folder",null)?.let(android.net.Uri::parse)
    private val main = Handler(Looper.getMainLooper())
    private val io = Executors.newSingleThreadExecutor()
    private val folders by lazy { SharedFolders(contentResolver, getSharedPreferences("wasla-transfers", MODE_PRIVATE), CopyReceipts(this), ::label) }

    private val wake by lazy {
        requireNotNull(getSystemService(android.os.PowerManager::class.java))
            .newWakeLock(android.os.PowerManager.PARTIAL_WAKE_LOCK, "Wasla:FileTransfer")
            .apply { setReferenceCounted(false) }
    }
    private var renewed = 0L
    // Called only from the file worker. A stalled peer cannot hold the CPU indefinitely.
    private fun updateWakeLock() {
        val now = android.os.SystemClock.elapsedRealtime()
        if (background && (folders.transferring || outbox.reading)) {
            if (!wake.isHeld || now - renewed > 60_000) {
                wake.acquire(120_000)
                renewed = now
            }
        } else if (wake.isHeld) wake.release()
    }

    fun engine(): FlutterEngine {
        sharedEngine?.let { return it }
        val engine = FlutterEngine(this)
        sharedEngine = engine
        MethodChannel(engine.dartExecutor.binaryMessenger, "app.wasla/phone").setMethodCallHandler { call, result ->
            val args = call.arguments as? Map<*, *> ?: emptyMap<Any, Any>()
            try {
                when (call.method) {
                    "setLanguage" -> {
                        changeLanguage(args["code"] as String)
                        result.success(null)
                    }
                    "model" -> result.success(Build.MODEL)
                    "status" -> result.success(mapOf("background" to background,
                        "backgroundPreferred" to backgroundPreferred,
                        "notices" to TransferNotices.enabled(this), "selectedShares" to outbox.count(), "hasFolder" to (lastFolder != null)))
                    "transferComplete" -> {
                        val name = (args["name"] as? String).orEmpty().take(240)
                        io.execute {
                            try {
                                val dest = (args["folder"] as? String)?.let(folders::location)
                                if (dest != null && args["toPhone"] == true)
                                    preferences.edit().putString("received-folder",dest.toString()).apply()
                                if (name.isNotBlank()) TransferNotices.complete(this,name,args["toPhone"] == true,dest)
                                main.post {result.success(emptyMap<String,Any>())}
                            } catch(e:Exception) { main.post {result.error("notification",e.message,null)} }
                        }
                    }
                    "dismissShare" -> { outbox.dismiss(); result.success(null) }
                    "approveShare" -> staging.execute {
                        try {outbox.stage(args["peer"] as String); main.post {result.success(null)}}
                        catch(e:Exception){main.post {result.error("share",e.message,null)}}
                    }
                    "shareList","shareOpen","shareRead","shareClose","shareAck" -> io.execute {
                        try {val value=outbox.handle(call.method,args);main.post {result.success(value)}}
                        catch(e:Exception){main.post {result.error("share",e.message,null)}}
                        finally { updateWakeLock() }
                    }
                    "pairedState" -> {
                        paired = args["paired"] == true
                        reconcileBackground()
                        result.success(null)
                    }
                    "endSession" -> {
                        io.execute { folders.reset(); outbox.reset(); updateWakeLock() }
                        result.success(null)
                    }
                    "roots", "list", "removeRoot", "openRead", "read", "closeRead", "openWrite",
                    "write", "commit", "cancel", "mkdir", "digest", "finishJob" -> io.execute {
                        try {
                            val answer = folders.handle(call.method, args)
                            main.post { if (engine === sharedEngine) result.success(answer) }
                        } catch (e: Exception) {
                            main.post { if (engine === sharedEngine) result.error("files", e.message, null) }
                        } finally { updateWakeLock() }
                    }
                    else -> activity?.handleUi(call, result) ?: result.error("activity", label(R.string.open_phone), null)
                }
            } catch (e: Exception) { result.error("phone", e.message, null) }
        }
        return engine
    }

    fun setBackgroundPreference(enabled: Boolean) {
        preferences.edit().putBoolean("keep-connected", enabled).apply()
        reconcileBackground()
    }

    fun reconcileBackground() {
        if (!paired || !backgroundPreferred) {
            if (background) {
                background = false
                stopService(Intent(this, ConnectionService::class.java))
            }
        } else if (!background && activity?.visibleForService == true) {
            // Android permits starting a connected-device service from a visible activity.
            try {
                startForegroundService(Intent(this, ConnectionService::class.java))
                background = true
            } catch (_: IllegalStateException) {
                // Visibility may change between the check and the system call. Retry on resume.
            }
        }
        io.execute { updateWakeLock() }
    }

    fun serviceEnded() {
        background = false
        reconcileBackground()
        releaseIfIdle()
    }

    fun releaseIfIdle() {
        if (background || activity != null || sharedEngine == null) return
        val old = sharedEngine
        sharedEngine = null
        io.execute { folders.reset(); outbox.reset(); updateWakeLock() }
        old?.destroy()
    }
}
