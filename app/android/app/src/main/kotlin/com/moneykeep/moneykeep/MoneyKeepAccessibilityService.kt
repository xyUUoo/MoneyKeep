package com.moneykeep.moneykeep

import android.accessibilityservice.AccessibilityService
import android.content.Intent
import android.graphics.Bitmap
import android.os.Handler
import android.os.Looper
import android.util.Log
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo
import com.googlecode.tesseract.android.TessBaseAPI
import java.util.concurrent.Executors

/**
 * 无障碍辅助通道（M5-8 支付自动弹记账兜底）。
 *
 * 与通知监听互补：支付 App 通知权限未开启 / 通知被系统拦截时，
 * 通过读取屏幕内容（支付完成页 / 到账页）识别金额与商户并触发记账。
 *
 * 隐私说明：仅在本机遍历活动窗口文本做正则解析，不上传、不存储原文。
 *
 * v1.0.16 时序修复：延迟 250ms 取文本，空文本自动重试 2 次。
 * v1.0.17 双路提取：事件源 getSource() + 整窗 rootInActiveWindow 合并。
 * v1.0.18~20 OCR 兜底（ML Kit）：微信等关闭无障碍节点时截屏+OCR。
 * v1.0.21 引擎更换：ML Kit 在该设备初始化 NPE（国产 ROM 兼容问题），
 * 改用 Tesseract 离线中文 OCR（tessdata_fast/chi_sim，模型打包进 assets）。
 */
class MoneyKeepAccessibilityService : AccessibilityService() {

    companion object {
        const val TAG = "MoneyKeep"
        private const val PROCESS_DELAY_MS = 200L   // 等页面渲染完再取文本
        private const val RETRY_DELAY_MS = 300L     // 空文本重试间隔
        private const val MAX_RETRY = 1             // 节点文本重试（OCR 兜底前最多重试 1 次）
        private const val COOLDOWN_MS = 2000L       // 节点识别冷却
        private const val OCR_COOLDOWN_MS = 5000L   // OCR 冷却（截屏+识别开销大）
        private const val OCR_PROGRESS_COOLDOWN_MS = 800L // 支付流程中 OCR 短冷却（快速重试，防漏）
        // 空闲回收：OCR 引擎（PP-OCR ONNX ~90MB Native 内存）只在支付场景需要，
        // 10 分钟无识别活动自动关闭释放内存，下次支付触发时重新加载（~600ms，确认页停留期足够）
        private const val OCR_RECYCLE_MS = 10 * 60 * 1000L
        private const val OCR_IDLE_CHECK_MS = 60 * 1000L
        private const val LANG = "chi_sim"
    }

    private val handler = Handler(Looper.getMainLooper())
    private val ocrExecutor = Executors.newSingleThreadExecutor()
    private var lastProcessAt = 0L
    private var lastOcrAt = 0L
    // 最近一次 OCR 实际执行时间：用于空闲回收判定
    @Volatile private var lastOcrActivityAt = System.currentTimeMillis()
    private var pendingPkg: String? = null
    // 支付流程进行中标志：指纹/密码页 OCR 命中后置 true，
    // 期间跳过 OCR 冷却，保证支付成功页一出现就能立即识别
    @Volatile private var payInProgress = false

    // Tesseract 懒加载：首次 OCR 时初始化（服务创建阶段不加载，避免绑定失败）
    private var tessRef: TessBaseAPI? = null

    // PP-OCR 懒加载（v1.0.23，MAA 同款 RapidOCR 方案；初始化失败则回退 Tesseract）
    @Volatile private var paddleRef: PaddleOcrEngine? = null
    private fun paddleOcr(): PaddleOcrEngine? {
        val existing = paddleRef
        if (existing != null) return existing
        return try {
            val pp = PaddleOcrEngine(this)
            paddleRef = pp
            pp
        } catch (e: Throwable) {
            Log.i(TAG, "[a11y] ppocr init fail ${e.message?.take(60)}")
            null
        }
    }

