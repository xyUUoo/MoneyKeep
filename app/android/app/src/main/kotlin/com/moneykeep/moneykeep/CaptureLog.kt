package com.moneykeep.moneykeep

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject

/**
 * 支付识别诊断日志（M5-9 识别日志页）。
 *
 * 通知通道 / 无障碍通道每次识别尝试的关键节点都记一条（时间/通道/包名/
 * 文本摘要/语义结果/金额/触发与否），App 内「识别日志」页可查看与清空。
 * 最多保留最近 40 条，循环覆盖；只存最近 200 字符文本摘要，不存全文。
 */
object CaptureLog {

    private const val KEY = "capture_log"
    private const val MAX = 40
    private const val TEXT_MAX = 200

    @Synchronized
    fun add(context: Context, channel: String, entry: Map<String, Any?>) {
        val sp = context.getSharedPreferences("pay_capture_log", Context.MODE_PRIVATE)
        val raw = sp.getString(KEY, null)
        val arr = if (raw.isNullOrEmpty()) JSONArray() else try {
            JSONArray(raw)
        } catch (_: Exception) {
            JSONArray()
        }
        val obj = JSONObject()
        obj.put("time", System.currentTimeMillis())
        obj.put("channel", channel)
        for ((k, v) in entry) {
            when (v) {
                null -> obj.put(k, JSONObject.NULL)
                is String -> obj.put(k, v)
                is Long -> obj.put(k, v)
                is Int -> obj.put(k, v)
                is Boolean -> obj.put(k, v)
                else -> obj.put(k, v.toString())
            }
        }
        arr.put(obj)
        while (arr.length() > MAX) {
            arr.remove(0)
        }
        sp.edit().putString(KEY, arr.toString()).apply()
    }

    @Synchronized
    fun list(context: Context): List<Map<String, Any?>> {
        val sp = context.getSharedPreferences("pay_capture_log", Context.MODE_PRIVATE)
        val raw = sp.getString(KEY, null) ?: return emptyList()
        val arr = try {
            JSONArray(raw)
        } catch (_: Exception) {
            return emptyList()
        }
        val out = ArrayList<Map<String, Any?>>(arr.length())
        for (i in 0 until arr.length()) {
            val o = arr.optJSONObject(i) ?: continue
            val m = HashMap<String, Any?>()
            val keys = o.keys()
            while (keys.hasNext()) {
                val k = keys.next()
                m[k] = when (val v = o.opt(k)) {
                    JSONObject.NULL -> null
                    else -> v
                }
            }
            out.add(m)
        }
        return out
    }

    @Synchronized
    fun clear(context: Context) {
        context.getSharedPreferences("pay_capture_log", Context.MODE_PRIVATE)
            .edit().remove(KEY).apply()
    }

    /** 文本摘要（去空白、截断） */
    fun summarize(text: String): String {
        val t = text.replace(Regex("\\s+"), " ").trim()
        return if (t.length > TEXT_MAX) t.substring(0, TEXT_MAX) + "…" else t
    }
}
