package com.moneykeep.moneykeep

import android.annotation.SuppressLint
import android.content.Context
import android.database.sqlite.SQLiteDatabase
import java.io.File
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.util.Log
import android.view.Gravity
import android.view.MotionEvent
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.EditText
import android.widget.HorizontalScrollView
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.Random

/**
 * 悬浮窗快速记账（v1.0.22 新增）。
 *
 * 支付自动记账默认跳转记账页会打断当前 App——本窗口改为：
 * 支付识别触发后在当前页面上方弹出悬浮窗，直接在悬浮窗里选分类/账户/备注并保存，
 * 不需要离开支付宝/微信。
 *
 * 数据直读/写 App 自己的 SQLite（与 Flutter drift 同一 moneykeep.db），
 * 只支持"支出"场景（支付自动记账即支出）：INSERT bill + 资产余额扣减，
 * 与 Flutter 层 assetDeltasOfOne(OUTFLOW) 口径一致。
 *
 * 悬浮窗显示期间，无障碍服务与通知服务跳过一切识别（见各服务 isVisible 检查）。
 */
object QuickCaptureWindow {

    private const val TAG = "MoneyKeep"

    @Volatile
    private var view: View? = null
    private var windowManager: WindowManager? = null
    private var params: WindowManager.LayoutParams? = null

    /** 悬浮窗当前是否可见（识别服务据此跳过） */
    val isVisible: Boolean get() = view != null

    // ============ 展示 / 关闭 ============