    private fun tess(): TessBaseAPI? {
        val existing = tessRef
        if (existing != null) return existing
        return try {
            val tess = TessBaseAPI()
            val filesDir = filesDir.absolutePath
            // 首次运行：把打包的 chi_sim.traineddata 复制到 files/tessdata/
            val tessdataDir = filesDir + "/tessdata"
            val target = java.io.File(tessdataDir, "$LANG.traineddata")
            if (!target.exists()) {
                val dir = java.io.File(tessdataDir)
                if (!dir.exists()) dir.mkdirs()
                assets.open("tessdata/$LANG.traineddata").use { input ->
                    target.outputStream().use { output -> input.copyTo(output) }
                }
                Log.i(TAG, "[a11y] ocr_model_copied size=${target.length()}")
            }
            if (!tess.init(filesDir, LANG, TessBaseAPI.OEM_DEFAULT)) {
                Log.i(TAG, "[a11y] ocr_init_fail tess init=false")
                tess.recycle()
                null
            } else {
                tessRef = tess
                Log.i(TAG, "[a11y] ocr_ready")
                tess
            }
        } catch (e: Throwable) {
            Log.i(TAG, "[a11y] ocr_init_fail ${e.message}")
            null
        }
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        Log.i(TAG, "[a11y] service_connected")
        // 预热 PP-OCR：后台线程提前加载模型，避免首次识别现场初始化（读 assets + 建 session 几百 ms~1s）
        ocrExecutor.execute {
            val t0 = System.currentTimeMillis()
            val pp = paddleOcr()
            Log.i(TAG, "[a11y] ppocr prewarm ok=${pp != null} cost=${System.currentTimeMillis() - t0}ms")
        }
        // 空闲回收周期检查：每分钟看一次 OCR 引擎是否长期空闲，是则释放 Native 内存（~90MB）
        handler.postDelayed(object : Runnable {
            override fun run() {
                maybeRecycleOcr()
                handler.postDelayed(this, OCR_IDLE_CHECK_MS)
            }
        }, OCR_IDLE_CHECK_MS)
    }

    /** OCR 引擎空闲回收：超过阈值无识别活动 → 关闭 PP-OCR/Tesseract，释放 Native 内存；
     *  下次支付触发时按需重新加载（确认页停留期足够完成 ~600ms 初始化） */
    private fun maybeRecycleOcr() {
        val idle = System.currentTimeMillis() - lastOcrActivityAt
        if (idle <= OCR_RECYCLE_MS) return
        val pp = paddleRef
        val tess = tessRef
        if (pp == null && tess == null) return
        Log.i(TAG, "[a11y] ocr_idle_recycle idle=${idle / 1000}s pp=${pp != null} tess=${tess != null}")
        if (pp != null) {
            try { pp.close() } catch (e: Throwable) { Log.i(TAG, "[a11y] recycle_pp_err ${e.message?.take(40)}") }
            paddleRef = null
        }
        if (tess != null) {
            try { tess.recycle() } catch (e: Throwable) { Log.i(TAG, "[a11y] recycle_tess_err ${e.message?.take(40)}") }
            tessRef = null
        }
        System.gc()
    }

    override fun onUnbind(intent: Intent?): Boolean {
        Log.i(TAG, "[a11y] service_unbind")
        return super.onUnbind(intent)
    }

    override fun onDestroy() {
        Log.i(TAG, "[a11y] service_destroy")
        super.onDestroy()
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null) return
        // 悬浮窗记账期间：跳过一切识别（不解析、不截图、不 OCR）
        if (QuickCaptureWindow.isVisible) return
        val pkg = event.packageName?.toString() ?: return
        if (pkg !in PaymentParser.PAY_PKGS) return
        if (event.eventType != AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED &&
            event.eventType != AccessibilityEvent.TYPE_WINDOW_CONTENT_CHANGED
        ) return
        Log.i(TAG, "[a11y] event pkg=$pkg type=${event.eventType}")

        // 冷却：最近 2 秒内已实际处理过，忽略新事件（避免事件风暴重复排队）
        val now = System.currentTimeMillis()
        val isWindowSwitch = event.eventType == AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED
        // 滚动/内容变化（2048）受 2 秒处理冷却：聊天列表滚动风暴不重复处理
        // 窗口切换（32，转账页→确认页→成功页）不受冷却：页面变了必须重新识别，否则关键页被吞（"转了没反应"根因）
        if (!isWindowSwitch && now - lastProcessAt < COOLDOWN_MS) return

