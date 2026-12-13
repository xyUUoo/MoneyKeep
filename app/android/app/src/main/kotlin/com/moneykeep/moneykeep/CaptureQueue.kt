package com.moneykeep.moneykeep

import android.content.Context
import android.graphics.Bitmap
import android.util.Log
import org.json.JSONObject
import java.io.File
import java.io.FileOutputStream

/**
 * 截图队列（v1.0.22）：支付识别时静默保存「截图 + 金额/商户/账户」，
 * 不弹窗不跳转；用户打开 App 后在「待录入账单」里逐笔确认录入。
 *
 * 存储位置：App documents 目录（与 drift 数据库同根，path_provider 可达）下的 capture_queue/，
 * 每笔两个文件：<time>_<amountCents>.json + <time>_<amountCents>.png（截图失败则无 png）。
 */
object CaptureQueue {
    private const val TAG = "MoneyKeep"

    /** 队列根目录（优先用 Flutter 侧写入的真实 documents 路径，绕开 MIUI getDir 前缀坑） */
    fun dir(context: Context): File {
        val base = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            .getString("flutter.mk_db_dir", null)
            ?: context.getDir("app_flutter", Context.MODE_PRIVATE).absolutePath
        val d = File(base, "capture_queue")
        if (!d.exists()) d.mkdirs()
        return d
    }

    /** 保存一笔（截图可为 null：截图失败/无截图能力时仍保留金额信息） */
    fun save(
        context: Context,
        bitmap: Bitmap?,
        amountCents: Long,
        merchant: String,
        account: String,
        pkg: String,
        time: Long
    ) {
        try {
            val d = dir(context)
            val prefix = "${time}_${amountCents}"
            if (bitmap != null) {
                val png = File(d, "$prefix.png")
                FileOutputStream(png).use { bitmap.compress(Bitmap.CompressFormat.PNG, 100, it) }
            }
            val info = JSONObject()
                .put("amountCents", amountCents)
                .put("merchant", merchant)
                .put("account", account)
                .put("pkg", pkg)
                .put("time", time)
                .put("shot", bitmap != null)
            File(d, "$prefix.json").writeText(info.toString())
            Log.i(TAG, "[queue] saved $prefix amt=$amountCents merchant=$merchant shot=${bitmap != null}")
        } catch (e: Throwable) {
            Log.i(TAG, "[queue] save err ${e.message?.take(60)}")
        }
    }
}