    @SuppressLint("ClickableViewAccessibility")
    fun show(
        context: Context,
        amountCents: Long,
        merchant: String,
        account: String?,
        remarkHint: String = "",
        flowHint: String = "OUTFLOW"
    ): Boolean {
        if (view != null) return true
        // 小米澎湃OS 下 canDrawOverlays 可能误报 false（appops 已 allow），直接尝试 addView，失败由调用方回退
        val wm = context.getSystemService(Context.WINDOW_SERVICE) as WindowManager
        val db = openDb(context) ?: run {
            Log.i(TAG, "[quick] db open fail")
            return false
        }
        val assets = readAssets(db).toMutableList()
        val categories = readCategories(db)
        val accounts = readAccounts(db)
        db.close()

        val density = context.resources.displayMetrics.density
        val screenW = context.resources.displayMetrics.widthPixels

        // 根容器
        val root = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            setPadding((16 * density).toInt(), (12 * density).toInt(), (16 * density).toInt(), (12 * density).toInt())
            background = GradientDrawable().apply {
                cornerRadius = 16 * density
                // 半透明白：透出底层支付页，增强"悬浮"感
                setColor(0xF2FFFFFF.toInt())
            }
            elevation = 8 * density
        }
        val titleRow = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
        }
        titleRow.addView(TextView(context).apply {
            text = "快速记账"
            setTextColor(0xFF1A1C1E.toInt())
            textSize = 15f
            typeface = Typeface.DEFAULT_BOLD
        }, LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f))
        titleRow.addView(TextView(context).apply {
            text = "✕"
            setTextColor(0xFF8A8E96.toInt())
            textSize = 18f
            setPadding((12 * density).toInt(), 0, 0, 0)
            setOnClickListener { dismiss() }
        })
        root.addView(titleRow)

        // 金额 + 商户
        val amountTv = TextView(context).apply {
            text = formatYuan(amountCents)
            setTextColor(0xFF1A1C1E.toInt())
            textSize = 30f
            typeface = Typeface.DEFAULT_BOLD
        }
        root.addView(amountTv)
        if (merchant.isNotEmpty()) {
            root.addView(TextView(context).apply {
                text = merchant
                setTextColor(0xFF5A5E66.toInt())
                textSize = 13f
            })
        }

        // ===== 收支切换（v1.0.22 新增：收入/支出都要能记，占位，内容在分类区就绪后填充） =====
        val flowRow = LinearLayout(context).apply { orientation = LinearLayout.HORIZONTAL }
        // 识别方向自动预选：支付/扣款→支出，收款/到账/转入→收入（可手动切换）
        var flow = if (flowHint == "INFLOW") "INFLOW" else "OUTFLOW"
        root.addView(flowRow)

        // ===== 账户：横向 chips =====
        root.addView(TextView(context).apply {
            text = "账户"
            setTextColor(0xFF8A8E96.toInt())
            textSize = 12f
            setPadding(0, (10 * density).toInt(), 0, (4 * density).toInt())
        })
        val accountScroll = HorizontalScrollView(context).apply {
            isHorizontalScrollBarEnabled = false
        }
        val accountRow = LinearLayout(context).apply { orientation = LinearLayout.HORIZONTAL }
        var selectedAccountId = 0L
        var selectedAccountName = ""

        fun renderAccounts(d: Float) {
            accountRow.removeAllViews()
            if (assets.isEmpty()) {
                accountRow.addView(textChip(context, "无账户（去 App 添加）", true, d) {})
                return
            }
            assets.forEachIndexed { i, a ->
                val selected = a.id == selectedAccountId
                val chip = textChip(context, a.name, if (i == 0 && selectedAccountId == 0L) true else selected, d) {
                    selectedAccountId = a.id
                    selectedAccountName = a.name
                    renderAccounts(d)
                }
                if (i == 0 && selectedAccountId == 0L) {
                    selectedAccountId = a.id
                    selectedAccountName = a.name
                }
                accountRow.addView(chip)
            }
        }
        renderAccounts(density)
        accountScroll.addView(accountRow)
        root.addView(accountScroll)

        // 识别出的账户不存在 → 提示是否新建（v1.0.22）
        val detected = account ?: ""
        val hintRow = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            setPadding(0, (8 * density).toInt(), 0, 0)
        }
        if (detected.isNotEmpty() && assets.none { a ->
                a.name.contains(detected) || detected.contains(a.name)
            }) {
            // 「新建/跳过」提示条；新建走悬浮窗内联表单（service context 不能弹系统 Dialog，
            // AlertDialog.show() 会 BadTokenException 崩溃）
            fun renderHintButtons() {
                hintRow.removeAllViews()
                hintRow.addView(TextView(context).apply {
                    text = "识别账户「$detected」不存在"
                    setTextColor(0xFF8A5A00.toInt())
                    textSize = 12f
                }, LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f))
                hintRow.addView(Button(context).apply {
                    text = "新建"
                    textSize = 12f
                    isAllCaps = false
                    setTextColor(0xFFFFFFFF.toInt())
                    background = GradientDrawable().apply {
                        cornerRadius = 6 * density
                        setColor(0xFF3B6EF5.toInt())
                    }
                    setOnClickListener {
                        // 内联展开：输入初始余额 + 确定/取消
                        hintRow.removeAllViews()
                        val input = EditText(context).apply {
                            hint = "初始余额（元），可留空"
                            inputType = android.text.InputType.TYPE_CLASS_NUMBER or
                                android.text.InputType.TYPE_NUMBER_FLAG_DECIMAL
                            textSize = 13f
                        }
                        hintRow.addView(input, LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f))
                        hintRow.addView(Button(context).apply {
                            text = "确定"
                            textSize = 12f
                            isAllCaps = false
                            setTextColor(0xFFFFFFFF.toInt())
                            background = GradientDrawable().apply {
                                cornerRadius = 6 * density
                                setColor(0xFF3B6EF5.toInt())
                            }
                            setOnClickListener {
                                val inputText = input.text?.toString()?.trim() ?: ""
                                val cents = parseYuanToCents(inputText)
                                val newId = createAsset(context, detected, cents)
                                if (newId != null) {
                                    assets.add(AssetRow(newId, detected, cents))
                                    selectedAccountId = newId
                                    selectedAccountName = detected
                                    renderAccounts(density)
                                    hintRow.removeAllViews()
                                    hintRow.addView(TextView(context).apply {
                                        text = "已新建账户「$detected」（初始 ¥${formatYuan(cents)}）"
                                        setTextColor(0xFF2E7D32.toInt())
                                        textSize = 12f
                                    })
                                    Log.i(TAG, "[quick] account_created id=$newId cents=$cents")
                                } else {
                                    hintRow.removeAllViews()
                                    hintRow.addView(TextView(context).apply {
                                        text = "新建失败，请重试"
                                        setTextColor(0xFFC62828.toInt())
                                        textSize = 12f
                                    })
                                }
                            }
                        })
                        hintRow.addView(Button(context).apply {
                            text = "取消"
                            textSize = 12f
                            isAllCaps = false
                            setTextColor(0xFF5A5E66.toInt())
                            background = GradientDrawable().apply {
                                cornerRadius = 6 * density
                                setColor(0xFFE9EBF0.toInt())
                            }
                            setOnClickListener { renderHintButtons() }
                        })
                    }
                })
                hintRow.addView(TextView(context).apply { text = "  " })
                hintRow.addView(Button(context).apply {
                    text = "跳过"
                    textSize = 12f
                    isAllCaps = false
                    setTextColor(0xFF5A5E66.toInt())
                    background = GradientDrawable().apply {
                        cornerRadius = 6 * density
                        setColor(0xFFE9EBF0.toInt())
                    }
                    setOnClickListener {
                        hintRow.removeAllViews()
                        hintRow.addView(TextView(context).apply {
                            text = "已跳过，使用默认账户"
                            setTextColor(0xFF8A8E96.toInt())
                            textSize = 12f
                        })
                    }
                })
            }
            renderHintButtons()
        }
        root.addView(hintRow)

        // ===== 分类：一级横排 + 二级网格 =====
        root.addView(TextView(context).apply {
            text = "分类"
            setTextColor(0xFF8A8E96.toInt())
            textSize = 12f
            setPadding(0, (10 * density).toInt(), 0, (4 * density).toInt())
        })
        var roots = categories.filter { it.parentId == null && it.flow == "OUTFLOW" }
        var subs = categories.filter { it.parentId != null && it.flow == "OUTFLOW" }
        fun reloadCats() {
            roots = categories.filter { it.parentId == null && it.flow == flow }
            subs = categories.filter { it.parentId != null && it.flow == flow }
        }
        val rootScroll = HorizontalScrollView(context).apply { isHorizontalScrollBarEnabled = false }
        val rootRow = LinearLayout(context).apply { orientation = LinearLayout.HORIZONTAL }
        val subRow = LinearLayout(context).apply { orientation = LinearLayout.HORIZONTAL }
        val subScroll = HorizontalScrollView(context).apply { isHorizontalScrollBarEnabled = false }
        var selectedCategoryId = 0L

        fun renderChipStates(row: LinearLayout, d: Float) {
            for (k in 0 until row.childCount) {
                val v = row.getChildAt(k) as TextView
                val selected = v.tag != null && (v.tag as Long) == selectedCategoryId
                v.background = chipBg(selected, d)
                v.setTextColor(if (selected) 0xFFFFFFFF.toInt() else 0xFF3A3C40.toInt())
            }
        }
        fun renderSubs(parentId: Long?) {
            subRow.removeAllViews()
            val list = if (parentId == null) subs else subs.filter { it.parentId == parentId }
            if (list.isEmpty()) {
                subRow.addView(textChip(context, "（无子分类）", true, density) {}); return
            }
            list.forEachIndexed { i, c ->
                val chip = textChip(context, c.name, i == 0, density) {
                    selectedCategoryId = c.id
                    renderChipStates(subRow, density)
                }
                chip.tag = c.id
                if (i == 0) selectedCategoryId = c.id
                subRow.addView(chip)
            }
        }
        fun renderRoots() {
            rootRow.removeAllViews()
            roots.forEachIndexed { i, c ->
                val chip = textChip(context, c.name, i == 0, density) {
                    renderSubs(c.id)
                    renderChipStates(subRow, density)
                    renderChipStates(rootRow, density)
                }
                chip.tag = c.id
                if (i == 0) renderSubs(c.id)
                rootRow.addView(chip)
            }
        }
        renderRoots()
        // 收支切换内容（此时 roots/subs/renderRoots/renderSubs 均已就绪）
        fun renderFlow() {
            flowRow.removeAllViews()
            flowRow.addView(textChip(context, "支出", flow == "OUTFLOW", density) {
                flow = "OUTFLOW"
                selectedCategoryId = 0L
                renderFlow()
                reloadCats()
                renderRoots()
                renderSubs(roots.firstOrNull()?.id)
            })
            flowRow.addView(TextView(context).apply { text = "  " })
            flowRow.addView(textChip(context, "收入", flow == "INFLOW", density) {
                flow = "INFLOW"
                selectedCategoryId = 0L
                renderFlow()
                reloadCats()
                renderRoots()
                renderSubs(roots.firstOrNull()?.id)
            })
        }
        renderFlow()
        rootScroll.addView(rootRow)
        subScroll.addView(subRow)
        root.addView(rootScroll)
        root.addView(subScroll)

        // ===== 备注（识别到"向XX转账"等自动预填） =====
        val remarkEt = EditText(context).apply {
            if (remarkHint.isNotEmpty()) setText(remarkHint)
            else hint = "备注（可选）"
            textSize = 14f
            setTextColor(0xFF1A1C1E.toInt())
            setHintTextColor(0xFFB0B4BC.toInt())
            background = GradientDrawable().apply {
                cornerRadius = 10 * density
                setColor(0xFFFFFFFF.toInt())
            }
            setPadding((12 * density).toInt(), (8 * density).toInt(), (12 * density).toInt(), (8 * density).toInt())
        }
        val remarkLp = LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.MATCH_PARENT,
            LinearLayout.LayoutParams.WRAP_CONTENT
        ).apply { topMargin = (10 * density).toInt() }
        root.addView(remarkEt, remarkLp)

        // ===== 保存 / 取消 =====
        val btnRow = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
        }
        val cancelBtn = Button(context).apply {
            text = "取消"
            setTextColor(0xFF5A5E66.toInt())
            textSize = 14f
            background = chipBg(false, density)
            setOnClickListener { dismiss() }
        }
        val saveBtn = Button(context).apply {
            text = "保存"
            setTextColor(0xFFFFFFFF.toInt())
            textSize = 14f
            typeface = Typeface.DEFAULT_BOLD
            background = GradientDrawable().apply {
                cornerRadius = 10 * density
                setColor(0xFF3B6EF5.toInt())
            }
        }
        saveBtn.setOnClickListener {
            val remark = remarkEt.text?.toString()?.trim() ?: ""
            val ok = saveBill(context, amountCents, merchant, selectedAccountId, selectedAccountName, selectedCategoryId, remark, flow)
            Log.i(TAG, "[quick] save flow=$flow ok=$ok")
            CaptureLog.add(context, "quick", mapOf(
                "ev" to if (ok) "saved" else "save_fail",
                "amount" to amountCents, "merchant" to merchant,
                "account" to selectedAccountName, "categoryId" to selectedCategoryId
            ))
            dismiss()
        }
        val btnLp = LinearLayout.LayoutParams(
            0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f
        ).apply { topMargin = (12 * density).toInt() }
        btnRow.addView(cancelBtn, btnLp)
        btnRow.addView(TextView(context).apply { text = "  " }, LinearLayout.LayoutParams.WRAP_CONTENT, LinearLayout.LayoutParams.WRAP_CONTENT)
        btnRow.addView(saveBtn, btnLp)
        root.addView(btnRow)

        // 包一层 ScrollView（小屏/键盘场景）
        val scroll = ScrollView(context).apply { isVerticalScrollBarEnabled = false }
        scroll.addView(root)
        val innerW = (screenW * 0.92f).toInt()

        val lp = WindowManager.LayoutParams(
            innerW,
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT
        ).apply {
            gravity = Gravity.TOP or Gravity.CENTER_HORIZONTAL
            y = (80 * density).toInt()
        }

        // 顶部拖动手柄
        titleRow.setOnTouchListener(object : View.OnTouchListener {
            private var downY = 0
            private var startY = 0
            override fun onTouch(v: View?, event: MotionEvent): Boolean {
                when (event.actionMasked) {
                    MotionEvent.ACTION_DOWN -> {
                        downY = event.rawY.toInt(); startY = lp.y
                        v?.performClick()
                    }
                    MotionEvent.ACTION_MOVE -> lp.y = startY + (event.rawY.toInt() - downY)
                }
                return true
            }
        })

        try {
            wm.addView(scroll, lp)
            view = scroll
            windowManager = wm
            params = lp
            Log.i(TAG, "[quick] shown amount=$amountCents merchant=$merchant account=$account")
            // 入场动画：淡入 + 轻微放大回弹，明确"弹窗"感
            scroll.alpha = 0f
            scroll.scaleX = 0.9f
            scroll.scaleY = 0.9f
            scroll.animate()
                .alpha(1f)
                .scaleX(1f)
                .scaleY(1f)
                .setDuration(200)
                .setInterpolator(android.view.animation.OvershootInterpolator(0.6f))
                .start()
            // 自动预填推荐分类（pay_rules：user→static→learned）
            val rec = recommendCategory(context, merchant)
            if (rec != null) {
                Handler(Looper.getMainLooper()).post {
                    try {
                        val rootCat = subs.firstOrNull { it.id == rec }?.parentId
                        selectedCategoryId = rec
                        if (rootCat != null) {
                            val ri = roots.indexOfFirst { it.id == rootCat }
                            if (ri >= 0 && ri < rootRow.childCount) {
                                renderSubs(rootCat)
                                renderChipStates(subRow, density)
                                renderChipStates(rootRow, density)
                            }
                        } else {
                            renderChipStates(subRow, density)
                        }
                    } catch (_: Throwable) {}
                }
            }
        } catch (e: Throwable) {
            Log.i(TAG, "[quick] show fail ${e.message}")
            view = null
            windowManager = null
            params = null
            return false
        }
        return true
    }

    fun dismiss() {
        try {
            view?.let { windowManager?.removeView(it) }
        } catch (_: Throwable) {}
        view = null
        windowManager = null
        params = null
    }

    // ============ SQLite 直读写 ============

    private fun openDb(context: Context): SQLiteDatabase? {
        // 首选：Flutter 侧写入的真实数据库目录（SharedPreferences，drift 落库位置）
        try {
            val sp = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            val dir = sp.getString("flutter.mk_db_dir", null)
            if (dir != null) {
                val f = File(dir, "moneykeep.db")
                val db = SQLiteDatabase.openDatabase(f.absolutePath, null, SQLiteDatabase.OPEN_READWRITE)
                if (db != null) {
                    Log.i(TAG, "[quick] db opened (sp) ${f.absolutePath}")
                    return db
                }
            }
        } catch (e: Throwable) {
            Log.i(TAG, "[quick] db sp try -> ${e.message?.take(60)}")
        }
        // 诊断：getDir 在小米 ROM 上的真实返回（疑有 app_ 前缀坑）
        try {
            val a = context.getDir("app_flutter", Context.MODE_PRIVATE)
            Log.i(TAG, "[quick] diag getDir(app_flutter)=${a.absolutePath} exists=${a.exists()} canWrite=${a.canWrite()}")
            val b = context.getDir("app_app_flutter", Context.MODE_PRIVATE)
            Log.i(TAG, "[quick] diag getDir(app_app_flutter)=${b.absolutePath} exists=${b.exists()} canWrite=${b.canWrite()}")
            val fs = context.filesDir
            Log.i(TAG, "[quick] diag filesDir=${fs.absolutePath} exists=${fs.exists()}")
        } catch (e: Throwable) {
            Log.i(TAG, "[quick] diag err ${e.message?.take(60)}")
        }
        // 兜底：多路径候选
        val candidates = mutableListOf<File>()
        candidates.add(File(context.getDir("app_flutter", Context.MODE_PRIVATE), "moneykeep.db"))
        candidates.add(File(context.getDir("app_app_flutter", Context.MODE_PRIVATE), "moneykeep.db"))
        candidates.add(File(context.filesDir, "moneykeep.db"))
        candidates.add(File(context.getDir("databases", Context.MODE_PRIVATE), "moneykeep.db"))
        for (f in candidates) {
            try {
                val db = SQLiteDatabase.openDatabase(f.absolutePath, null, SQLiteDatabase.OPEN_READWRITE)
                if (db != null) {
                    Log.i(TAG, "[quick] db opened ${f.absolutePath}")
                    return db
                }
            } catch (e: Throwable) {
                Log.i(TAG, "[quick] db try ${f.absolutePath} -> ${e.message?.take(60)}")
            }
        }
        Log.i(TAG, "[quick] db open fail (all ${candidates.size} paths)")
        return null
    }

    private fun readAssets(db: SQLiteDatabase): List<AssetRow> {
        val out = mutableListOf<AssetRow>()
        try {
            db.rawQuery(
                "SELECT id, name, balance_cents FROM assets WHERE status='ACTIVE' ORDER BY sort ASC, id ASC",
                null
            ).use { c ->
                while (c.moveToNext()) {
                    out.add(AssetRow(c.getLong(0), c.getString(1), c.getLong(2)))
                }
            }
        } catch (_: Throwable) {}
        return out
    }

    private fun readAccounts(db: SQLiteDatabase): List<Long> {
        val out = mutableListOf<Long>()
        try {
            db.rawQuery("SELECT id FROM account_books WHERE status='ACTIVE' ORDER BY is_default DESC, id ASC LIMIT 1", null).use { c ->
                if (c.moveToFirst()) out.add(c.getLong(0))
            }
        } catch (_: Throwable) {}
        return out
    }

    private fun readCategories(db: SQLiteDatabase): List<CategoryRow> {
        val out = mutableListOf<CategoryRow>()
        try {
            db.rawQuery(
                "SELECT id, name, parent_id, money_flow FROM categories ORDER BY sort ASC, id ASC",
                null
            ).use { c ->
                while (c.moveToNext()) {
                    val pid = if (c.isNull(2)) null else c.getLong(2)
                    out.add(CategoryRow(c.getLong(0), c.getString(1), pid, c.getString(3)))
                }
            }
        } catch (_: Throwable) {}
        return out
    }

    /** 保存账单：flow 决定 money_flow 与资产增减（支出=减，收入=加） */
    private fun saveBill(
        context: Context,
        amountCents: Long,
        merchant: String,
        accountId: Long,
        accountName: String,
        categoryId: Long,
        remark: String,
        flow: String
    ): Boolean {
        return try {
            val db = openDb(context) ?: return false
            db.beginTransaction()
            try {
                val bookId = defaultBookId(db)
                val code = "bill_${System.currentTimeMillis()}_${Random().nextInt(0xFFFFFF).toString(16).padStart(6, '0')}"
                val now = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss.SSS", Locale.US).format(Date())
                val finalRemark = if (remark.isNotEmpty()) remark else merchant
                db.execSQL(
                    """INSERT INTO bills
                       (code, book_id, category_id, money_cents, money_flow, bill_date, remark,
                        asset_id, source, is_include_bill, is_include_budget, reimbursement_status,
                        deleted, created_at, updated_at)
                       VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'auto', 1, 1, 0, 0, ?, ?)""",
                    arrayOf(code, bookId.toString(), categoryId.toString(), amountCents.toString(), flow, now, finalRemark, accountId.toString(), now, now)
                )
                if (accountId > 0) {
                    if (flow == "INFLOW") {
                        db.execSQL(
                            "UPDATE assets SET balance_cents = balance_cents + ? WHERE id = ?",
                            arrayOf(amountCents.toString(), accountId.toString())
                        )
                    } else {
                        db.execSQL(
                            "UPDATE assets SET balance_cents = balance_cents - ? WHERE id = ?",
                            arrayOf(amountCents.toString(), accountId.toString())
                        )
                    }
                }
                // 习惯学习：商户 → 分类命中 +1（upsert）
                if (merchant.isNotEmpty() && categoryId > 0) {
                    bumpLearned(db, merchant, categoryId)
                }
                db.setTransactionSuccessful()
                true
            } finally {
                db.endTransaction()
                db.close()
            }
        } catch (e: Throwable) {
            Log.i(TAG, "[quick] save err ${e.message}")
            false
        }
    }

    /** 新建账户（识别账户不存在时用户选择新建）：INSERT assets，返回新 id */
    private fun createAsset(context: Context, name: String, balanceCents: Long): Long? {
        return try {
            val db = openDb(context) ?: return null
            val code = "asset_${System.currentTimeMillis()}_${Random().nextInt(0xFFFFFF).toString(16).padStart(6, '0')}"
            val bookId = defaultBookId(db)
            // 注意：assets 表无 created_at/updated_at 列（drift 定义），不能插入
            db.execSQL(
                """INSERT INTO assets
                   (code, book_id, name, asset_type, balance_cents, credit_cents, currency,
                    is_liability, reckon_in, sort, status)
                   VALUES (?, ?, ?, 'debit_card', ?, 0, 'RMB', 0, 1, 0, 'ACTIVE')""",
                arrayOf(code, bookId.toString(), name, balanceCents.toString())
            )
            db.rawQuery("SELECT last_insert_rowid()", null).use { c ->
                if (c.moveToFirst()) c.getLong(0) else null
            }.also { db.close() }
        } catch (e: Throwable) {
            Log.i(TAG, "[quick] create asset err ${e.message}")
            null
        }
    }

    /** "12.5" / "12" → 分；空/非法 → 0 */
    private fun parseYuanToCents(text: String): Long {
        val t = text.trim()
        if (t.isEmpty()) return 0L
        return try {
            val v = java.math.BigDecimal(t).setScale(2, java.math.RoundingMode.HALF_UP)
            v.movePointRight(2).longValueExact()
        } catch (_: Throwable) {
            0L
        }
    }

    private fun defaultBookId(db: SQLiteDatabase): Long {
        try {
            db.rawQuery("SELECT id FROM account_books WHERE status='ACTIVE' ORDER BY is_default DESC, id ASC LIMIT 1", null).use { c ->
                if (c.moveToFirst()) return c.getLong(0)
            }
        } catch (_: Throwable) {}
        return 1L
    }

    private fun bumpLearned(db: SQLiteDatabase, merchant: String, categoryId: Long) {
        try {
            val kw = normalizeKeyword(merchant)
            if (kw.isEmpty()) return
            db.rawQuery(
                "SELECT id, hit_count FROM pay_rules WHERE keyword=? AND source='learned' AND category_id=?",
                arrayOf(kw, categoryId.toString())
            ).use { c ->
                if (c.moveToFirst()) {
                    db.execSQL(
                        "UPDATE pay_rules SET hit_count=?, updated_at=? WHERE id=?",
                        arrayOf((c.getLong(1) + 1).toString(), SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss.SSS", Locale.US).format(Date()), c.getLong(0).toString())
                    )
                } else {
                    val now = SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss.SSS", Locale.US).format(Date())
                    db.execSQL(
                        "INSERT INTO pay_rules (book_id, keyword, category_id, source, hit_count, enabled, created_at, updated_at) VALUES (?, ?, ?, 'learned', 1, 1, ?, ?)",
                        arrayOf(defaultBookId(db).toString(), kw, categoryId.toString(), now, now)
                    )
                }
            }
        } catch (_: Throwable) {}
    }

    /** 商户 → 推荐分类：user → static → learned（最高频），与 Flutter recommendCategoryId 同逻辑 */
    private fun recommendCategory(context: Context, merchant: String): Long? {
        if (merchant.isEmpty()) return null
        return try {
            val db = openDb(context) ?: return null
            val kw = normalizeKeyword(merchant)
            val order = listOf("user", "static", "learned")
            var result: Long? = null
            db.beginTransaction()
            try {
                for (src in order) {
                    db.rawQuery(
                        "SELECT category_id, hit_count FROM pay_rules WHERE source=? AND enabled=1 ORDER BY length(keyword) DESC, hit_count DESC LIMIT 1",
                        arrayOf(src)
                    ).use { c ->
                        // 粗匹配：包含关系的规则按长度优先，这里简单取第一个
                        if (c.moveToFirst()) { result = c.getLong(0); break }
                    }
                }
                db.setTransactionSuccessful()
            } finally {
                db.endTransaction()
                db.close()
            }
            // 上面按 source 取的没做 kw 过滤，这里做精确过滤
            filterByKeyword(context, kw) ?: result
        } catch (_: Throwable) {
            null
        }
    }

    private fun filterByKeyword(context: Context, kw: String): Long? {
        return try {
            val db = openDb(context) ?: return null
            val out = mutableListOf<Pair<Long, Long>>()
            db.rawQuery(
                "SELECT keyword, category_id, hit_count FROM pay_rules WHERE enabled=1 ORDER BY length(keyword) DESC, hit_count DESC",
                null
            ).use { c ->
                while (c.moveToNext()) {
                    val ruleKw = c.getString(0)
                    if (kw.contains(ruleKw)) out.add(c.getLong(1) to c.getLong(2))
                }
            }
            db.close()
            // source 优先级 user > static > learned 简化：第一条
            out.firstOrNull()?.first
        } catch (_: Throwable) {
            null
        }
    }

    private fun normalizeKeyword(s: String): String =
        s.lowercase(Locale.US)
            .replace(Regex("[\\s\\-_·,，。:：()（）\\[\\]【】\"'/\\\\*#@!！?？]"), "")
            .trim()

    private fun formatYuan(cents: Long): String {
        val yuan = cents / 100
        val rem = cents % 100
        return if (rem == 0L) "¥$yuan" else "¥$yuan.${(rem + 100).toString().substring(1)}"
    }

    // ============ UI 小工具 ============

    private fun chipBg(selected: Boolean, density: Float): GradientDrawable =
        GradientDrawable().apply {
            cornerRadius = 8 * density
            setColor(if (selected) 0xFF3B6EF5.toInt() else 0xFFE9EBF0.toInt())
        }

    private fun textChip(
        context: Context,
        text: String,
        selected: Boolean,
        density: Float,
        onClick: () -> Unit
    ): TextView = TextView(context).apply {
        this.text = text
        textSize = 13f
        isAllCaps = false
        setTextColor(if (selected) 0xFFFFFFFF.toInt() else 0xFF3A3C40.toInt())
        background = chipBg(selected, density)
        setPadding((12 * density).toInt(), (6 * density).toInt(), (12 * density).toInt(), (6 * density).toInt())
        setOnClickListener { onClick() }
    }

    data class AssetRow(val id: Long, val name: String, val balanceCents: Long)
    data class CategoryRow(val id: Long, val name: String, val parentId: Long?, val flow: String)
}
