package app.wasla.wasla_connect

import android.app.*
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.SystemClock

private fun Context.label(id: Int) = (applicationContext as WaslaApplication).label(id)

object TransferNotices {
    private const val channel = "wasla-transfers"
    private fun manager(context: Context) = requireNotNull(context.getSystemService(NotificationManager::class.java))
    private fun channel(context: Context): NotificationManager {
        val manager = manager(context)
        manager.createNotificationChannel(NotificationChannel(channel, context.label(R.string.transfer_channel), NotificationManager.IMPORTANCE_DEFAULT))
        return manager
    }
    fun enabled(context: Context): Boolean {
        val manager = channel(context)
        return manager.areNotificationsEnabled() && manager.getNotificationChannel(channel).importance != NotificationManager.IMPORTANCE_NONE
    }
    fun open(context: Context): PendingIntent = PendingIntent.getActivity(context, 0,
        Intent(context, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP),
        PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)

    fun folderIntent(context:Context, uri:android.net.Uri): Intent {
        val view=Intent(Intent.ACTION_VIEW).setDataAndType(uri,android.provider.DocumentsContract.Document.MIME_TYPE_DIR)
            .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        if(view.resolveActivity(context.packageManager)!=null) return view
        return Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).putExtra(android.provider.DocumentsContract.EXTRA_INITIAL_URI,uri)
    }
    fun complete(context: Context, name: String, incoming: Boolean, folder:android.net.Uri?) {
        if (!enabled(context)) return
        val openFolder = if(folder != null && incoming) PendingIntent.getActivity(context,folder.hashCode(),
            folderIntent(context,folder),PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT) else open(context)
        val note = Notification.Builder(context, channel).setSmallIcon(android.R.drawable.stat_sys_download_done)
            .setContentTitle(if (incoming) context.label(R.string.from_pc_notice) else context.label(R.string.to_pc_notice))
            .setContentText(name).setContentIntent(openFolder).setAutoCancel(true)
            .apply { if(incoming && folder != null) addAction(android.R.drawable.ic_menu_view, context.label(R.string.open_folder),openFolder) }.build()
        manager(context).notify("transfer", (SystemClock.elapsedRealtime() and 0x7fffffffL).toInt(), note)
    }
}

class ConnectionService : Service() {
    companion object { var active: ConnectionService? = null
        private set
    }
    override fun onCreate() {
        super.onCreate()
        active = this
    }
    override fun onBind(intent: Intent?) = null
    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        refreshNotification()
        val owner = application as WaslaApplication
        if (intent?.action == "stop") owner.setBackgroundPreference(false)
        if (!owner.background) stopSelf()
        return START_NOT_STICKY
    }
    fun refreshNotification() {
        val manager = requireNotNull(getSystemService(NotificationManager::class.java))
        manager.createNotificationChannel(NotificationChannel("connection", label(R.string.conn_channel), NotificationManager.IMPORTANCE_LOW))
        val stop = PendingIntent.getService(this, 0, Intent(this, ConnectionService::class.java).setAction("stop"),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
        val note = Notification.Builder(this, "connection").setSmallIcon(android.R.drawable.stat_notify_sync)
            .setContentTitle(label(R.string.bg_title)).setContentText(label(R.string.bg_hint))
            .setContentIntent(TransferNotices.open(this)).setOngoing(true)
            .addAction(android.R.drawable.ic_delete, label(R.string.bg_stop), stop).build()
        if (Build.VERSION.SDK_INT >= 29) startForeground(22, note, ServiceInfo.FOREGROUND_SERVICE_TYPE_CONNECTED_DEVICE)
        else startForeground(22, note)
    }
    override fun onDestroy() {
        active = null
        stopForeground(STOP_FOREGROUND_REMOVE)
        (application as WaslaApplication).serviceEnded()
        super.onDestroy()
    }
}
