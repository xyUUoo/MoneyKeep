package com.moneykeep.moneykeep

import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.EventChannel

/**
 * 支付捕获事件桥：通知监听服务（后台）→ Flutter（EventChannel）。
 *
 * Flutter 侧监听未就绪时暂存 pending，监听建立后补发一次。
 * 注意：EventSink.success 为 @UiThread，必须主线程调用（OCR 路径在后台线程）。
 */
object PayCaptureBus {
    @Volatile
    var sink: EventChannel.EventSink? = null
        private set

    @Volatile
    var pending: Map<String, Any?>? = null
        private set

    private val mainHandler by lazy { Handler(Looper.getMainLooper()) }

    @Synchronized
    fun attach(s: EventChannel.EventSink) {
        sink = s
        pending?.let {
            emitOnMain(s, it)
            pending = null
        }
    }

    @Synchronized
    fun detach() {
        sink = null
    }

    @Synchronized
    fun takePending(): Map<String, Any?>? {
        val p = pending
        pending = null
        return p
    }

    @Synchronized
    fun push(capture: Map<String, Any?>) {
        val s = sink
        if (s != null) {
            emitOnMain(s, capture)
        } else {
            pending = capture
        }
    }

    private fun emitOnMain(s: EventChannel.EventSink, data: Map<String, Any?>) {
        if (Looper.myLooper() == Looper.getMainLooper()) {
            s.success(data)
        } else {
            mainHandler.post { s.success(data) }
        }
    }
}
