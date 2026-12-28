package com.techreload.taskfocus

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import io.flutter.plugin.common.MethodCall
import java.util.concurrent.atomic.AtomicInteger

/** What to block and the (already localized) texts to show. */
data class BlockerConfig(
    val packages: Set<String>,
    val channelName: String,
    val alertChannelName: String,
    val notificationTitle: String,
    val notificationText: String,
    val blockedMessage: String,
    val closeLabel: String,
    val backLabel: String,
) {
    companion object {
        /** Stands for the app's name in [blockedMessage], like `BlockingRequest.appPlaceholder` in Dart. */
        const val APP_PLACEHOLDER = "\u0001"

        fun from(call: MethodCall): BlockerConfig {
            fun text(name: String) = call.argument<String>(name).orEmpty()
            return BlockerConfig(
                packages = call.argument<List<String>>("packages").orEmpty().toSet(),
                channelName = text("channelName"),
                alertChannelName = text("alertChannelName"),
                notificationTitle = text("notificationTitle"),
                notificationText = text("notificationText"),
                blockedMessage = text("blockedMessage"),
                closeLabel = text("closeLabel"),
                backLabel = text("backLabel"),
            )
        }
    }
}

/**
 * Foreground service that asks [UsageStatsManager] about every second which app is in front and puts
 * [BlockActivity] over a blocked one. It is never restarted by the system.
 */
class BlockerService : Service() {
    private val handler = Handler(Looper.getMainLooper())
    private var lastQuery = 0L
    private var foreground: String? = null

    /** The blocked app that was already handled, so one visit counts once. */
    private var handled: String? = null

    private val poll = object : Runnable {
        override fun run() {
            checkForeground()
            handler.postDelayed(this, POLL_MILLIS)
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val config = config
        if (config == null) {
            stopSelf()
            return START_NOT_STICKY
        }
        // A foreground service has to show its notification once started, also if it was stopped meanwhile.
        val notification = ongoingNotification(config)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startForeground(ONGOING_ID, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE)
        } else {
            startForeground(ONGOING_ID, notification)
        }
        if (!active) {
            stopSelf()
            return START_NOT_STICKY
        }
        instance = this
        lastQuery = System.currentTimeMillis()
        handler.removeCallbacks(poll)
        handler.post(poll)
        return START_NOT_STICKY
    }

    override fun onTaskRemoved(rootIntent: Intent?) {
        // Swiping the app away ends focus; swiping away the block screen doesn't.
        if (rootIntent?.component?.className == MainActivity::class.java.name) {
            DoNotDisturb.set(this, false)
            stopSelf()
        }
        super.onTaskRemoved(rootIntent)
    }

    override fun onDestroy() {
        handler.removeCallbacks(poll)
        manager().cancel(BLOCKED_ID)
        if (instance === this) instance = null
        super.onDestroy()
    }

    private fun update(config: BlockerConfig) {
        manager().notify(ONGOING_ID, ongoingNotification(config))
        if (config.packages.isEmpty()) manager().cancel(BLOCKED_ID)
    }

    @Suppress("DEPRECATION") // MOVE_TO_FOREGROUND is ACTIVITY_RESUMED, which needs API 29.
    private fun checkForeground() {
        val config = config?.takeIf { active } ?: return
        val usage = getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val now = System.currentTimeMillis()
        // The events of the last seconds can arrive late, so they are looked at again.
        val events = usage.queryEvents(lastQuery - OVERLAP_MILLIS, now) ?: return
        lastQuery = now
        val event = UsageEvents.Event()
        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            if (event.eventType == UsageEvents.Event.MOVE_TO_FOREGROUND) foreground = event.packageName
        }
        val app = foreground
        if (app == null || app !in config.packages) {
            handled = null
        } else if (app != handled) {
            handled = app
            block(app, config)
        }
    }

    private fun block(app: String, config: BlockerConfig) {
        blockCount.incrementAndGet()
        val name = try {
            packageManager.getApplicationLabel(packageManager.getApplicationInfo(app, 0)).toString()
        } catch (error: PackageManager.NameNotFoundException) {
            app
        }
        val message = config.blockedMessage.replace(BlockerConfig.APP_PLACEHOLDER, name)
        manager().notify(BLOCKED_ID, blockedNotification(config, message))
        // Allowed from the background with "Display over other apps"; without it the notification remains.
        startActivity(
            Intent(this, BlockActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK)
                .putExtra(BlockActivity.EXTRA_MESSAGE, message)
                .putExtra(BlockActivity.EXTRA_CLOSE, config.closeLabel)
                .putExtra(BlockActivity.EXTRA_BACK, config.backLabel),
        )
    }

    private fun manager() = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

    private fun openApp(): PendingIntent = PendingIntent.getActivity(
        this,
        0,
        packageManager.getLaunchIntentForPackage(packageName),
        PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
    )

    @Suppress("DEPRECATION")
    private fun builder(channelId: String, channelName: String, importance: Int): Notification.Builder {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return Notification.Builder(this)
        manager().createNotificationChannel(NotificationChannel(channelId, channelName, importance))
        return Notification.Builder(this, channelId)
    }

    private fun ongoingNotification(config: BlockerConfig): Notification =
        builder("focusGuard", config.channelName, NotificationManager.IMPORTANCE_LOW)
            .setSmallIcon(R.mipmap.launcher_icon)
            .setContentTitle(config.notificationTitle)
            .setContentText(config.notificationText)
            .setContentIntent(openApp())
            .setOngoing(true)
            .build()

    /** Reopens Focused Task from the block. */
    private fun blockedNotification(config: BlockerConfig, message: String): Notification =
        builder("focusGuardBlocked", config.alertChannelName, NotificationManager.IMPORTANCE_DEFAULT)
            .setSmallIcon(R.mipmap.launcher_icon)
            .setContentTitle(message)
            .setContentText(config.backLabel)
            .setContentIntent(openApp())
            .setAutoCancel(true)
            .build()

    companion object {
        private const val ONGOING_ID = 7001
        private const val BLOCKED_ID = 7002
        private const val POLL_MILLIS = 1000L
        private const val OVERLAP_MILLIS = 2000L

        /** The latest request; kept after [stop] for a start that is still on its way. */
        private var config: BlockerConfig? = null

        /** Whether the blocker is wanted. */
        private var active = false
        private var instance: BlockerService? = null
        private val blockCount = AtomicInteger()

        /** Starts the service; a running one is only updated, which also works while the app is in the background. */
        fun start(context: Context, next: BlockerConfig) {
            config = next
            active = true
            val running = instance
            if (running != null) {
                running.update(next)
                return
            }
            val intent = Intent(context, BlockerService::class.java)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(intent)
            } else {
                context.startService(intent)
            }
        }

        fun stop(context: Context) {
            active = false
            // A service that hasn't started yet stops itself: stopping it before that would crash the app.
            if (instance == null) return
            instance = null
            context.stopService(Intent(context, BlockerService::class.java))
        }

        fun takeBlockCount(): Int = blockCount.getAndSet(0)
    }
}
