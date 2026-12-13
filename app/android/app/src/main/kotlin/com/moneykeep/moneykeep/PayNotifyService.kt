package com.moneykeep.moneykeep

import android.app.Notification
import android.content.Intent
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import android.util.Log

/**
 * 支付通知监听服务（M5-5 支付自动弹记账，主力通道）
 *
 * 原理：监听支付宝/微信等支付类 App 的通知 → 解析金额/商户 →
 * 通过 PayCaptureBus 推送给 Flutter（EventChannel）+ startActivity 唤醒。
 * 解析与去重逻辑见 [PaymentParser]，与无障碍通道共用。
 */
class PayNotifyService : NotificationListenerService() {

    companion object {
        const val EXTRA_AMOUNT = "pay_amount"
        const val EXTRA_MERCHANT = "pay_merchant"
        const val EXTRA_PKG = "pay_pkg"
        const val EXTRA_TIME = "pay_time"
        const val EXTRA_ACCOUNT = "pay_account"
        const val EXTRA_FLOW = "pay_flow"
        const val EXTRA_REMARK = "pay_remark"
        const val TAG = "MoneyKeep"
    }

    override fun onNotificationPosted(sbn: StatusBarNotification) {
        val pkg = sbn.packageName
        Log.i(TAG, "[notify] posted pkg=$pkg")
        val isSms = pkg in PaymentParser.SMS_PKGS
        if (pkg !in PaymentParser.PAY_PKGS && !isSms) return
        val extras = sbn.notification.extras
        val title = extras.getString(Notification.EXTRA_TITLE) ?: ""
        val text = extras.getCharSequence(Notification.EXTRA_TEXT)?.toString() ?: ""
        val big = extras.getCharSequence(Notification.EXTRA_BIG_TEXT)?.toString() ?: ""
        val content = "$title $text $big"
        Log.i(TAG, "[notify] text=${CaptureLog.summarize(content)}")
        CaptureLog.add(
            this, "notification",
            mapOf("ev" to "posted", "pkg" to pkg, "text" to CaptureLog.summarize(content))
        )
        // 短信/银行通道用银行卡短信语义（"人民币/尾号/储蓄卡"+收支动作），
        // 微信/支付宝走原支付完成语义——两套互不污染
        val pay = if (isSms) PaymentParser.smsHasPay(content) else PaymentParser.hasPaySemantics(content)
        if (!pay) {
            Log.i(TAG, "[notify] no_pay_semantics")
            CaptureLog.add(this, "notification", mapOf("ev" to "no_pay_semantics", "pkg" to pkg))
            return
        }
        val amount = PaymentParser.parseAmount(content) ?: run {
            Log.i(TAG, "[notify] no_amount")
            CaptureLog.add(this, "notification", mapOf("ev" to "no_amount", "pkg" to pkg))
            return
        }
        val merchant = if (isSms) PaymentParser.parseSmsMerchant(content) else PaymentParser.parseMerchant(content, pkg)
        // 短信通道：方向=入账/到账/收入…→收入，其余消费/支出→支出；账户=尾号XXXX/卡类型
        val flow = if (isSms) PaymentParser.smsFlow(content) else (PaymentParser.inferFlow(content) ?: "OUTFLOW")
        val account = if (isSms) PaymentParser.parseSmsAccount(content) else PaymentParser.parseAccount(content)
        // 转账备注（微信/支付宝通知场景；短信通道一般无"向XX转账"结构，返回 null 无害）
        val remark = PaymentParser.transferRemark(content)
        val now = System.currentTimeMillis()
        if (PaymentParser.isDup(this, amount, merchant, now)) {
            Log.i(TAG, "[notify] dedup amount=$amount merchant=$merchant")
            CaptureLog.add(
                this, "notification",
                mapOf("ev" to "dedup", "pkg" to pkg, "amount" to amount, "merchant" to merchant)
            )
            return
        }
        PaymentParser.record(this, amount, merchant, now)
        Log.i(TAG, "[notify] TRIGGERED amount=$amount merchant=$merchant account=$account")
        CaptureLog.add(
            this, "notification",
            mapOf(
                "ev" to "TRIGGERED",
                "pkg" to pkg,
                "amount" to amount,
                "merchant" to merchant,
                "account" to (account ?: "")
            )
        )

        val capture = mapOf(
            "amountCents" to amount,
            "merchant" to merchant,
            "pkg" to pkg,
            "time" to now,
            "account" to (account ?: ""),
            "flow" to flow,
            "remark" to (remark ?: ""),
        )
        PayCaptureBus.push(capture)
        // v1.0.22 记账方式三选一（与无障碍通道统一，同一 key flutter.capture_mode）：
        // overlay=悬浮窗 / jump=跳转 / queue=截图队列
        val mode = getSharedPreferences("FlutterSharedPreferences", MODE_PRIVATE)
            .getString("flutter.capture_mode", "overlay") ?: "overlay"
        Log.i(TAG, "[notify] mode=$mode flow=$flow")
        when (mode) {
            "queue" -> {
                // 截图队列：静默保存，不弹窗不跳转；打开 App 后逐笔录入
                CaptureQueue.save(this, null, amount, merchant, account ?: "", pkg, now)
                return
            }
            "jump" -> startActivity(payIntent(amount, merchant, pkg, account, flow, remark))
            else -> {
                // overlay：悬浮窗优先；已可见 / 无权限 → 回退跳转
                if (QuickCaptureWindow.isVisible) {
                    Log.i(TAG, "[notify] quick_already_visible")
                    return
                }
                if (android.provider.Settings.canDrawOverlays(this)) {
                    Log.i(TAG, "[notify] quick_window_shown amount=$amount merchant=$merchant account=$account flow=$flow")
                    QuickCaptureWindow.show(this, amount, merchant, account, remark ?: "", flow)
                    return
                }
                startActivity(payIntent(amount, merchant, pkg, account, flow, remark))
            }
        }
    }

    private fun payIntent(
        amount: Long, merchant: String, pkg: String, account: String?, flow: String, remark: String?
    ): Intent {
        val now = System.currentTimeMillis()
        return Intent(this, MainActivity::class.java).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
            putExtra(PayNotifyService.Companion.EXTRA_AMOUNT, amount)
            putExtra(PayNotifyService.Companion.EXTRA_MERCHANT, merchant)
            putExtra(PayNotifyService.Companion.EXTRA_PKG, pkg)
            putExtra(PayNotifyService.Companion.EXTRA_TIME, now)
            putExtra(PayNotifyService.Companion.EXTRA_ACCOUNT, account ?: "")
            putExtra(PayNotifyService.Companion.EXTRA_FLOW, flow)
            putExtra(PayNotifyService.Companion.EXTRA_REMARK, remark ?: "")
        }
    }
}
