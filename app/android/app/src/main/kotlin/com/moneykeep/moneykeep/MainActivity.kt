package com.moneykeep.moneykeep

import android.content.Intent
import android.provider.Settings
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private companion object {
        const val TAG = "MoneyKeep"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        // 一次性读取启动时的支付捕获（兜底）
        MethodChannel(messenger, "moneykeep/pay_capture").setMethodCallHandler { call, result ->
            when (call.method) {
                "getInitialCapture" -> {
                    result.success(PayCaptureBus.takePending())
                }
                "isNotificationAccessEnabled" -> {
                    result.success(isNotificationAccessEnabled())
                }
                "openNotificationSettings" -> {
                    startActivity(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS))
                    result.success(true)
                }
                "isAccessibilityEnabled" -> {
                    result.success(isAccessibilityEnabled())
                }
                "openAccessibilitySettings" -> {
                    startActivity(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS))
                    result.success(true)
                }
                "getCaptureLog" -> {
                    result.success(CaptureLog.list(this))
                }
                "clearCaptureLog" -> {
                    CaptureLog.clear(this)
                    result.success(true)
                }
                "shareLog" -> {
                    result.success(shareLog())
                }
                "areNotificationsEnabled" -> {
                    result.success(
                        androidx.core.app.NotificationManagerCompat.from(this)
                            .areNotificationsEnabled()
                    )
                }
                "isBatteryOptimizationExempted" -> {
                    val pm = getSystemService(android.content.Context.POWER_SERVICE)
                            as android.os.PowerManager
                    result.success(pm.isIgnoringBatteryOptimizations(packageName))
                }
                "openBatteryOptimizationSettings" -> {
                    startActivity(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS))
                    result.success(true)
                }
                "openAppDetails" -> {
                    startActivity(
                        Intent(
                            Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                            android.net.Uri.parse("package:$packageName")
                        )
                    )
                    result.success(true)
                }
                "canDrawOverlays" -> {
                    result.success(android.provider.Settings.canDrawOverlays(this))
                }
                "openOverlaySettings" -> {
                    startActivity(
                        Intent(
                            Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                            android.net.Uri.parse("package:$packageName")
                        )
                    )
                    result.success(true)
                }
                "isQuickCaptureEnabled" -> {
                    result.success(
                        getSharedPreferences("quick_capture", MODE_PRIVATE)
                            .getBoolean("enabled", true)
                    )
                }
                "setQuickCaptureEnabled" -> {
                    val v = call.argument<Boolean>("enabled") ?: true
                    getSharedPreferences("quick_capture", MODE_PRIVATE)
                        .edit()
                        .putBoolean("enabled", v)
                        .apply()
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }

        // 实时推送支付捕获
        EventChannel(messenger, "moneykeep/pay_events").setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    if (events != null) {
                        PayCaptureBus.attach(events)
                    }
                }

                override fun onCancel(arguments: Any?) {
                    PayCaptureBus.detach()
                }
            }
        )
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        extractAndPush(intent)
    }

    override fun onResume() {
        super.onResume()
        extractAndPush(intent)
    }

    private fun extractAndPush(intent: Intent?) {
        if (intent == null || !intent.hasExtra(PayNotifyService.EXTRA_AMOUNT)) return
        val amount = intent.getLongExtra(PayNotifyService.EXTRA_AMOUNT, 0)
        Log.i(PayNotifyService.TAG, "[activity] woke with amount=$amount")
        PayCaptureBus.push(
            mapOf(
                "amountCents" to amount,
                "merchant" to (intent.getStringExtra(PayNotifyService.EXTRA_MERCHANT) ?: ""),
                "pkg" to (intent.getStringExtra(PayNotifyService.EXTRA_PKG) ?: ""),
                "time" to intent.getLongExtra(PayNotifyService.EXTRA_TIME, 0),
                "account" to (intent.getStringExtra(PayNotifyService.EXTRA_ACCOUNT) ?: ""),
                "flow" to (intent.getStringExtra(PayNotifyService.EXTRA_FLOW) ?: "OUTFLOW"),
                "remark" to (intent.getStringExtra(PayNotifyService.EXTRA_REMARK) ?: ""),
            )
        )
        intent.removeExtra(PayNotifyService.EXTRA_AMOUNT)
    }

    private fun isNotificationAccessEnabled(): Boolean {
        val enabled = Settings.Secure.getString(
            contentResolver,
            "enabled_notification_listeners"
        ) ?: return false
        return enabled.split(":").any { seg ->
            seg.contains("com.moneykeep.moneykeep") && seg.contains("PayNotifyService")
        }
    }

    private fun isAccessibilityEnabled(): Boolean {
        val enabled = Settings.Secure.getString(
            contentResolver,
            "enabled_accessibility_services"
        ) ?: return false
        return enabled.split(":").any { seg ->
            seg.contains("com.moneykeep.moneykeep") && seg.contains("MoneyKeepAccessibilityService")
        }
    }

    /** 一键导出诊断日志：设备/版本/权限/识别日志 → 系统分享（微信等） */
    private fun shareLog(): Boolean {
        return try {
            val pkgInfo = packageManager.getPackageInfo(packageName, 0)
            val versionName = pkgInfo.versionName ?: "?"
            val versionCode = if (android.os.Build.VERSION.SDK_INT >= 28) {
                pkgInfo.longVersionCode
            } else {
                @Suppress("DEPRECATION")
                pkgInfo.versionCode.toLong()
            }
            val sb = StringBuilder(4096)
            sb.append("【MoneyKeep 识别诊断】\n")
            sb.append("版本: v$versionName ($versionCode)\n")
            sb.append("机型: ${android.os.Build.BRAND} ${android.os.Build.MODEL} (Android ${android.os.Build.VERSION.RELEASE} / SDK ${android.os.Build.VERSION.SDK_INT})\n")
            sb.append("无障碍服务: ${if (isAccessibilityEnabled()) "已开启" else "未开启"}\n")
            sb.append("通知使用权: ${if (isNotificationAccessEnabled()) "已开启" else "未开启"}\n")
            sb.append("通知权限: ${if (androidx.core.app.NotificationManagerCompat.from(this).areNotificationsEnabled()) "已开启" else "未开启"}\n")
            val pm = getSystemService(android.content.Context.POWER_SERVICE) as android.os.PowerManager
            sb.append("电池优化豁免: ${if (pm.isIgnoringBatteryOptimizations(packageName)) "是" else "否"}\n")
            sb.append("\n---- 识别日志 (最新在前) ----\n")
            val logs = CaptureLog.list(this)
            if (logs.isEmpty()) {
                sb.append("(暂无识别日志)\n")
            } else {
                for (e in logs) {
                    val ev = e["ev"] ?: "?"
                    val time = e["time"] as? Long ?: 0L
                    val t = java.text.SimpleDateFormat("MM-dd HH:mm:ss", java.util.Locale.getDefault())
                        .format(java.util.Date(time))
                    val ch = if (e["channel"] == "notification") "通知" else "无障碍"
                    sb.append("[$t][$ch] $ev")
                    e["pkg"]?.let { sb.append(" pkg=$it") }
                    e["amount"]?.let { sb.append(" amount=${(it as Number).toLong() / 100.0}元") }
                    e["merchant"]?.let { sb.append(" merchant=$it") }
                    e["text"]?.let { sb.append(" text=${CaptureLog.summarize(it.toString())}") }
                    sb.append("\n")
                }
            }
            val text = sb.toString()
            val intent = Intent(Intent.ACTION_SEND).apply {
                type = "text/plain"
                putExtra(Intent.EXTRA_TEXT, text)
                putExtra(Intent.EXTRA_SUBJECT, "MoneyKeep 识别日志")
            }
            startActivity(Intent.createChooser(intent, "导出识别日志"))
            true
        } catch (e: Exception) {
            Log.e(TAG, "shareLog failed", e)
            false
        }
    }
}
