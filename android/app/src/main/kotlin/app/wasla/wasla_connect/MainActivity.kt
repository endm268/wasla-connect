package app.wasla.wasla_connect

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodCall

class MainActivity : FlutterActivity() {
    private val session get() = application as WaslaApplication
    private var notificationRequest: MethodChannel.Result? = null
    private var picker: MethodChannel.Result? = null
    private var networkRequest: MethodChannel.Result? = null

    override fun onCreate(state: android.os.Bundle?) {
        super.onCreate(state)
        if(state == null) session.outbox.capture(intent)
    }
    override fun onNewIntent(intent:Intent) {
        super.onNewIntent(intent)
        session.outbox.capture(intent)
    }

    override fun provideFlutterEngine(context: Context): FlutterEngine = session.engine()
    override fun shouldDestroyEngineWithHost() = false

    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        session.activity = this
    }

    var visibleForService = false
        private set

    override fun onResume() {
        super.onResume()
        visibleForService = true
        session.reconcileBackground()
    }

    override fun onPause() {
        visibleForService = false
        super.onPause()
    }

    fun handleUi(call: MethodCall, result: MethodChannel.Result) {
        val args = call.arguments as? Map<*, *> ?: emptyMap<Any, Any>()
        try {
            when (call.method) {
                "openLastFolder" -> {
                    startActivity(TransferNotices.folderIntent(this,requireNotNull(session.lastFolder)))
                    result.success(null)
                }
                "setBackground" -> {
                    session.setBackgroundPreference(args["enabled"] == true)
                    result.success(null)
                }
                "enableNotices" -> {
                    val permission = "android.permission.POST_NOTIFICATIONS"
                    if (Build.VERSION.SDK_INT >= 33 && checkSelfPermission(permission) != PackageManager.PERMISSION_GRANTED &&
                        (!getPreferences(MODE_PRIVATE).getBoolean("asked-transfer-notices", false) ||
                        shouldShowRequestPermissionRationale(permission))) {
                        check(notificationRequest == null)
                        notificationRequest = result
                        getPreferences(MODE_PRIVATE).edit().putBoolean("asked-transfer-notices", true).apply()
                        requestPermissions(arrayOf(permission), 7105)
                    } else {
                        startActivity(Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                            .putExtra(Settings.EXTRA_APP_PACKAGE, packageName))
                        result.success(null)
                    }
                }
                "allowNetwork" -> {
                    val perm = "android.permission.ACCESS_LOCAL_NETWORK"
                    if (Build.VERSION.SDK_INT >= 37 && applicationInfo.targetSdkVersion >= 37 &&
                        checkSelfPermission(perm) != PackageManager.PERMISSION_GRANTED) {
                        networkRequest = result
                        requestPermissions(arrayOf(perm), 7103)
                    } else result.success(true)
                }
                "addRoot" -> {
                    check(picker == null)
                    picker = result
                    startActivityForResult(Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).addFlags(
                        Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION or
                        Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION), 7101)
                }
                else -> result.notImplemented()
            }
        } catch (e: Exception) { result.error("phone", e.message, null) }
    }

    @Deprecated("Android activity result bridge")
    override fun onActivityResult(request: Int, code: Int, data: Intent?) {
        super.onActivityResult(request, code, data)
        if (request == 7101) {
            val pending = picker; picker = null
            try {
                val uri = data?.data
                if (code == Activity.RESULT_OK && uri != null) {
                    contentResolver.takePersistableUriPermission(uri, data.flags and
                        (Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION))
                }
                pending?.success(uri != null && code == Activity.RESULT_OK)
            } catch (e: Exception) { pending?.error("folder", e.message, null) }
        }
    }

    override fun onRequestPermissionsResult(code: Int, perms: Array<String>, grants: IntArray) {
        super.onRequestPermissionsResult(code, perms, grants)
        if (code == 7105) {
            notificationRequest?.success(null)
            notificationRequest = null
        }
        if (code == 7103) {
            networkRequest?.success(grants.firstOrNull() == PackageManager.PERMISSION_GRANTED)
            networkRequest = null
        }
    }

    override fun onDestroy() {
        val owner = session
        if (owner.activity === this) owner.activity = null
        for (pending in listOf(picker, notificationRequest, networkRequest)) {
            pending?.success(false)
        }
        super.onDestroy()
        if (!isChangingConfigurations) owner.releaseIfIdle()
    }
}
