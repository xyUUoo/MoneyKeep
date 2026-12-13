package com.moneykeep.moneykeep

import android.content.Context
import java.math.BigDecimal
import java.math.RoundingMode
import java.util.regex.Pattern

/**
 * 支付文本解析与去重（M5-8 无障碍辅助通道）。
 *
 * 通知监听通道（PayNotifyService）与无障碍通道（MoneyKeepAccessibilityService）
 * 共用同一套：包名过滤 / 金额商户解析 / 6 秒去重，保证双通道互不重复触发。
 */
object PaymentParser {

    /** 需要识别的支付类 App 包名（进程白名单：只识别真正的支付进程，避免误触发） */
    val PAY_PKGS = setOf(
        "com.eg.android.AlipayGphone", // 支付宝
        "com.tencent.mm", // 微信
        // 注意：不要加电商/泛支付 App（美团/淘宝/京东/抖音等）——
        // 它们任意页面都含"支付/付款/到账"字样+金额，无障碍通道在前台会误触发
    )

    /** 短信/银行通知白名单（仅通知监听通道识别：银行短信到账/消费通知 → 自动记账）。
     *  不参与无障碍通道（避免短信 App 前台触发 OCR 空扫）。 */
    val SMS_PKGS = setOf(
        "com.android.mms", // 小米/原生短信
        "com.google.android.apps.messaging", // Google 信息
        "com.android.message", // 部分国产 ROM
        // 常见银行 App（通知文本规范，解析率高）
        "com.icbc", // 中国工商银行
        "com.cmbchina.ccd.pluto.cmbActivity", // 招商银行
        "com.chinamworld.main", // 中国农业银行
        "com.ccb.life", // 中国建设银行
        "com.unionpay", // 云闪付
    )

    /** 银行卡短信特征判定：必须同时含"卡/人民币/尾号"特征 + 收支动作词，避免验证码等普通短信误触发 */
    fun smsHasPay(text: String): Boolean {
        val hasBank = text.contains("人民币") || text.contains("尾号") ||
            text.contains("储蓄卡") || text.contains("信用卡") ||
            text.contains("银行卡") || text.contains("账户") || text.contains("卡")
        val hasAction = text.contains("消费") || text.contains("支出") || text.contains("支付") ||
            text.contains("扣款") || text.contains("入账") || text.contains("到账") ||
            text.contains("收入") || text.contains("转入") || text.contains("收款") ||
            text.contains("存入") || text.contains("转出") || text.contains("转账") ||
            text.contains("退款") || text.contains("取现") || text.contains("还款")
        return hasBank && hasAction
    }

    /** 银行卡短信收支方向：入账/到账/收入/转入/收到/转来/存入/退款 = 收入，其余（消费/支出/支付/扣款/转出/还款）= 支出 */
    fun smsFlow(text: String): String {
        val inflow = listOf(
            "入账", "到账", "收入", "转入", "收到", "转来", "汇入",
            "收款", "存入", "进账", "退款", "工资", "转入", "入金"
        )
        return if (inflow.any { text.contains(it) }) "INFLOW" else "OUTFLOW"
    }

    /** 银行卡短信账户：优先"尾号XXXX"，其次卡类型（储蓄卡/信用卡） */
    fun parseSmsAccount(text: String): String? {
        val tail = Regex("尾号\\s*(\\d{4})").find(text)
        if (tail != null) return "尾号${tail.groupValues[1]}"
        if (text.contains("信用卡")) return "信用卡"
        if (text.contains("储蓄卡")) return "储蓄卡"
        return null
    }

    /** 银行卡短信商户：括号内商户名（"支出(消费支付宝-饮品折扣京东自营专区)26.90元"→"饮品折扣京东自营专区"）；
     *  收入短信优先"对方户名：XX"。提取失败返回空串。 */
    fun parseSmsMerchant(text: String): String {
        // 收入场景：对方户名
        val payee = Regex("对方户名[:：]\\s*([^，,]{2,20})").find(text)?.groupValues?.get(1)
        if (payee != null) return payee.trim()
        // 消费/支出场景：括号内商户
        val bracket = Regex("\\(([^)]{2,50})\\)").findAll(text).lastOrNull()?.groupValues?.get(1) ?: return ""
        val cleaned = bracket
            .replace(Regex("^(消费|支出|转账|收入|退款|缴费|理财|金融付款|手机银行|网上银行|ATM|工商银行)"), "")
            .replace(Regex("^(支付宝|财付通|网银在线|抖音支付|网易支付|微信支付)[-\\-]?"), "")
            .trim()
        return if (cleaned.length in 2..40) cleaned else ""
    }

