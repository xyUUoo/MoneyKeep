package com.moneykeep.moneykeep

import android.content.Context
import android.graphics.Bitmap
import android.util.Log
import java.util.concurrent.atomic.AtomicBoolean

/**
 * PP-OCR (RapidOCR) 本地离线识别引擎（v1.0.23，原生 C API 版）
 *
 * 与 MAA 桌面版同款方案：PP-OCRv5 det.onnx + rec.onnx + keys.txt。
 * Android 15 (HyperOS 2) 上 onnxruntime 的 Java JNI 层（OrtSession.run 输出转换）必崩，
 * 故改用原生 C API：cpp/ocr_engine.cpp 直连 libonnxruntime.so，全流程 C++ 推理，
 * Kotlin 只负责读模型字节、传像素、收文本。
 *
 * 管线：截图 → det（DB 文本检测）→ 连通域 → rec（CTC 解码），参数照 RapidOCR 标准。
 */
class PaddleOcrEngine(context: Context) {

    companion object {
        private const val TAG = "MoneyKeep"

        init {
            System.loadLibrary("ocr_engine")
        }
    }

    // 注意：必须放类顶层（实例方法），JNI 名才是 Java_..._PaddleOcrEngine_nativeInit；
    // 放 companion 里会变成 ..._PaddleOcrEngine_00024Companion_nativeInit，与 C++ 符号对不上
    private external fun nativeInit(detModel: ByteArray, recModel: ByteArray, keysBytes: ByteArray): Long
    private external fun nativeRecognize(handle: Long, pixels: IntArray, w: Int, h: Int): String
    private external fun nativeClose(handle: Long)

    private var handle = 0L
    private val ready = AtomicBoolean(false)

    /** 初始化失败原因（供日志） */
    var initError: String? = null
        private set

    init {
        try {
            val t0 = System.currentTimeMillis()
            val det = context.assets.open("ocr/det.onnx").use { it.readBytes() }
            val rec = context.assets.open("ocr/rec.onnx").use { it.readBytes() }
            val keys = context.assets.open("ocr/keys.txt").use { it.readBytes() }
            handle = nativeInit(det, rec, keys)
            ready.set(handle != 0L)
            initError = if (ready.get()) null else "ppocr native init returned 0"
            Log.i(TAG, "[ppocr] kotlin init ok handle=$handle cost=${System.currentTimeMillis() - t0}ms")
        } catch (e: Throwable) {
            initError = "ppocr init: ${e.message?.take(80)}"
            Log.i(TAG, "[ppocr] init fail ${initError}")
            handle = 0L
        }
    }

    val isReady: Boolean get() = ready.get()

    /** 整页识别：det 找文本块 → rec 逐块识别 → 按 y 排序拼接（原生层完成） */
    fun recognize(bitmap: Bitmap): String {
        if (handle == 0L) return ""
        val w = bitmap.width
        val h = bitmap.height
        val px = IntArray(w * h)
        bitmap.getPixels(px, 0, w, 0, 0, w, h)
        return try {
            nativeRecognize(handle, px, w, h)
        } catch (e: Throwable) {
            Log.i(TAG, "[ppocr] recognize ex ${e.message?.take(60)}")
            ""
        }
    }

    fun close() {
        if (handle != 0L) {
            try { nativeClose(handle) } catch (_: Throwable) {}
            handle = 0L
            ready.set(false)
        }
    }
}
