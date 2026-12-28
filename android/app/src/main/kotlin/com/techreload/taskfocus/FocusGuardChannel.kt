package com.techreload.taskfocus

import android.app.Activity
import android.app.AppOpsManager
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.Drawable
import android.net.Uri
import android.os.Build
import android.os.Process
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream

/** The Android side of `lib/core/services/focus_guard.dart`. */
class FocusGuardChannel(private val activity: Activity) : MethodChannel.MethodCallHandler {
    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, "focused_task/focus_guard").setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "listLaunchableApps" -> listLaunchableApps(result)
                "hasUsageAccess" -> result.success(hasUsageAccess())
                "openUsageAccessSettings" -> result.success(openSettings(Settings.ACTION_USAGE_ACCESS_SETTINGS, forThisApp = false))
                "hasOverlayAccess" -> result.success(Settings.canDrawOverlays(activity))
                "openOverlaySettings" -> result.success(openSettings(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, forThisApp = true))
                "hasDndAccess" -> result.success(DoNotDisturb.hasAccess(activity))
                "openDndAccessSettings" -> result.success(openSettings(Settings.ACTION_NOTIFICATION_POLICY_ACCESS_SETTINGS, forThisApp = false))
                "startBlocking" -> {
                    BlockerService.start(activity, BlockerConfig.from(call))
                    result.success(null)
                }
                "stopBlocking" -> {
                    BlockerService.stop(activity)
                    result.success(null)
                }
                "takeBlockCount" -> result.success(BlockerService.takeBlockCount())
                "setDnd" -> {
                    DoNotDisturb.set(activity, call.argument<Boolean>("enabled") == true)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        } catch (error: Exception) {
            result.error("focus_guard", error.message, null)
        }
    }

    /** Apps with a launcher icon, without this one. Loading the icons takes a while, so not on the main thread. */
    private fun listLaunchableApps(result: MethodChannel.Result) {
        val context = activity.applicationContext
        Thread {
            val manager = context.packageManager
            val launcher = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
            val apps = manager.queryIntentActivities(launcher, 0)
                .distinctBy { it.activityInfo.packageName }
                .filter { it.activityInfo.packageName != context.packageName }
                .map {
                    mapOf(
                        "package" to it.activityInfo.packageName,
                        "name" to it.loadLabel(manager).toString(),
                        "icon" to png(it.loadIcon(manager)),
                    )
                }
            activity.runOnUiThread { result.success(apps) }
        }.start()
    }

    private fun png(icon: Drawable): ByteArray {
        val size = 96
        val bitmap = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        icon.setBounds(0, 0, size, size)
        icon.draw(Canvas(bitmap))
        val bytes = ByteArrayOutputStream()
        bitmap.compress(Bitmap.CompressFormat.PNG, 100, bytes)
        bitmap.recycle()
        return bytes.toByteArray()
    }

    @Suppress("DEPRECATION")
    private fun hasUsageAccess(): Boolean {
        val appOps = activity.getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            appOps.unsafeCheckOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS, Process.myUid(), activity.packageName)
        } else {
            appOps.checkOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS, Process.myUid(), activity.packageName)
        }
        if (mode == AppOpsManager.MODE_DEFAULT) {
            return activity.checkCallingOrSelfPermission(android.Manifest.permission.PACKAGE_USAGE_STATS) == PackageManager.PERMISSION_GRANTED
        }
        return mode == AppOpsManager.MODE_ALLOWED
    }

    /** Opens a system settings page, for this app where the page allows it. */
    private fun openSettings(action: String, forThisApp: Boolean): Any? {
        val intent = Intent(action)
        if (forThisApp) intent.data = Uri.parse("package:${activity.packageName}")
        try {
            activity.startActivity(intent)
        } catch (error: android.content.ActivityNotFoundException) {
            activity.startActivity(Intent(Settings.ACTION_SETTINGS))
        }
        return null
    }
}

/** Do Not Disturb while focusing. Only turns off what this app turned on, also after the process was killed. */
object DoNotDisturb {
    private const val PREFERENCES = "focus_guard"
    private const val KEY_PREVIOUS = "dnd_previous_filter"

    private fun manager(context: Context) = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

    fun hasAccess(context: Context): Boolean = manager(context).isNotificationPolicyAccessGranted

    fun set(context: Context, enabled: Boolean) {
        val manager = manager(context)
        if (!manager.isNotificationPolicyAccessGranted) return
        val preferences = context.getSharedPreferences(PREFERENCES, Context.MODE_PRIVATE)
        if (enabled) {
            // Do Not Disturb that the user turned on stays as it is.
            if (manager.currentInterruptionFilter != NotificationManager.INTERRUPTION_FILTER_ALL) return
            preferences.edit().putInt(KEY_PREVIOUS, manager.currentInterruptionFilter).apply()
            manager.setInterruptionFilter(NotificationManager.INTERRUPTION_FILTER_PRIORITY)
        } else if (preferences.contains(KEY_PREVIOUS)) {
            manager.setInterruptionFilter(preferences.getInt(KEY_PREVIOUS, NotificationManager.INTERRUPTION_FILTER_ALL))
            preferences.edit().remove(KEY_PREVIOUS).apply()
        }
    }
}