    private val SYMBOL_AMOUNT = Pattern.compile("(?:¥|￥|Y)\\s*(\\d+(?:[.,]\\d{1,2})?)")
    // 带字段标签的金额优先（"转账金额 2000.00元"这类明细字段最可靠）：
    // OCR 摘要里"向你转账2000元"常被识别成"转账20元"，但明细"转账金额 2000.00元"一般正确
    private val LABELED_AMOUNT = Pattern.compile(
        "(?:转账金额|付款金额|收款金额|消费金额|实付金额|支付金额|金额)\\s*[:：]?\\s*(?:¥|￥)?\\s*(\\d+(?:[.,]\\d{1,2})?)"
    )
    private val YUAN_AMOUNT = Pattern.compile("(\\d+(?:[.,]\\d{1,2})?)\\s*元")
    private val RMB_AMOUNT = Pattern.compile("人民币\\s*(\\d+(?:[.,]\\d{1,2})?)")
    // 裸小数（OCR 常把 ¥ 符号识别丢）：支付完成页其余文本几乎不含"数字.两位小数"
    private val BARE_DECIMAL = Pattern.compile("(?<![\\d.])(\\d{1,7}[.,]\\d{2})(?![\\d.])")

    /** 商户名前缀型提示词（"向/给"等后面跟商户名） */
    private val MERCHANT_PREFIX_HINTS = listOf("向", "给", "支付给", "收款方", "对方")
    /** 商户名后缀型提示词（"XX商户/XX商家"，商户名在词前） */
    private val MERCHANT_SUFFIX_HINTS = listOf("商户", "商家")

    /** 支付进行中关键词（指纹/密码/确认支付等中间页）：
     *  命中说明支付流程正在进行，应解除 OCR 冷却，保证支付成功页能立即识别
     *  注意 OCR 容错：微信 OCR 常把"密码"识别成"窜码"，"使用密码"需单独收录 */
    private val PAY_PROGRESS_WORDS = listOf(
        "验证指纹", "请验证指纹", "请输入指纹", "指纹支付",
        "输入支付密码", "请输入支付密码", "支付密码", "使用密码", "输入密码",
        "确认支付", "确认付款", "立即支付", "安全验证",
        "确认收款", "待确认", "等待对方确认", "待你收款", "待收款", "请收款", "特你收款", // 转账/收款确认页：标记进行中，完成页短冷却立即识别（特=待 OCR 变形）
        "窜码" // OCR 把"密码"识别成"窜码"的常见变形
    )

    fun isPayInProgress(text: String): Boolean =
        PAY_PROGRESS_WORDS.any { text.contains(it) }