        // 同一包名已在排队，不重复排（窗口切换允许覆盖旧排队任务）
        if (!isWindowSwitch && pendingPkg == pkg) return
        if (isWindowSwitch) pendingPkg = null
        pendingPkg = pkg
        val source = event.source // 事件源节点，微信隐藏整窗树但事件源可能可见
        handler.postDelayed({ processWindow(pkg, now, source, 0) }, PROCESS_DELAY_MS)
    }

    private fun processWindow(
        pkg: String,
        eventTime: Long,
        source: AccessibilityNodeInfo?,
        retry: Int
    ) {
        if (pkg != pendingPkg) return
        // 排队期间已被实际处理，放弃本次
        val now = System.currentTimeMillis()
        if (now - lastProcessAt < COOLDOWN_MS) {
            pendingPkg = null
            return
        }

        // —— 双路收集：事件源子树优先 + 整窗兜底 ——
        val sb = StringBuilder(1024)
        val srcOk = collectFrom(source, sb)
        val rootOk = collectFrom(rootInActiveWindow, sb)
        val text = sb.toString()
        Log.i(
            TAG,
            "[a11y] screen($retry) src=$srcOk root=$rootOk len=${text.length} text=${CaptureLog.summarize(text)}"
        )

        // 节点文本为空：微信等关闭了无障碍树 → OCR 截屏兜底
        if (text.length < 2) {
            if (retry < MAX_RETRY) {
                handler.postDelayed(
                    { processWindow(pkg, eventTime, source, retry + 1) },
                    RETRY_DELAY_MS
                )
            } else {
                tryOcrFallback(pkg, eventTime)
            }
            return
        }

        handleText(pkg, eventTime, text, now)
    }

    /** 节点文本全部为空 → 无障碍截屏 + OCR（支付进行中短冷却 800ms，平时 5 秒） */
    private fun tryOcrFallback(pkg: String, eventTime: Long) {
        val now = System.currentTimeMillis()
        val cooldown = if (payInProgress) OCR_PROGRESS_COOLDOWN_MS else OCR_COOLDOWN_MS
        if (now - lastOcrAt < cooldown) {
            Log.i(TAG, "[a11y] ocr_skip_cooldown")
            CaptureLog.add(this, "accessibility", mapOf("ev" to "no_pay_semantics", "pkg" to pkg, "len" to 0))
            pendingPkg = null
            return
        }
        lastOcrAt = now
        Log.i(TAG, "[a11y] ocr_start pkg=$pkg")
        CaptureLog.add(this, "accessibility", mapOf("ev" to "ocr_start", "pkg" to pkg))
        try {
            takeScreenshot(
                android.view.Display.DEFAULT_DISPLAY,
                ocrExecutor,
                object : TakeScreenshotCallback {
                    override fun onSuccess(screenshot: ScreenshotResult) {
                        handleScreenshot(pkg, eventTime, screenshot)
                    }

                    override fun onFailure(errorCode: Int) {
                        Log.i(TAG, "[a11y] ocr_screenshot_failed code=$errorCode")
                        CaptureLog.add(
                            this@MoneyKeepAccessibilityService, "accessibility",
                            mapOf("ev" to "ocr_fail", "pkg" to pkg, "code" to errorCode)
                        )
                        pendingPkg = null
                    }
                }
            )
        } catch (e: Throwable) {
            Log.i(TAG, "[a11y] ocr_take_exception ${e.message}")
            CaptureLog.add(this, "accessibility", mapOf("ev" to "ocr_fail", "pkg" to pkg))
            pendingPkg = null
        }
    }

    private fun handleScreenshot(
        pkg: String,
        eventTime: Long,
        screenshot: ScreenshotResult
    ) {
        val hardwareBuffer = screenshot.hardwareBuffer ?: run {
            pendingPkg = null
            return
        }
        val bitmap = Bitmap.wrapHardwareBuffer(hardwareBuffer, screenshot.colorSpace)
            ?.copy(Bitmap.Config.ARGB_8888, false)
        hardwareBuffer.close()
        if (bitmap == null) {
            pendingPkg = null
            return
        }
        try {
            // v1.0.23 优先 PP-OCR（MAA 同款，精度高）；失败/空结果回退 Tesseract
            Log.i(TAG, "[a11y] shot size=${bitmap.width}x${bitmap.height}")
            var text: String? = null
            var ppUsed = false
            val pp = paddleOcr()
            if (pp != null) {
                try {
                    val t0 = System.currentTimeMillis()
                    // PP-OCR 只识别页面上部 ~45%：支付页的金额/转账对象/商户都在顶部。
                    // 全屏 2712 高缩到 det 736 后文字仅 ~8px，det 检不出（之前 len=0 的根因）；
                    // 裁剪后同样 736 输入，文字 ~20px，识别率显著提升且更快
                    val ppSrc = if (bitmap.height > 1400) {
                        val cropH = (bitmap.height * 0.45f).toInt()
                        Bitmap.createBitmap(bitmap, 0, 0, bitmap.width, cropH)
                    } else bitmap
                    val r = pp.recognize(ppSrc)
                    if (ppSrc !== bitmap) ppSrc.recycle()
                    Log.i(TAG, "[a11y] ppocr text len=${r.length} cost=${System.currentTimeMillis() - t0}ms")
                    if (r.length >= 2) { text = r; ppUsed = true }
                } catch (e: Throwable) {
                    Log.i(TAG, "[a11y] ppocr err ${e.message?.take(60)}")
                }
            }
            if (text == null) {
                val tess = tess()
                if (tess == null) {
                    Log.i(TAG, "[a11y] ocr_no_engine")
                    CaptureLog.add(this, "accessibility", mapOf("ev" to "ocr_fail", "pkg" to pkg))
                    bitmap.recycle()
                    pendingPkg = null
                    return
                }
                // Tesseract 同样只识别页面上部 ~45%（金额/对象/商户都在顶部），更快更聚焦
                val topCrop = if (bitmap.height > 1400) {
                    val cropH = (bitmap.height * 0.45f).toInt()
                    Bitmap.createBitmap(bitmap, 0, 0, bitmap.width, cropH)
                } else bitmap
                // OCR 预处理：放大 1.5x + 灰度，显著提升小号金额/文字的识别率
                val processed = preprocessForOcr(topCrop)
                tess.setImage(processed)
                text = tess.utF8Text
                // 全图 OCR 语义命中但金额缺失 → 金额区域（页面上部）数字白名单 OCR 补抓
                if (PaymentParser.parseAmount(text) == null && PaymentParser.hasPaySemantics(text)) {
                    val region = ocrAmountRegion(bitmap)
                    if (!region.isNullOrBlank()) text = "$text $region"
                }
                processed.recycle()
                if (topCrop !== bitmap) topCrop.recycle()
            }
            Log.i(TAG, "[a11y] ocr_text len=${text.length} text=${CaptureLog.summarize(text)}")
            lastOcrActivityAt = System.currentTimeMillis()
            CaptureLog.add(
                this, "accessibility",
                mapOf("ev" to "ocr_text", "pkg" to pkg, "engine" to if (ppUsed) "ppocr" else "tess", "text" to CaptureLog.summarize(text))
            )
            bitmap.recycle()
            handleText(pkg, eventTime, text, System.currentTimeMillis())
        } catch (e: Throwable) {
            Log.i(TAG, "[a11y] ocr_fail ${e.message}")
            CaptureLog.add(this, "accessibility", mapOf("ev" to "ocr_fail", "pkg" to pkg))
            bitmap.recycle()
            pendingPkg = null
        }
    }

    /** 自动返回让悬浮窗可见：BACK → 静默 OCR 验证是否已退出支付/收款页，没退则补 BACK（最多 2 次额外） */
    private fun autoBackReveal(repeat: Int) {
        val delay = if (repeat == 0) 700L else 900L
        handler.postDelayed({
            try {
                performGlobalAction(AccessibilityService.GLOBAL_ACTION_BACK)
                Log.i(TAG, "[quick] auto_back#$repeat")
                verifyBackAndRetry(repeat)
            } catch (e: Throwable) {
                Log.i(TAG, "[quick] auto_back err ${e.message?.take(50)}")
            }
        }, delay)
    }

    private fun verifyBackAndRetry(repeat: Int) {
        if (repeat >= 2) {
            Log.i(TAG, "[quick] auto_back_max_retry")
            return
        }
        ocrExecutor.execute {
            val text = ocrTopHalf()
            // 只认收款/支付完成页的严格特征，避免把主页聊天记录误判为"还在支付页"而多按 BACK
            val stillPay = text != null && (
                text.contains("确认收款") || text.contains("已被接收") || text.contains("已接收") ||
                    text.contains("收款成功") || text.contains("支付成功") || text.contains("待确认") ||
                    text.contains("已存入") || text.contains("到账") || text.contains("入账")
                )
            Log.i(TAG, "[quick] auto_back_verify still=$stillPay text=${CaptureLog.summarize(text ?: "")}")
            if (stillPay) handler.post { autoBackReveal(repeat + 1) }
        }
    }

    /** 静默截屏 + 上半屏 PP-OCR（不进 handleText，只用于 BACK 后验证页面是否已退出） */
    private fun ocrTopHalf(): String? {
        var result: String? = null
        val latch = java.util.concurrent.CountDownLatch(1)
        try {
            takeScreenshot(
                android.view.Display.DEFAULT_DISPLAY,
                ocrExecutor,
                object : TakeScreenshotCallback {
                    override fun onSuccess(s: ScreenshotResult) {
                        try {
                            val hb = s.hardwareBuffer
                            if (hb != null) {
                                val bmp = Bitmap.wrapHardwareBuffer(hb, s.colorSpace)
                                    ?.copy(Bitmap.Config.ARGB_8888, false)
                                hb.close()
                                if (bmp != null) {
                                    val src = if (bmp.height > 1400) {
                                        Bitmap.createBitmap(bmp, 0, 0, bmp.width, (bmp.height * 0.45f).toInt())
                                    } else bmp
                                    result = paddleOcr()?.recognize(src)
                                    lastOcrActivityAt = System.currentTimeMillis()
                                    if (src !== bmp) src.recycle()
                                    bmp.recycle()
                                }
                            }
                        } catch (e: Throwable) {
                            Log.i(TAG, "[quick] verify_ocr_err ${e.message?.take(50)}")
                        }
                        latch.countDown()
                    }

                    override fun onFailure(code: Int) {
                        Log.i(TAG, "[quick] verify_shot_fail code=$code")
                        latch.countDown()
                    }
                }
            )
        } catch (e: Throwable) {
            Log.i(TAG, "[quick] verify_shot_ex ${e.message?.take(50)}")
            latch.countDown()
        }
        latch.await(2000, java.util.concurrent.TimeUnit.MILLISECONDS)
        return result
    }

    /** 金额区域 OCR：裁剪页面上部（金额通常居中偏上）→ 数字白名单 + sparse 模式，专攻金额 */
    private fun ocrAmountRegion(bitmap: Bitmap): String? {
        return try {
            val tess = tess() ?: return null
            val h = bitmap.height
            val top = (h * 0.03).toInt()
            val cropH = (h * 0.42).toInt().coerceIn(1, h - top)
            val crop = Bitmap.createBitmap(bitmap, 0, top, bitmap.width, cropH)
            val scaled = preprocessForOcr(crop)
            try {
                tess.setVariable("tessedit_char_whitelist", "0123456789.,¥￥Y元")
                tess.setPageSegMode(11) // PSM_SPARSE_TEXT：散排文本，适合金额大字号
                tess.setImage(scaled)
                tess.utF8Text
            } finally {
                tess.setVariable("tessedit_char_whitelist", "")
                crop.recycle()
                scaled.recycle()
            }
        } catch (_: Throwable) {
            null
        }
    }

    /** OCR 前处理：放大 + 灰度，提升 Tesseract 识别率 */
    private fun preprocessForOcr(src: Bitmap): Bitmap {
        return try {
            val scale = 1.5f
            val w = (src.width * scale).toInt().coerceAtLeast(1)
            val h = (src.height * scale).toInt().coerceAtLeast(1)
            val scaled = Bitmap.createScaledBitmap(src, w, h, true)
            val gray = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
            val canvas = android.graphics.Canvas(gray)
            val paint = android.graphics.Paint()
            val cm = android.graphics.ColorMatrix()
            cm.setSaturation(0f)
            paint.colorFilter = android.graphics.ColorMatrixColorFilter(cm)
            canvas.drawBitmap(scaled, 0f, 0f, paint)
            scaled.recycle()
            gray
        } catch (_: Throwable) {
            src
        }
    }

    // 转账对象名缓存（v1.0.23）：转账输入页识别到"陈子达"等对象名先存下，
    // 确认页/成功页弹窗时文本里没有对象名，用缓存填备注（2 分钟内有效）
    @Volatile private var lastTransferTarget: String? = null
    @Volatile private var lastTransferAt = 0L

    private fun cacheTransferTarget(text: String, now: Long) {
        PaymentParser.transferRemark(text)?.let {
            lastTransferTarget = it
            lastTransferAt = now
            Log.i(TAG, "[a11y] transfer_target_cached=$it")
        }
    }

    /** 弹窗备注：优先取缓存（转账输入页提取），否则当前文本现提 */
    private fun remarkFor(text: String, now: Long): String {
        val cached = lastTransferTarget
        if (cached != null && now - lastTransferAt < 120_000L) return cached
        return PaymentParser.transferRemark(text) ?: ""
    }

    /** 非支付界面特征（聊天列表/朋友圈/游戏等）：命中则 OCR 长冷却，避免狂扫误判。
     *  注意 OCR 变形：微信(3) 常被识别成 微信(I)/微信(）等 */
    private fun isChatNoise(text: String): Boolean {
        val t = text.replace(" ", "")
        return t.contains("朋友圈") || t.contains("视频号") || t.contains("聊天记录") ||
            t.contains("@所有人") || t.contains("公众号") ||
            t.contains("添加我为朋友") || t.contains("发朋友圈") || t.contains("视频通话") ||
            t.contains("接听") || t.contains("扫二维码") || t.contains("支付码") && !t.contains("收付款") ||
            t.contains("同学群") || t.contains("班级群") || t.contains("动画表情") ||
            t.contains("微信（") || t.contains("微信(") || Regex("微信[（(]?[I)）]").containsMatchIn(t) ||
            t.contains("服务通知")
    }

    /** 聊天列表摘要特征：命中语义词（如"[转账]已收款"）但无金额数字——聊天记录，不是支付页 */
    private fun isChatSummary(text: String): Boolean {
        val t = text.replace(" ", "")
        if (!t.contains("转账") && !t.contains("红包") && !t.contains("收款")) return false
        // 有金额符号/字段才算真实支付页，否则是聊天摘要
        return !t.contains("金额") && !t.contains("¥") && !t.contains("￥") && !t.contains(Regex("\\d+[.,]\\d{1,2}"))
    }

    /** 聊天记录列表页特征：同一金额样式出现 ≥2 次且含"已收款/已被接收"完成词 = 多条历史转账记录。
     *  实时收款完成页（"你已收款、资金正在转入零钱通"）不被误判 */
    private fun isTransferRecordList(text: String): Boolean {
        val t = text.replace(" ", "")
        // 实时完成页优先放行
        if (t.contains("你已收款") || t.contains("资金正在转入")) return false
        val moneyCount = Regex("[￥¥]?\\d{1,7}[.,]\\d{1,2}").findAll(t).count()
        val doneInList = t.contains("已被接收") || t.contains("已收款")
        return moneyCount >= 2 && doneInList
    }

    /** 历史到账提醒：公众号"转账资金到账提醒"类消息，含历史时间特征（日期/小时前/天前）→ 不触发 */
    private fun isHistoricReminder(text: String): Boolean {
        val t = text.replace(" ", "")
        if (!t.contains("到账提醒") && !t.contains("资金到账") && !t.contains("已存入")) return false
        return t.contains(Regex("\\d{4}[-/.]\\d{1,2}")) ||
            t.contains("小时前") || t.contains("天前") || t.contains("分钟前") ||
            t.contains("转账时间") || t.contains("到账时间") || t.contains("确认收钱时间")
    }

    /** 文本解析 + 去重 + 触发（节点文本与 OCR 文本共用） */
    private fun handleText(pkg: String, eventTime: Long, text: String, now: Long) {
        CaptureLog.add(
            this, "accessibility",
            mapOf("ev" to "screen", "pkg" to pkg, "text" to CaptureLog.summarize(text))
        )
        // 任何页面（含转账输入页/确认页）识别到转账对象都缓存，弹窗时优先使用
        cacheTransferTarget(text, now)
        // 历史到账提醒拦截：微信支付公众号"转账资金到账提醒"（含转账时间/小时前等历史特征）
        // 是昨天的历史消息，在主页滑到不该触发记账；实时支付页不会有这些字段
        if (isHistoricReminder(text)) {
            lastOcrAt = now
            Log.i(TAG, "[a11y] historic_reminder skip")
            CaptureLog.add(
                this, "accessibility",
                mapOf("ev" to "historic_reminder", "pkg" to pkg)
            )
            return
        }
        // 聊天记录列表页：多条历史转账记录（"转账 ￥1.00 已被接收 / 已收款"重复出现）→ 不是实时支付
        if (isTransferRecordList(text)) {
            lastOcrAt = now
            Log.i(TAG, "[a11y] transfer_record_list skip")
            CaptureLog.add(
                this, "accessibility",
                mapOf("ev" to "transfer_record_list", "pkg" to pkg)
            )
            return
        }
        // 支付进行中（指纹/密码/确认支付页）：解除 OCR 冷却，保证支付成功页出现时能立即识别
        if (PaymentParser.isPayInProgress(text)) {
            lastOcrAt = 0
            payInProgress = true
            Log.i(TAG, "[a11y] pay_in_progress reset_ocr_cooldown")
            // 引擎可能已被空闲回收：立即后台预热，保证完成页出现时识别引擎就绪
            ocrExecutor.execute { paddleOcr() }
        }
        // 聊天列表/朋友圈等非支付界面：先于语义判断拦截（主页聊天记录含"[转账]已收款"+网速数字，
        // 语义和金额都可能命中，必须在 hasPaySemantics 前拦截，否则"主页跳"）
        if (isChatNoise(text)) {
            lastOcrAt = now
            Log.i(TAG, "[a11y] chat_noise skip")
            CaptureLog.add(
                this, "accessibility",
                mapOf("ev" to "chat_noise", "pkg" to pkg)
            )
            return
        }
        if (!PaymentParser.hasPaySemantics(text)) {
            // 无支付语义：结果多半是过渡页/垃圾文本。若占满 5 秒 OCR 冷却，
            // 支付确认页→成功页的快速切换会被吞掉（"支付没反应"的根因）。
            // 缩短冷却到 2.5 秒让下一帧能重试（确认页/指纹页由 payInProgress 单独解冷却，
            // 普通界面无需 1.5s 那么积极——降低 CPU 占用，避免手机变卡）
            // 聊天列表/朋友圈等非支付界面：长冷却（5s），避免滚动时狂扫 OCR 产生误判
            if (isChatNoise(text)) {
                lastOcrAt = now
                Log.i(TAG, "[a11y] chat_noise long_cooldown")
            } else {
                lastOcrAt = now - (OCR_COOLDOWN_MS - 2500L)
            }
            Log.i(TAG, "[a11y] no_pay_semantics shrink_cooldown")
            CaptureLog.add(
                this, "accessibility",
                mapOf("ev" to "no_pay_semantics", "pkg" to pkg, "len" to text.length)
            )
            pendingPkg = null
            return
        }
        val amount = PaymentParser.parseAmount(text) ?: run {
            Log.i(TAG, "[a11y] no_amount")
            CaptureLog.add(this, "accessibility", mapOf("ev" to "no_amount", "pkg" to pkg))
            if (isChatSummary(text)) {
                // 聊天列表摘要命中语义但无金额（"[转账]已收款"这类聊天记录）：长冷却，
                // 否则 OCR 每 800ms 狂扫主页反复触发 → "一直在跳快速记账"
                lastOcrAt = now
                Log.i(TAG, "[a11y] chat_summary long_cooldown")
            } else if (PaymentParser.hasPaySemantics(text)) {
                // 疑似支付完成页但金额被 OCR 丢：保持积极 OCR（短冷却），等下一次事件重试
                payInProgress = true
            }
            pendingPkg = null
            return
        }
        val merchant = PaymentParser.parseMerchant(text, pkg)
        val account = PaymentParser.parseAccount(text)
        val flowHint = PaymentParser.inferFlow(text) ?: "OUTFLOW"
        Log.i(TAG, "[a11y] flow_hint=$flowHint")
        if (PaymentParser.isDup(this, amount, merchant, eventTime)) {
            Log.i(TAG, "[a11y] dedup amount=$amount merchant=$merchant")
            CaptureLog.add(
                this, "accessibility",
                mapOf("ev" to "dedup", "pkg" to pkg, "amount" to amount, "merchant" to merchant)
            )
            pendingPkg = null
            return
        }
        PaymentParser.record(this, amount, merchant, eventTime)
        lastProcessAt = now
        pendingPkg = null
        payInProgress = false // 支付已完成，恢复 OCR 正常冷却
        Log.i(TAG, "[a11y] TRIGGERED amount=$amount merchant=$merchant account=$account")
        CaptureLog.add(
            this, "accessibility",
            mapOf(
                "ev" to "TRIGGERED",
                "pkg" to pkg,
                "amount" to amount,
                "merchant" to merchant,
                "account" to (account ?: "")
            )
        )

        PayCaptureBus.push(
            mapOf(
                "amountCents" to amount,
                "merchant" to merchant,
                "pkg" to pkg,
                "time" to eventTime,
                "account" to (account ?: ""),
                "flow" to flowHint,
                "remark" to (remarkFor(text, eventTime) ?: ""),
            )
        )
        // v1.0.22 记账方式三选一（SharedPreferences flutter.capture_mode，Flutter shared_preferences 同 key 互通）：
        // overlay=悬浮窗 / jump=跳转 / queue=截图队列
        // 注意：本函数可能从 OCR 后台线程调用，QuickCaptureWindow.show / startActivity 等 UI 操作必须回主线程
        val mode = getSharedPreferences("FlutterSharedPreferences", MODE_PRIVATE)
            .getString("flutter.capture_mode", "overlay") ?: "overlay"
        Log.i(TAG, "[quick] mode=$mode")
        if (mode == "queue") {
            // 截图队列：静默保存截图 + 金额信息，不弹窗不跳转；打开 App 后逐笔录入（文件操作无 UI 限制）
            saveScreenshotToQueue(amount, merchant, account, pkg, eventTime)
            return
        }
        handler.post {
            if (mode == "jump") {
                jumpToMain(amount, merchant, account, pkg, eventTime)
                return@post
            }
            // overlay（悬浮窗）：小米澎湃OS appops=allow 但 canDrawOverlays 误报 false →
            // 直接尝试 addView，失败再回退跳转
            Log.i(TAG, "[a11y] quick_window_shown amount=$amount merchant=$merchant account=$account")
            val shown = QuickCaptureWindow.show(this@MoneyKeepAccessibilityService, amount, merchant, account, remarkFor(text, eventTime), flowHint)
            if (shown) {
                // 支付宝/微信支付页是系统安全窗口，悬浮窗被压住不可见；
                // 已 TRIGGERED（即支付完成页）→ 700ms 后自动返回等效"回首页"，悬浮窗随即显示
                // 注意：不再依赖"完成"字样——微信 OCR 常把"完成"识别成"这成/成忒/确认收夭"等变体，
                // 且微信节点树为空无法二次校验；TRIGGERED 本身就只在支付完成页发生
                autoBackReveal(0)
                return@post
            }
            Log.i(TAG, "[a11y] quick_window_failed fallback_jump")
            jumpToMain(amount, merchant, account, pkg, eventTime)
        }
    }
    private fun jumpToMain(amount: Long, merchant: String, account: String?, pkg: String, eventTime: Long) {
        val intent = Intent(this, MainActivity::class.java).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
            putExtra(PayNotifyService.EXTRA_AMOUNT, amount)
            putExtra(PayNotifyService.EXTRA_MERCHANT, merchant)
            putExtra(PayNotifyService.EXTRA_PKG, pkg)
            putExtra(PayNotifyService.EXTRA_TIME, eventTime)
            putExtra(PayNotifyService.EXTRA_ACCOUNT, account ?: "")
        }
        startActivity(intent)
    }

    /** 截图队列：无障碍 takeScreenshot 保存当前支付页截图 + 信息（API 34+ TakeScreenshotCallback） */
    private fun saveScreenshotToQueue(
        amount: Long,
        merchant: String,
        account: String?,
        pkg: String,
        time: Long
    ) {
        val ctx = this
        try {
            val exec = java.util.concurrent.Executor { r -> handler.post(r) }
            takeScreenshot(
                0,
                exec,
                object : android.accessibilityservice.AccessibilityService.TakeScreenshotCallback {
                    override fun onSuccess(
                        screenshot: android.accessibilityservice.AccessibilityService.ScreenshotResult
                    ) {
                        try {
                            val hb = screenshot.getHardwareBuffer()
                            val bitmap = if (hb != null) {
                                android.graphics.Bitmap.wrapHardwareBuffer(hb, screenshot.getColorSpace())
                            } else {
                                null
                            }
                            CaptureQueue.save(ctx, bitmap, amount, merchant, account ?: "", pkg, time)
                            Log.i(TAG, "[queue] shot_ok")
                        } catch (e: Throwable) {
                            Log.i(TAG, "[queue] shot_conv err ${e.message?.take(60)}")
                            CaptureQueue.save(ctx, null, amount, merchant, account ?: "", pkg, time)
                        }
                    }

                    override fun onFailure(errorCode: Int) {
                        Log.i(TAG, "[queue] shot_fail code=$errorCode")
                        CaptureQueue.save(ctx, null, amount, merchant, account ?: "", pkg, time)
                    }
                }
            )
        } catch (e: Throwable) {
            Log.i(TAG, "[queue] screenshot err ${e.message?.take(60)}")
            CaptureQueue.save(this, null, amount, merchant, account ?: "", pkg, time)
        }
    }

    /** 从指定节点收集子树文本；节点无效/已回收返回 false */
    private fun collectFrom(node: AccessibilityNodeInfo?, sb: StringBuilder): Boolean {
        if (node == null) return false
        val usable = try {
            if (!node.isVisibleToUser) false else node.refresh() && node.text != null || node.childCount > 0
        } catch (_: Throwable) {
            false
        }
        if (!usable) return false
        val before = sb.length
        try {
            collectText(node, sb, 0)
        } catch (_: Throwable) {
            // 节点遍历异常忽略
        }
        return sb.length > before
    }

    override fun onInterrupt() {}

    /**
     * 递归收集节点文本（限制深度与总长度，防栈溢出 / 超大窗口）。
     */
    private fun collectText(node: AccessibilityNodeInfo?, sb: StringBuilder, depth: Int) {
        if (node == null || depth > 40 || sb.length >= 6000) return
        try {
            val t = node.text?.toString()
            if (!t.isNullOrEmpty()) {
                sb.append(t).append(' ')
            }
            val count = node.childCount
            for (i in 0 until count) {
                if (sb.length >= 6000) return
                collectText(node.getChild(i), sb, depth + 1)
            }
        } catch (_: Throwable) {
            // 节点被回收等异常忽略
        }
    }
}