    /** 支付语义关键词：必须是"支付成功/完成/到账"类才可能是支付完成文案；
     *  避免把"收付款按钮/付款方式/订单里带支付字样"误当触发。
     *  注意 OCR 容错：微信 OCR 常把"成功"识别成"成也"、"完成"识别成"这成"，
     *  因此弱词用"成"兜底（配合支付上下文 + 金额双条件）。 */
    fun hasPaySemantics(text: String): Boolean {
        // 中间确认页（收款/付款尚未真正完成）：不触发，只标记进行中，等完成页
        // 例：收款确认页"待你收款 ¥1.00"（截图实样）、转账确认页"待XX确认收款"、指纹/密码确认页
        val pending = listOf(
            "确认收款", "待收款", "待你收款", "请收款", "请确认收款", "等待确认", "待确认",
            "未确认，将退还", "未确认将退还", "1天内未确认",
            "确认支付", "确认付款", "立即支付", "等待对方确认"
        )
        if (pending.any { text.contains(it) }) return false
        // OCR 变形兜底：微信常把"待你收款"识别成"特你收款"（待→特）
        // 凡"待/特"+"收款/确认"结构一律视为未完成，不算触发
        if ((text.contains("待") || text.contains("特")) && (text.contains("收款") || text.contains("确认"))) {
            return false
        }
        // 强成功词：直接判定为支付完成/到账
        val strong = listOf(
            "支付成功", "付款成功", "支付完成", "支付已完成", "交易成功",
            "收款成功", "已收款", "到账", "扣款成功", "支付结果", "转账成功",
            "已接收", "已被接收", "已存入", // 微信收款完成：转账已被接收/已存入零钱通
            // OCR 变形容错（Tesseract/PP-OCR 常见：已→巴、成功→成/成也/这成）
            "巴收款", "收款成", "支付成", "付款成", "转账成"
        )
        if (strong.any { text.contains(it) }) return true
        // 弱词：需同时出现支付上下文（"支付成也/这成"等 OCR 变形靠"成"兜底）
        val payCtx = text.contains("支付") || text.contains("付款") ||
            text.contains("收款") || text.contains("转账")
        val done = text.contains("完成") || text.contains("已收") || text.contains("成") ||
            text.contains("转入") // "资金正在转入XX"=收款场景
        return payCtx && done
    }

    /** 收支方向推断（v1.0.23：悬浮窗按识别结果自动选收入/支出，不再默认支出）。
     *  返回 "INFLOW" / "OUTFLOW" / null（不确定→调用方用默认）。 */
    fun inferFlow(text: String): String? {
        if (text.isBlank()) return null
        // 收入强词：收款/到账/收到/转入——微信收款码收款、转账收款、退款到账等
        val inflowStrong = listOf(
            "收款成功", "收款到账", "已收款", "到账", "你已收到", "已收到",
            "收入", "转入", "进账", "红包已存入", "退款到账", "已接收", "已被接收", "已存入"
        )
        if (inflowStrong.any { text.contains(it) }) return "INFLOW"
        // 支出强词：支付/扣款/消费
        val outflowStrong = listOf(
            "支付成功", "付款成功", "支付完成", "支付已完成", "扣款成功", "消费", "支出"
        )
        if (outflowStrong.any { text.contains(it) }) return "OUTFLOW"
        // 转账两可："XX向你转账"=收入；"你向XX转账"=支出
        if (text.contains("转账")) {
            return if (text.contains("向你") || text.contains("转给我") || text.contains("转入")) "INFLOW" else "OUTFLOW"
        }
        return null
    }

    /** 从文本解析金额（分），失败返回 null */
    fun parseAmount(text: String): Long? {
        for (p in listOf(LABELED_AMOUNT, SYMBOL_AMOUNT, RMB_AMOUNT, YUAN_AMOUNT, BARE_DECIMAL)) {
            val m = p.matcher(text)
            while (m.find()) {
                // 排除非金额数字：网速"6.89 KB/s"、百分比"0.91%"、折扣"8.8折"、时间"9.38分"等
                val start = m.start()
                val after = text.substring(m.end(), minOf(text.length, m.end() + 6))
                val before = text.substring(maxOf(0, start - 3), start)
                if (Regex("(?i)(/s|kb|mb|gb|k/s|m/s|b/s|%|％|折|:|：|分|秒|月|日|年|号)").find(after) != null ||
                    Regex("(?i)(kb|mb|gb|速率|网速)").find(before) != null
                ) {
                    // 该匹配是噪声：从匹配末尾继续找下一个金额
                    m.region(m.end(), text.length)
                    continue
                }
                val cents = toCents(m.group(1)) ?: break
                // 金额过大视为误匹配
                if (cents > 0 && cents < 100_000_000L) return cents
                break
            }
        }
        return null
    }

    fun toCents(raw: String): Long? {
        val clean = raw.replace(",", "").replace("，", "")
        val v = BigDecimal(clean).setScale(2, RoundingMode.HALF_UP)
        return v.movePointRight(2).longValueExact()
    }

    /** 去掉金额符号、数字、标点后的"纯汉字商户名" */
    private fun cleanMerchant(s: String): String =
        s.replace(Regex("[¥￥元角分。，,.、;；0-9\\s]+"), "").trim()

    /** 从文本提取商户名（尽力而为）：
     *  - 前缀提示词（向/给/支付给/收款方/对方）：取词后文本
     *  - 后缀提示词（XX商户/XX商家）：取词前文本
     *  - 过滤"付款方式/支付方式"等非商户片段 */
    fun parseMerchant(text: String, pkg: String): String {
        for (kw in MERCHANT_PREFIX_HINTS) {
            val idx = text.indexOf(kw)
            if (idx < 0) continue
            val start = idx + kw.length
            if (start >= text.length) continue
            val seg = text.substring(start, minOf(start + 16, text.length))
                .trim()
                .removePrefix(":").removePrefix("：").trim()
            val clean = cleanMerchant(seg)
            if (clean.isNotEmpty() && clean.length <= 12) return clean
        }
        for (kw in MERCHANT_SUFFIX_HINTS) {
            val idx = text.indexOf(kw)
            if (idx < 0) continue
            val end = idx
            val start = maxOf(0, end - 16)
            val seg = text.substring(start, end).trim()
            val clean = cleanMerchant(seg)
            if (clean.isNotEmpty() && clean.length <= 12) return clean
        }
        return defaultMerchant(pkg)
    }

    /** 从文本提取账户（付款方式/支付方式/银行卡/入账钱包），失败返回 null */
    fun parseAccount(text: String): String? {
        val patterns = listOf(
            // "付款方式：工商银行储蓄卡(7215)" / "支付方式 零钱" / "扣款账户：招商银行"
            Pattern.compile("(?:付款方式|支付方式|付款账户|付款银行卡|扣款账户|账户)[：:\\s]*([^\\s，,。；;()（）]{2,14})"),
            // "使用工商银行储蓄卡付款" / "已用零钱支付"
            Pattern.compile("(?:使用|已用)([^\\s，,。；;()（）]{2,12})(?:付款|支付)"),
            // 入账钱包："已存入零钱通" / "资金转入零钱" / "到账 余额" → 零钱/零钱通/余额
            Pattern.compile("(?:转入|存入|到账|已存入|已转入|入账到)\\s*(零钱通|零钱|余额宝|余额)"),
            // 裸账户：OCR 常把"付款方式"标签识别丢，只剩"工商银行储蓄卡(7215)"
            Pattern.compile("([\\u4e00-\\u9fa5]{2,10}(?:银行|储蓄卡|信用卡|花呗|白条))"),
            // 纯钱包词兜底：收款转入"零钱"时整页文本只有"资金转入零钱"
            Pattern.compile("(零钱通|零钱|余额宝|余额)"),
        )
        for (p in patterns) {
            val m = p.matcher(text)
            if (m.find()) {
                var acct = m.group(1).trim()
                // 去掉尾随卡号等数字尾巴（"工商银行储蓄卡(7215)" → "工商银行储蓄卡"）
                acct = acct.replace(Regex("[(（]\\d+[)）]\\s*$"), "").trim()
                if (acct.isNotEmpty() && acct.length <= 12 && !acct.contains("添加")) return acct
            }
        }
        return null
    }

    fun defaultMerchant(pkg: String): String = when (pkg) {
        "com.eg.android.AlipayGphone" -> "支付宝"
        "com.tencent.mm" -> "微信支付"
        "com.sankuai.meituan" -> "美团"
        "com.taobao.taobao" -> "淘宝"
        "com.jingdong.app.mall" -> "京东"
        "com.xingin.xhs" -> "小红书"
        else -> "支付"
    }

    // ============ 去重（双通道共用同一把锁） ============
    // 触发后已 auto_back 返回，页面切换 → 重复弹窗主要由主页聊天摘要误触发引起（已用页面特征拦截）。
    // 去重窗口只需覆盖"通知+无障碍"双通道对同一笔的瞬重复（3~5 秒足够）；
    // 窗口过长会吞掉用户连续两笔同额同商户的真实支付（用户明确要求不要）

    private const val DEDUPE_WINDOW_MS = 5000L

    fun isDup(context: Context, amount: Long, merchant: String, now: Long): Boolean {
        val sp = context.getSharedPreferences("pay_capture", Context.MODE_PRIVATE)
        val lastTime = sp.getLong("last_time", 0)
        if (now - lastTime >= DEDUPE_WINDOW_MS) return false
        // 时间窗口内"同金额"即视为同一笔：通知通道与无障碍（弹窗）通道对同一笔支付
        // 可能解析出不同商户（通知"微信支付" vs 弹窗"刘涛"），商户不作为必要条件；
        // 5 秒窗口内连续两笔同额的真实支付几乎不可能，不会误吞
        return sp.getLong("last_amount", -1) == amount
    }

    fun record(context: Context, amount: Long, merchant: String, now: Long) {
        context.getSharedPreferences("pay_capture", Context.MODE_PRIVATE)
            .edit()
            .putLong("last_time", now)
            .putLong("last_amount", amount)
            .putString("last_merchant", merchant)
            .apply()
    }

    // ============ 转账备注提取（v1.0.23：悬浮窗备注预填"向XX转账"） ============

    /** 转账页常见的非人名干扰词（OCR 文本里出现的 UI 文案） */
    private val TRANSFER_BANNED = setOf(
        "转账", "金额", "说明", "确认", "收款", "微信", "支付", "添加", "成功", "完成",
        "时间", "下午", "晚上", "对方", "发起", "了一笔", "笔转账", "人民币", "零钱",
        "钱包", "服务", "通知", "查看", "详情", "返回", "微信号", "转账金额", "添加转账说明"
    )

    fun transferRemark(text: String): String? {
        if (text.isBlank()) return null
        // 收入方向：对方转给你 → "XX向我转账"
        //  "XX向你转账"（到账提醒/通知）
        val inPatterns = listOf(
            Regex("([^，。,\\s]{1,12}?)向你转账"),
        )
        for (p in inPatterns) {
            val m = p.find(text) ?: continue
            val name = cleanName(m.groupValues[1])
            // 不按字符类型过滤：微信名可以是纯符号（"の"）、1 字符、超长名，原样保留
            if (name.isNotEmpty() && name != "微信支付") return "${name}向我转账"
        }
        // 支出方向：你转给对方 → "向XX转账"
        //  "你向XX转账" / "转给XX" / "转账给XX" / "待XX确认收款"（你转出、对方待确认）
        val outPatterns = listOf(
            Regex("向([^，。,\\s]{1,12}?)转账"),
            Regex("转给([^，。,\\s]{1,12}?)(?:¥|￥|\\d|的)"),
            Regex("转账给([^，。,\\s]{1,14}?)(?:微信号|转账金额|添加转账说明|$)"),
            Regex("待([^，。,\\s]{1,12}?)确认收款"),
        )
        for (p in outPatterns) {
            val m = p.find(text) ?: continue
            val name = cleanName(m.groupValues[1])
            if (name.isNotEmpty() && name != "微信支付") return "向${name}转账"
        }
        // 兜底：仅当文本含转账输入页强结构（"转账给"/"转账金额"）时，取结构后紧邻的纯中文人名（2-8 字，支持长名）。
        // 聊天列表里"你发起了一笔转账"等无对象名结构，不提取（防 OCR 噪声"公川"这类误判）
        if (text.contains("转账给") || text.contains("转账金额")) {
            val name = Regex("(?:转账给|转账金额)[^\\u4e00-\\u9fa5]{0,10}([\\u4e00-\\u9fa5]{2,8})")
                .findAll(text)
                .map { it.groupValues[1] }
                .firstOrNull { n -> TRANSFER_BANNED.none { n.contains(it) } }
            if (name != null) return "向${name}转账"
        }
        return null
    }

    /** 清理名字尾部 OCR 噪声：苗润发(*发) → 苗润发；&乱了夏未蓝了海& → 乱了夏未蓝了海；
     *  纯符号名（如"&"）trim 后为空时保留原名，不误删 */
    private fun cleanName(raw: String): String {
        var n = raw.trim()
        n = n.replace(Regex("\\(.*$"), "").replace(Regex("（.*$"), "")
        val cleaned = n.trim('&', ' ', '\u00a0', '.', '·', '~', ':', '：')
        return if (cleaned.isEmpty()) n else cleaned
    }
}
