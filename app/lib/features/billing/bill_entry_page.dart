import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/bill_dao.dart';
import '../../data/database.dart';
import '../../data/pay_capture_service.dart';
import '../../data/providers.dart';
import '../../data/statistics.dart';
import '../../shared/amount_text.dart';
import '../../shared/category_icons.dart';
import '../../shared/money_text.dart';
import '../../shared/numpad.dart';

/// 支付捕获预填（M5-5）：金额 + 商户（写备注）+ 推荐分类 + 收支方向 + 转账备注
class PayPreFill {
  const PayPreFill({
    required this.amountCents,
    required this.merchant,
    this.recommendedCategoryId,
    this.account = '',
    this.flow = flowOutflow,
    this.remark = '',
  });

  final int amountCents;
  final String merchant;
  final int? recommendedCategoryId;
  final String account;
  final String flow;
  final String remark;
}

/// 记账页（M2 完整交互）
///
/// - 6 种模式：支出 / 收入 / 转账 / 借还（借出+收回）/ 报销 / 退款
/// - 分类九宫格按模式过滤（转账无分类）
/// - 9 键数字键盘 + 快捷清空
/// - 附属项：账户（转账为转出/转入两账户）、日期、备注
/// - 保存：校验 → 写库（事务内资产联动）→ 返回
/// 支持编辑：构造时传入 [editingBillId] 则回填并走更新逻辑。
/// 支持支付捕获预填：构造时传入 [payPreFill] 自动填金额/备注/推荐分类。
/// 支持模板预填：构造时传入 [templateFill] 自动填流向/分类/账户/金额/备注。
class BillEntryPage extends ConsumerStatefulWidget {
  const BillEntryPage({super.key, this.editingBillId, this.payPreFill, this.templateFill});

  final int? editingBillId;
  final PayPreFill? payPreFill;
  final BillTemplate? templateFill;

  @override
  ConsumerState<BillEntryPage> createState() => _BillEntryPageState();
}

class _BillEntryPageState extends ConsumerState<BillEntryPage> {
  String _flow = flowOutflow;
  int? _categoryId;
  int? _assetId;
  int? _transferAssetId;
  String _raw = '';
  int _moneyCents = 0;
  String _remark = '';
  DateTime? _billDate;
  bool _loadingEdit = false;
  bool _saving = false;
  String? _error;

  /// 新建分类弹窗是否打开：打开期间隐藏底部数字键盘，
  /// 避免手机系统键盘弹出时把数字键盘顶上去
  bool _dialogOpen = false;

  /// 当前选中的一级分类（青账式二级分类：一级横排 + 子分类网格）
  int? _rootCategoryId;

  /// 桌面宽屏金额输入框（替代数字键盘）
  final _amountCtrl = TextEditingController();

  /// 备注输入框（底部工具栏与桌面共用，持久化避免重建丢光标）
  final _remarkCtrl = TextEditingController();

  /// 备注输入框焦点（系统键盘弹出时隐藏数字键盘，避免被顶起）
  final _remarkFocus = FocusNode();
  bool _remarkFocused = false;

  /// 借还模式子选项：true=借出(BORROW)，false=收回(REPAY)
  bool _borrowOut = true;

  /// 本笔不计入结余（青账式"不计入"按钮，保存时 isIncludeBill=false）
  bool _reckonExcluded = false;

  /// 本笔标记为报销单据（青账式"报销"按钮，保存时 reimbursementStatus=1）
  bool _reimburseMark = false;

  /// 支付识别账户在本地不存在时的新建提示（M5-10）
  String? _payDetectedAccount;
  bool _accountHintDismissed = false;

  /// 模板预填来源（M5-6）：保存成功后周期模板标记本期已生成
  BillTemplate? _template;

  bool get _isEditing => widget.editingBillId != null;

  List<String> get _flows => kEntryFlows;

  String get _flowLabel => switch (_flow) {
        flowOutflow => '支出',
        flowInflow => '收入',
        flowTransfer => '转账',
        flowBorrow => '借出',
        flowRepay => '收回',
        flowReimbursement => '报销',
        flowRefund => '退款',
        _ => '',
      };

  String get _candidateCategoryFlow =>
      _flow == flowInflow ? flowInflow : flowOutflow;

  @override
  void initState() {
    super.initState();
    _remarkFocus.addListener(() {
      if (mounted) {
        setState(() => _remarkFocused = _remarkFocus.hasFocus);
      }
    });
    if (_isEditing) {
      _loadForEdit();
    } else {
      _applyPayPreFill();
      _applyTemplateFill();
    }
  }

  /// 模板预填：流向/分类/账户/金额/备注（M5-6）
  void _applyTemplateFill() {
    final t = widget.templateFill;
    if (t == null) {
      return;
    }
    _flow = t.flow;
    _categoryId = t.categoryId;
    _assetId = t.assetId;
    _moneyCents = t.amountCents;
    _raw = _rawFromCents(t.amountCents);
    _amountCtrl.text = _raw;
    if (t.remark != null && t.remark!.isNotEmpty) {
      _remark = t.remark!;
      _remarkCtrl.text = t.remark!;
    }
    // 模板保存时若标记"本期已生成"？生成账单后才标记：记账页保存时调用
    _template = t;
  }

  /// 支付捕获预填：金额 + 收支方向 + 商户/转账备注 + 账户匹配 + 推荐分类（M5-5）
  Future<void> _applyPayPreFill() async {
    final p = widget.payPreFill;
    if (p == null) {
      return;
    }
    setState(() {
      // 收支方向：通知/无障碍识别的收入（"XX向你转账"）自动选收入模式
      if (p.flow == flowInflow && _flow != flowInflow) {
        _flow = flowInflow;
        _categoryId = null;
        _rootCategoryId = null;
      }
      _moneyCents = p.amountCents;
      _raw = _rawFromCents(p.amountCents);
      _amountCtrl.text = _raw;
      if (p.merchant.isNotEmpty) {
        _remark = p.merchant;
        _remarkCtrl.text = p.merchant;
      }
      // 转账备注优先（"向XX转账"完整语义），商户兜底
      if (p.remark.isNotEmpty) {
        _remark = p.remark;
        _remarkCtrl.text = p.remark;
      }
    });
    if (p.recommendedCategoryId != null) {
      final db = ref.read(dbProvider);
      final cat = await (db.select(db.categories)
            ..where((t) => t.id.equals(p.recommendedCategoryId!)))
          .getSingleOrNull();
      if (!mounted) {
        return;
      }
      setState(() {
        _categoryId = p.recommendedCategoryId;
        _rootCategoryId = cat?.parentId ?? p.recommendedCategoryId;
      });
    }
    // 账户匹配：OCR/通知提取的账户名（如"工商银行储蓄卡"）模糊匹配用户资产
    if (p.account.isNotEmpty && _assetId == null) {
      try {
        final db = ref.read(dbProvider);
        final assets = await db.allAssets();
        if (!mounted || assets.isEmpty) {
          return;
        }
        final kw = p.account.replaceAll(RegExp(r'[\s()（）]'), '');
        // 1) 名称包含账户关键字；2) 账户关键字包含名称（如"工商银行"vs"工商银行储蓄卡"）
        Asset? matched;
        for (final a in assets) {
          final name = a.name.replaceAll(RegExp(r'[\s()（）]'), '');
          if (name.contains(kw) || kw.contains(name)) {
            matched = a;
            break;
          }
        }
        if (matched != null) {
          final matchedId = matched.id;
          setState(() => _assetId = matchedId);
        } else {
          // 识别账户不存在：显示新建提示条（选是填初始余额建账户，选否忽略）
          setState(() => _payDetectedAccount = p.account);
        }
      } catch (_) {
        // 账户匹配失败不影响预填结果
      }
    }
  }

  /// 识别账户不存在 → 新建账户（填初始余额）并选中
  Future<void> _createDetectedAccount() async {
    final name = _payDetectedAccount;
    if (name == null) {
      return;
    }
    final cents = await showDialog<int>(
      context: context,
      builder: (ctx) => _AccountInitialBalanceDialog(name: name),
    );
    if (cents == null || !mounted) {
      return;
    }
    final db = ref.read(dbProvider);
    final id = await db.insertAsset(
      name: name,
      assetType: 'debit_card',
      balanceCents: cents,
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _assetId = id;
      _payDetectedAccount = null;
      _accountHintDismissed = false;
    });
  }

  /// 识别账户不存在提示条
  Widget _accountHintBar() {
    final theme = Theme.of(context);
    final name = _payDetectedAccount;
    if (name == null || _accountHintDismissed || _assetId != null) {
      return const SizedBox.shrink();
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '识别账户「$name」不存在',
              style: theme.textTheme.bodySmall?.copyWith(color: Colors.brown),
            ),
          ),
          TextButton(
            key: const ValueKey('account-hint-create'),
            onPressed: _createDetectedAccount,
            style: TextButton.styleFrom(
              minimumSize: const Size(44, 36),
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
            child: const Text('新建'),
          ),
          TextButton(
            key: const ValueKey('account-hint-skip'),
            onPressed: () => setState(() => _accountHintDismissed = true),
            style: TextButton.styleFrom(
              minimumSize: const Size(44, 36),
              padding: const EdgeInsets.symmetric(horizontal: 10),
            ),
            child: const Text('跳过'),
          ),
        ],
      ),
    );
  }

  Future<void> _loadForEdit() async {
    setState(() => _loadingEdit = true);
    final dao = ref.read(billDaoProvider);
    final bill = await dao.billById(widget.editingBillId!);
    if (bill == null) {
      setState(() {
        _loadingEdit = false;
        _error = '账单不存在（可能已删除）';
      });
      return;
    }
    setState(() {
      _flow = bill.moneyFlow;
      _categoryId = bill.categoryId;
      _assetId = bill.assetId;
      _transferAssetId = bill.transferAssetId;
      _moneyCents = bill.moneyCents;
      _raw = _rawFromCents(bill.moneyCents);
      _remark = bill.remark ?? '';
      _remarkCtrl.text = bill.remark ?? '';
      _billDate = DateTime.tryParse(bill.billDate);
      _amountCtrl.text = _raw;
      _reckonExcluded = !bill.isIncludeBill;
      _reimburseMark = bill.reimbursementStatus == 1;
      _loadingEdit = false;
    });
  }

  /// 桌面输入框金额净化：仅保留数字和一个小数点，最多两位小数
  String _sanitizeAmountText(String s) {
    var t = s.replaceAll(RegExp(r'[^0-9.]'), '');
    final dot = t.indexOf('.');
    if (dot >= 0) {
      t = t.substring(0, dot + 1) + t.substring(dot + 1).replaceAll('.', '');
    }
    final d2 = t.indexOf('.');
    if (d2 >= 0 && t.length > d2 + 3) {
      t = t.substring(0, d2 + 3);
    }
    return t;
  }

  void _onAmountTextChanged(String text) {
    final cleaned = _sanitizeAmountText(text);
    setState(() {
      _raw = cleaned;
      _moneyCents = centsFromRaw(cleaned);
    });
    if (_amountCtrl.text != cleaned) {
      _amountCtrl.value = TextEditingValue(
        text: cleaned,
        selection: TextSelection.collapsed(offset: cleaned.length),
      );
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _remarkCtrl.dispose();
    _remarkFocus.dispose();
    super.dispose();
  }

  /// 分 -> 输入串（1200 -> "12"；1234 -> "12.34"；1200+50 -> "12.5"）
  String _rawFromCents(int cents) {
    final yuan = cents ~/ 100;
    final fen = cents % 100;
    if (fen == 0) {
      return '$yuan';
    }
    if (fen % 10 == 0) {
      return '$yuan.${fen ~/ 10}';
    }
    return '$yuan.${fen.toString().padLeft(2, '0')}';
  }

  /// 保存；成功返回 true（供"再记"判断是否清空表单继续记）
  Future<bool> _save() async {
    // 校验
    if (_moneyCents <= 0) {
      setState(() => _error = '金额必须大于 0');
      return false;
    }
    if (_flow == flowTransfer) {
      if (_assetId == null || _transferAssetId == null) {
        setState(() => _error = '转账需要选择转出和转入账户');
        return false;
      }
      if (_assetId == _transferAssetId) {
        setState(() => _error = '转出和转入账户不能相同');
        return false;
      }
    } else if (_flow != flowBorrow && _flow != flowRepay && _categoryId == null) {
      setState(() => _error = '请选择分类');
      return false;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    final book = await ref.read(currentBookProvider.future);
    if (book == null) {
      setState(() {
        _saving = false;
        _error = '当前账本不存在';
      });
      return false;
    }

    final input = BillInput(
      bookId: book.id,
      categoryId: _flow == flowTransfer ? null : _categoryId,
      moneyCents: _moneyCents,
      moneyFlow: _flow,
      billDate: _billDate ?? DateTime.now(),
      remark: _remark.isEmpty ? null : _remark,
      assetId: _flow == flowTransfer ? _assetId : _assetId,
      transferAssetId: _flow == flowTransfer ? _transferAssetId : null,
      isIncludeBill: !_reckonExcluded,
      reimbursementStatus: _reimburseMark ? 1 : 0,
    );

    final dao = ref.read(billDaoProvider);
    try {
      if (_isEditing) {
        await dao.updateBill(widget.editingBillId!, input);
      } else {
        await dao.insertBill(input);
      }
    } catch (e) {
      setState(() {
        _saving = false;
        _error = '保存失败：$e';
      });
      return false;
    }
    // M5-5 习惯学习：支付捕获来源的账单，记录「商户 → 最终分类」命中
    if (!_isEditing && widget.payPreFill != null && _flow == flowOutflow) {
      final merchant = widget.payPreFill!.merchant;
      final categoryId = _categoryId;
      if (merchant.isNotEmpty && categoryId != null) {
        try {
          await ref
              .read(dbProvider)
              .bumpLearned(normalizeKeyword(merchant), categoryId);
        } catch (_) {
          // 习惯学习失败不影响保存结果
        }
      }
    }
    // M5-6 模板：周期模板保存成功后标记本期已生成（防重复提醒）
    if (!_isEditing && _template != null && _template!.frequency != 'none') {
      try {
        await ref.read(dbProvider).markTemplateGenerated(_template!.id);
      } catch (_) {
        // 标记失败不影响保存结果
      }
    }
    if (mounted) {
      Navigator.of(context).pop(true);
    }
    return true;
  }

  /// 青账式"再记"：保存成功后清空表单，留在页面继续记下一笔
  Future<void> _saveAndAgain() async {
    final ok = await _save();
    if (!ok || !mounted) {
      return;
    }
    setState(() {
      _categoryId = null;
      _rootCategoryId = null;
      _raw = '';
      _moneyCents = 0;
      _remark = '';
      _remarkCtrl.clear();
      _billDate = null;
      _assetId = null;
      _transferAssetId = null;
      _reckonExcluded = false;
      _reimburseMark = false;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? '编辑账单' : '记一笔')),
      body: _loadingEdit
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 720;
                if (isWide) {
                  return _buildWide(context);
                }
                // 在 Scaffold 外层读取系统键盘高度（Scaffold 会剥离 body 内的
                // viewInsets，body 里读恒为 0），键盘弹出时用于隐藏数字键盘
                final keyboardVisible =
                    MediaQuery.of(context).viewInsets.bottom > 0;
                return _buildNarrow(context, keyboardVisible: keyboardVisible);
              },
            ),
    );
  }

  // ============ 宽屏（Windows 桌面）：左表单右键盘 ============
  Widget _buildWide(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 5,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFlowSelector(),
                    const SizedBox(height: 12),
                    _accountHintBar(),
                    Expanded(child: _buildCategoryGrid()),
                    const SizedBox(height: 12),
                    const Divider(),
                    // 青账式功能行：报销 / 不计入（账户在下方附属项）
                    _buildToolRow(context),
                    const SizedBox(height: 12),
                    _buildExtraFields(context),
                    const SizedBox(height: 12),
                    _buildErrorAndSave(context),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(flex: 3, child: _buildAmountCard(context)),
        ],
      ),
    );
  }

  // ============ 窄屏（手机竖屏）：内容滚动 + 底部固定数字键盘（像输入法） ============
  Widget _buildNarrow(BuildContext context, {bool keyboardVisible = false}) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildFlowSelector(),
                const SizedBox(height: 12),
                _accountHintBar(),
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('分类', style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        _buildCategoryGrid(),
                        const SizedBox(height: 12),
                        const Divider(),
                        // 青账式功能行：账户 / 报销 / 不计入
                        _buildToolRow(context, showAccount: true),
                        if (_error != null) ...[
                          const SizedBox(height: 10),
                          Text(
                            _error!,
                            style: TextStyle(color: Theme.of(context).colorScheme.error),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        _buildNarrowInputPanel(context, keyboardVisible: keyboardVisible),
      ],
    );
  }

  // 手机底部固定工具栏（像输入法）：备注 | 日期 | 金额 一行 + 青账式数字键盘
  Widget _buildNarrowInputPanel(BuildContext context, {bool keyboardVisible = false}) {
    final theme = Theme.of(context);
    // 系统输入法键盘弹出时隐藏数字键盘（不被顶起），备注/日期/金额跟随键盘
    final hideNumpad = keyboardVisible || _remarkFocused || _dialogOpen;
    final amountText = AmountText(
      _raw.isEmpty ? '0' : _raw,
      style: (theme.textTheme.headlineSmall ?? const TextStyle(fontSize: 24))
          .copyWith(fontWeight: FontWeight.bold),
      color: _flowColor(theme),
    );
    return Material(
      color: theme.colorScheme.surface,
      elevation: 8,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6)),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 第一行：备注 | 日期 | 金额（青账式同行）
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _remarkCtrl,
                        focusNode: _remarkFocus,
                        decoration: InputDecoration(
                          hintText: '备注',
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onChanged: (v) => _remark = v,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildDateButton(context, compact: true),
                    const SizedBox(width: 8),
                    amountText,
                  ],
                ),
                const SizedBox(height: 6),
                if (hideNumpad)
                  // 系统键盘弹出（备注/分类名输入）或新建分类弹窗期间：
                  // 收起数字键盘避免被顶；键盘收起后自动恢复
                  const SizedBox.shrink()
                else
                  SizedBox(
                    height: 208,
                    child: Numpad(
                      initialRaw: _raw,
                      onChanged: (cents) => setState(() => _moneyCents = cents),
                      onRawChanged: (raw) => setState(() => _raw = raw),
                      onDone: () => _save(),
                      onAgain: _saveAndAgain,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============ 模式切换 ============
  Widget _buildFlowSelector() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final f in _flows)
          ChoiceChip(
            label: Text(switch (f) {
              flowOutflow => '支出',
              flowInflow => '收入',
              flowTransfer => '转账',
              flowBorrow => '借还',
              flowReimbursement => '报销',
              flowRefund => '退款',
              _ => '',
            }),
            selected: _flow == f,
            onSelected: (_) => setState(() {
              _flow = f;
              _categoryId = null;
              _rootCategoryId = null;
              if (f == flowTransfer) {
                _assetId = null;
                _transferAssetId = null;
              }
            }),
          ),
        if (_flow == flowBorrow || _flow == flowRepay)
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: true, label: Text('借出')),
              ButtonSegment(value: false, label: Text('收回')),
            ],
            selected: {_borrowOut},
            onSelectionChanged: (s) => setState(() {
              _borrowOut = s.first;
              _flow = s.first ? flowBorrow : flowRepay;
              _categoryId = null;
              _rootCategoryId = null;
            }),
          ),
      ],
    );
  }

  // ============ 分类（青账式：一级 5 列图标网格，点一级展开二级） ============
  Widget _buildCategoryGrid() {
    if (_flow == flowTransfer) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('转账无需分类，请选择转出 / 转入账户'),
        ),
      );
    }
    if (_flow == flowBorrow || _flow == flowRepay) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('借还不属消费，无需分类，仅需选择账户'),
        ),
      );
    }
    final categories = ref.watch(categoriesByFlowProvider(_candidateCategoryFlow));
    return categories.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('分类加载失败：$e')),
      data: (list) {
        if (list.isEmpty) {
          return const Center(child: Text('该模式暂无分类'));
        }
        final roots = list.where((c) => c.parentId == null).toList();
        if (roots.isEmpty) {
          // 兜底：无根分类时平铺全部
          return _buildCategoryCellGrid(list, onAdd: () => _createCategory(_candidateCategoryFlow));
        }
        // 一级视图 / 二级视图切换
        var rootId = _rootCategoryId;
        if (rootId != null && !list.any((c) => c.id == rootId)) {
          // 一级已失效（如被删）回落到一级视图
          rootId = null;
          _rootCategoryId = null;
        }
        final rootIdFinal = rootId;
        if (rootIdFinal == null) {
          return _buildRootGrid(list, roots);
        }
        // 二级视图：返回条 + 当前一级的子分类网格
        final children = list.where((c) => c.parentId == rootIdFinal).toList();
        if (children.isEmpty) {
          // 无子分类的一级（如"其他支出"）：直接作为可选项展示自身
          return _buildCategoryCellGrid(
            roots.where((r) => r.id == rootIdFinal).toList(),
            onAdd: () => _createCategory(_candidateCategoryFlow, parentId: rootIdFinal),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildRootBackBar(list, rootIdFinal),
            const SizedBox(height: 8),
            _buildCategoryCellGrid(
              children,
              onAdd: () => _createCategory(_candidateCategoryFlow, parentId: rootIdFinal),
            ),
          ],
        );
      },
    );
  }

  /// 一级分类 5 列图标网格（青账式）：有子分类的一级右下角带小圆点，点击进入二级；
  /// 无子分类的一级点击直接选中
  Widget _buildRootGrid(List<Category> list, List<Category> roots) {
    final theme = Theme.of(context);
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 88,
        childAspectRatio: 0.95,
        crossAxisSpacing: 6,
        mainAxisSpacing: 6,
      ),
      itemCount: roots.length + 1,
      itemBuilder: (context, i) {
        if (i == roots.length) {
          // 新建一级分类
          return InkWell(
            onTap: () => _createCategory(_candidateCategoryFlow),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add, size: 26, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(height: 4),
                  Text('新建', style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
                ],
              ),
            ),
          );
        }
        final r = roots[i];
        // 是否有子分类 → 角标
        final hasChildren = list.any((c) => c.parentId == r.id);
        // 选中态：一级被展开，或已选分类属于该一级
        final selected = _rootCategoryId == r.id ||
            list.any((c) => c.id == _categoryId && c.parentId == r.id);
        final icon = r.icon == null ? categoryIconFor(r.name) : iconFromStored(r.icon);
        return InkWell(
          onTap: () => setState(() {
            if (hasChildren) {
              // 进入二级视图（清空子分类选中，保持一级高亮）
              _rootCategoryId = r.id;
              _categoryId = null;
            } else {
              _rootCategoryId = r.id;
              _categoryId = r.id;
            }
          }),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              color: selected
                  ? theme.colorScheme.primaryContainer
                  : theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
              border: selected ? Border.all(color: theme.colorScheme.primary) : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(icon, size: 26, color: selected ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant),
                    if (hasChildren)
                      Positioned(
                        right: -7,
                        top: -3,
                        child: Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  r.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// 二级视图顶部：返回一级 + 当前一级名
  Widget _buildRootBackBar(List<Category> list, int rootId) {
    final theme = Theme.of(context);
    final root = list.where((c) => c.id == rootId).firstOrNull;
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back, size: 20),
          visualDensity: VisualDensity.compact,
          onPressed: () => setState(() {
            _rootCategoryId = null;
            _categoryId = null;
          }),
        ),
        Expanded(
          child: Text(
            root?.name ?? '分类',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  /// 新建分类入口封装（弹窗打开期间隐藏数字键盘）
  Future<void> _createCategory(String flow, {int? parentId}) async {
    if (mounted) setState(() => _dialogOpen = true);
    final id = await _createCategoryDialog(flow, parentId: parentId);
    if (mounted) setState(() => _dialogOpen = false);
    if (id != null && mounted) {
      setState(() {
        if (parentId == null) {
          _rootCategoryId = id;
          _categoryId = id;
        } else {
          _categoryId = id;
        }
      });
    }
  }

  // ============ 新建分类 ============
  /// 弹窗输入分类名 + 选图标并创建；成功返回新分类 id，取消/失败返回 null
  Future<int?> _createCategoryDialog(String flow, {int? parentId}) async {
    final rootName = parentId == null ? null : _currentRootName();
    final result = await showDialog<({String name, String? icon})>(
      context: context,
      builder: (ctx) => _CategoryNameDialog(
        parentId: parentId,
        rootName: rootName,
      ),
    );
    if (result == null || result.name.isEmpty) {
      return null;
    }
    try {
      final db = ref.read(dbProvider);
      final id = await db.insertCategory(
        name: result.name,
        moneyFlow: flow,
        parentId: parentId,
        icon: result.icon,
      );
      if (mounted) {
        // 延迟到下一帧再失效，避免在 dialog 关闭/页面 inactive 期间触发依赖重建
        await Future<void>.delayed(Duration.zero);
        if (mounted) {
          ref.invalidate(categoriesByFlowProvider(flow));
        }
      }
      return id;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('创建分类失败：$e')),
        );
      }
      return null;
    }
  }

  /// 编辑二级分类（长按格子）：改名称/图标
  Future<void> _editCategoryDialog(Category c) async {
    final result = await showDialog<({String name, String? icon})>(
      context: context,
      builder: (ctx) => _CategoryEditDialog(
        initialName: c.name,
        initialIcon: c.icon,
      ),
    );
    if (result == null || result.name.isEmpty || !mounted) {
      return;
    }
    try {
      final db = ref.read(dbProvider);
      await db.updateCategory(
        id: c.id,
        name: result.name == c.name ? null : result.name,
        icon: result.icon == c.icon ? null : result.icon,
      );
      await Future<void>.delayed(Duration.zero);
      if (mounted) {
        ref.invalidate(categoriesByFlowProvider(_candidateCategoryFlow));
        setState(() {});
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('更新分类失败：$e')),
        );
      }
    }
  }

  String _currentRootName() {
    final list = ref.read(categoriesByFlowProvider(_candidateCategoryFlow)).value;
    final root = list?.where((c) => c.id == _rootCategoryId).firstOrNull;
    return root?.name ?? '当前分类';
  }

  // ============ 分类九宫格（纯网格） ============
  Widget _buildCategoryCellGrid(List<Category> list, {VoidCallback? onAdd}) {
    final showAdd = onAdd != null;
    return GridView.builder(
      shrinkWrap: true,
      // 分类网格不滚动：手势交给外层滚动容器，避免手指落在分类上划不动
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 88,
        childAspectRatio: 0.95,
        crossAxisSpacing: 6,
        mainAxisSpacing: 6,
      ),
      itemCount: list.length + (showAdd ? 1 : 0),
      itemBuilder: (context, i) {
        if (showAdd && i == list.length) {
          return InkWell(
            onTap: onAdd,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add, size: 26, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  const SizedBox(height: 4),
                  Text('新建', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                ],
              ),
            ),
          );
        }
        final c = list[i];
        final selected = _categoryId == c.id;
        // 二级分类（有父级）支持长按编辑名称/图标
        final editable = c.parentId != null;
        return InkWell(
          onTap: () => setState(() => _categoryId = c.id),
          onLongPress: editable
              ? () => _editCategoryDialog(c)
              : null,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              color: selected
                  ? Theme.of(context).colorScheme.primaryContainer
                  : Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
              border: selected
                  ? Border.all(color: Theme.of(context).colorScheme.primary)
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  c.icon == null ? categoryIconFor(c.name) : iconFromStored(c.icon),
                  size: 26,
                  color: selected
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 4),
                Text(
                  c.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ============ 附属项：账户 / 日期 / 备注（桌面宽屏） ============
  Widget _buildExtraFields(BuildContext context) {
    final theme = Theme.of(context);
    final assets = ref.watch(assetsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        assets.when(
          loading: () => const SizedBox(height: 40, child: Center(child: CircularProgressIndicator())),
          error: (e, _) => Text('账户加载失败：$e'),
          data: (list) {
            if (_flow == flowTransfer) {
              return Row(
                children: [
                  Expanded(child: _assetDropdown(list, label: '转出账户', value: _assetId, onChanged: (v) => setState(() => _assetId = v))),
                  const SizedBox(width: 12),
                  Icon(Icons.arrow_forward, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(width: 12),
                  Expanded(child: _assetDropdown(list, label: '转入账户', value: _transferAssetId, onChanged: (v) => setState(() => _transferAssetId = v))),
                ],
              );
            }
            return _assetDropdown(list, label: '账户（可选）', value: _assetId, onChanged: (v) => setState(() => _assetId = v));
          },
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _buildDateButton(context)),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _remarkCtrl,
          decoration: const InputDecoration(
            labelText: '备注',
            border: OutlineInputBorder(),
            isDense: true,
          ),
          onChanged: (v) => _remark = v,
        ),
      ],
    );
  }

  Widget _buildDateButton(BuildContext context, {bool compact = false}) {
    final pickedDate = _billDate ?? DateTime.now();
    if (compact) {
      final short = _billDate == null
          ? '今天'
          : '${pickedDate.month}月${pickedDate.day}日';
      return OutlinedButton.icon(
        icon: const Icon(Icons.calendar_today, size: 16),
        label: Text(short),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          minimumSize: const Size(0, 40),
          visualDensity: VisualDensity.compact,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        onPressed: () async {
          final picked = await showDatePicker(
            context: context,
            initialDate: pickedDate,
            firstDate: DateTime(2000),
            lastDate: DateTime.now().add(const Duration(days: 365)),
          );
          if (picked != null) {
            setState(() => _billDate = picked);
          }
        },
      );
    }
    return OutlinedButton.icon(
      icon: const Icon(Icons.calendar_today, size: 18),
      label: Text(_billDate == null
          ? '今天（${_fmtDate(DateTime.now())}）'
          : _fmtDate(_billDate!)),
      onPressed: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: _billDate ?? DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime.now().add(const Duration(days: 365)),
        );
        if (picked != null) {
          setState(() => _billDate = picked);
        }
      },
    );
  }

  /// 账户选择（青账式）：按钮 + 底部弹层，每项显示名称 + 类型·资产/负债，
  /// 可选"不指定"，底部可直接新建账户；默认不选中任何资产
  Widget _assetField(
    List<Asset> assets, {
    required String label,
    required int? value,
    required ValueChanged<int?> onChanged,
  }) {
    final theme = Theme.of(context);
    Asset? selected;
    for (final a in assets) {
      if (a.id == value) {
        selected = a;
        break;
      }
    }
    return OutlinedButton(
      onPressed: () => _pickAsset(assets, label: label, value: value, onChanged: onChanged),
      style: OutlinedButton.styleFrom(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        minimumSize: const Size(0, 44),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      child: selected == null
          ? Text(
              label.contains('可选') ? '不指定' : label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(selected.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(
                  '${_assetTypeLabel(selected.assetType)} · ${selected.isLiability ? '负债' : '资产'}',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
    );
  }

  Future<void> _pickAsset(
    List<Asset> assets, {
    required String label,
    required int? value,
    required ValueChanged<int?> onChanged,
  }) async {
    final result = await showModalBottomSheet<Object>(
      context: context,
      builder: (ctx) => _AssetPickerSheet(
        assets: assets,
        title: label,
        canClear: label.contains('可选'),
        onAdd: () => Navigator.pop(ctx, const _AddAccountSignal()),
      ),
    );
    if (result is int) {
      onChanged(result);
    } else if (result is _AddAccountSignal) {
      final id = await _showCreateAccountDialog();
      if (id != null) {
        onChanged(id);
      }
    }
  }

  /// 新建账户对话框（名称/类型/是否负债/初始余额）→ 插入并返回新 id
  Future<int?> _showCreateAccountDialog() {
    return showDialog<int>(context: context, builder: (_) => const _CreateAccountDialog());
  }

  static const _assetTypes = <(String, String, IconData)>[
    ('cash', '现金', Icons.payments),
    ('debit_card', '储蓄卡', Icons.credit_card),
    ('credit_card', '信用卡', Icons.credit_score),
    ('bus_card', '公交卡', Icons.directions_bus),
    ('fund', '基金', Icons.trending_up),
    ('stock', '股票', Icons.show_chart),
  ];

  static String _assetTypeLabel(String t) =>
      _assetTypes.firstWhere((e) => e.$1 == t, orElse: () => _assetTypes.first).$2;

  static IconData _assetTypeIcon(String t) =>
      _assetTypes.firstWhere((e) => e.$1 == t, orElse: () => _assetTypes.first).$3;

  Widget _assetDropdown(
    List<Asset> assets, {
    required String label,
    required int? value,
    required ValueChanged<int?> onChanged,
  }) {
    return _assetField(assets, label: label, value: value, onChanged: onChanged);
  }

  // ============ 金额卡片（桌面宽屏：数字输入框替代键盘） ============
  Widget _buildAmountCard(BuildContext context) {
    final theme = Theme.of(context);
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(_flowLabel, style: theme.textTheme.labelLarge),
            const Spacer(),
            AmountText(
              _raw.isEmpty ? '0' : _raw,
              style: (theme.textTheme.headlineMedium ??
                      const TextStyle(fontSize: 28))
                  .copyWith(fontWeight: FontWeight.bold),
              color: _flowColor(theme),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _amountCtrl,
          autofocus: false,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
          decoration: const InputDecoration(
            labelText: '金额（元）',
            prefixText: '¥ ',
            border: OutlineInputBorder(),
            isDense: true,
          ),
          onChanged: _onAmountTextChanged,
        ),
      ],
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: content,
      ),
    );
  }

  Color _flowColor(ThemeData theme) => switch (_flow) {
        flowOutflow || flowBorrow => theme.colorScheme.error,
        flowInflow || flowRepay || flowRefund || flowReimbursement =>
          const Color(0xFF2E7D32),
        _ => theme.colorScheme.primary,
      };

  // ============ 功能行（青账式：账户 / 报销 / 不计入） ============
  /// 报销 + 不计入 两个开关按钮（手机与桌面共用）；[showAccount] 时再加账户按钮
  Widget _buildToolRow(BuildContext context, {bool showAccount = false}) {
    final theme = Theme.of(context);
    Widget chip({
      required IconData icon,
      required String label,
      required bool on,
      required VoidCallback onTap,
      Key? key,
    }) {
      return OutlinedButton.icon(
        key: key,
        onPressed: onTap,
        icon: Icon(icon, size: 18),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: on ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
          backgroundColor: on ? theme.colorScheme.primaryContainer.withValues(alpha: 0.4) : null,
          side: BorderSide(
            color: on ? theme.colorScheme.primary : theme.colorScheme.outlineVariant,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          minimumSize: const Size(0, 40),
          visualDensity: VisualDensity.compact,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
      );
    }

    final buttons = <Widget>[];
    if (showAccount) {
      buttons.add(_buildAccountQuickButton(context));
    }
    if (_flow == flowOutflow) {
      buttons.add(chip(
        icon: Icons.receipt_long,
        label: '报销',
        on: _reimburseMark,
        onTap: () => setState(() => _reimburseMark = !_reimburseMark),
      ));
    }
    buttons.add(chip(
      icon: Icons.visibility_off,
      label: '不计入',
      on: _reckonExcluded,
      onTap: () => setState(() => _reckonExcluded = !_reckonExcluded),
    ));
    return Wrap(spacing: 8, runSpacing: 8, children: buttons);
  }

  /// 功能行里的紧凑账户按钮（手机内容区用；弹层选择 + 新建逻辑同 [_assetField]）；
  /// 转账模式显示"转出 / 转入"两个
  Widget _buildAccountQuickButton(BuildContext context) {
    final theme = Theme.of(context);
    final assets = ref.watch(assetsProvider);
    return assets.when(
      loading: () => const SizedBox(width: 120, height: 40),
      error: (e, _) => const SizedBox(width: 120, height: 40),
      data: (list) {
        Widget one({
          required int? value,
          required ValueChanged<int?> onChanged,
          required String label,
        }) {
          Asset? selected;
          for (final a in list) {
            if (a.id == value) {
              selected = a;
              break;
            }
          }
          return OutlinedButton.icon(
            onPressed: () => _pickAsset(list, label: label, value: value, onChanged: onChanged),
            icon: Icon(
              selected == null ? Icons.account_balance_wallet_outlined : _assetTypeIcon(selected.assetType),
              size: 18,
            ),
            label: Text(
              selected == null ? label : selected.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: selected == null ? theme.colorScheme.onSurfaceVariant : theme.colorScheme.primary,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              minimumSize: const Size(0, 40),
              visualDensity: VisualDensity.compact,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
          );
        }

        if (_flow == flowTransfer) {
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              one(label: '转出', value: _assetId, onChanged: (v) => setState(() => _assetId = v)),
              one(label: '转入', value: _transferAssetId, onChanged: (v) => setState(() => _transferAssetId = v)),
            ],
          );
        }
        return one(label: '不指定', value: _assetId, onChanged: (v) => setState(() => _assetId = v));
      },
    );
  }

  // ============ 错误提示 + 保存按钮 ============
  Widget _buildErrorAndSave(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        FilledButton.icon(
          icon: _saving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.check),
          label: Text(_saving ? '保存中…' : '保存'),
          onPressed: _saving ? null : () => _save(),
        ),
      ],
    );
  }

  String _fmtDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

/// 新建分类弹窗（名称 + 可选图标）：controller 由本组件持有，随组件生命周期安全释放
class _CategoryNameDialog extends StatefulWidget {
  const _CategoryNameDialog({this.parentId, this.rootName});

  final int? parentId;
  final String? rootName;

  @override
  State<_CategoryNameDialog> createState() => _CategoryNameDialogState();
}

class _CategoryNameDialogState extends State<_CategoryNameDialog> {
  final _controller = TextEditingController();
  String? _iconKey;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.parentId == null ? '新建一级分类' : '新建二级分类'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _controller,
              autofocus: true,
              maxLength: 8,
              decoration: InputDecoration(
                labelText: widget.parentId == null
                    ? '分类名称'
                    : '${widget.rootName ?? '当前分类'} 下的分类名称',
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (v) {
                final t = v.trim();
                if (t.isNotEmpty) {
                  Navigator.pop(context, (name: t, icon: _iconKey));
                }
              },
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '选择图标（可选）',
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ),
            const SizedBox(height: 8),
            _IconPicker(
              selected: _iconKey,
              onSelected: (key) => setState(() => _iconKey = key),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () {
            final t = _controller.text.trim();
            if (t.isEmpty) {
              return;
            }
            Navigator.pop(context, (name: t, icon: _iconKey));
          },
          child: const Text('创建'),
        ),
      ],
    );
  }
}

/// 编辑二级分类弹窗（名称 + 图标）
class _CategoryEditDialog extends StatefulWidget {
  const _CategoryEditDialog({required this.initialName, this.initialIcon});

  final String initialName;
  final String? initialIcon;

  @override
  State<_CategoryEditDialog> createState() => _CategoryEditDialogState();
}

class _CategoryEditDialogState extends State<_CategoryEditDialog> {
  late final TextEditingController _controller;
  late String? _iconKey;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
    _iconKey = widget.initialIcon;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('编辑分类'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _controller,
              autofocus: true,
              maxLength: 8,
              decoration: const InputDecoration(
                labelText: '分类名称',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (v) {
                final t = v.trim();
                if (t.isNotEmpty) {
                  Navigator.pop(context, (name: t, icon: _iconKey));
                }
              },
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '选择图标（可选）',
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ),
            const SizedBox(height: 8),
            _IconPicker(
              selected: _iconKey,
              onSelected: (key) => setState(() => _iconKey = key),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () {
            final t = _controller.text.trim();
            if (t.isEmpty) {
              return;
            }
            Navigator.pop(context, (name: t, icon: _iconKey));
          },
          child: const Text('保存'),
        ),
      ],
    );
  }
}

/// 图标选择器：点选高亮；点"自动"清除自定义图标（恢复按名称自动匹配）
class _IconPicker extends StatelessWidget {
  const _IconPicker({required this.selected, required this.onSelected});

  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    Widget cell(IconData icon, String? key, {String? label}) {
      final isSel = key == selected;
      return InkWell(
        onTap: () => onSelected(key),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: isSel
                ? scheme.primaryContainer
                : scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(10),
            border: isSel ? Border.all(color: scheme.primary, width: 2) : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 24, color: isSel ? scheme.primary : scheme.onSurfaceVariant),
              if (label != null) ...[
                const SizedBox(height: 2),
                Text(label, style: const TextStyle(fontSize: 10)),
              ],
            ],
          ),
        ),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        cell(Icons.auto_awesome, null, label: '自动'),
        for (final e in selectableIconMap.entries) cell(e.value, e.key),
      ],
    );
  }
}

/// 新建识别账户弹窗：controller 由 StatefulWidget 持有，随对话框销毁释放，
/// 避免对话框关闭动画期间使用已 dispose 的 controller
class _AccountInitialBalanceDialog extends StatefulWidget {
  const _AccountInitialBalanceDialog({required this.name});

  final String name;

  @override
  State<_AccountInitialBalanceDialog> createState() => _AccountInitialBalanceDialogState();
}

class _AccountInitialBalanceDialogState extends State<_AccountInitialBalanceDialog> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('新建账户「${widget.name}」'),
      content: TextField(
        controller: _ctrl,
        keyboardType: TextInputType.numberWithOptions(decimal: true),
        autofocus: true,
        decoration: const InputDecoration(
          hintText: '初始余额（元），可留空',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, null),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () {
            final t = _ctrl.text.trim().replaceAll(',', '');
            final v = double.tryParse(t);
            Navigator.pop(context, v == null ? 0 : (v * 100).round());
          },
          child: const Text('确定'),
        ),
      ],
    );
  }
}

/// 账户选择底部弹层（青账式）：不指定 + 账户列表（名称/类型·资产·负债/余额）+ 新建账户
class _AssetPickerSheet extends StatelessWidget {
  const _AssetPickerSheet({
    required this.assets,
    required this.title,
    required this.canClear,
    required this.onAdd,
  });

  final List<Asset> assets;
  final String title;
  final bool canClear;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(title, style: theme.textTheme.titleMedium),
          ),
          const Divider(height: 1),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                if (canClear)
                  ListTile(
                    leading: const Icon(Icons.block),
                    title: const Text('不指定'),
                    onTap: () => Navigator.pop(context, null),
                  ),
                for (final a in assets)
                  ListTile(
                    leading: Icon(_BillEntryPageState._assetTypeIcon(a.assetType)),
                    title: Text(a.name),
                    subtitle: Text(
                      '${_BillEntryPageState._assetTypeLabel(a.assetType)} · ${a.isLiability ? '负债' : '资产'}',
                    ),
                    trailing: Text(
                      formatCentsWithSymbol(a.balanceCents),
                      style: theme.textTheme.bodySmall,
                    ),
                    onTap: () => Navigator.pop(context, a.id),
                  ),
                ListTile(
                  leading: Icon(Icons.add_circle_outline, color: theme.colorScheme.primary),
                  title: Text(
                    '新建账户',
                    style: TextStyle(color: theme.colorScheme.primary),
                  ),
                  onTap: onAdd,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 弹层"新建账户"信号
class _AddAccountSignal {
  const _AddAccountSignal();
}

/// 新建账户表单：名称 / 类型 / 是否负债 / 初始余额 → 插入返回新 id
class _CreateAccountDialog extends ConsumerStatefulWidget {
  const _CreateAccountDialog();

  @override
  ConsumerState<_CreateAccountDialog> createState() => _CreateAccountDialogState();
}

class _CreateAccountDialogState extends ConsumerState<_CreateAccountDialog> {
  final _nameCtrl = TextEditingController();
  final _balanceCtrl = TextEditingController();
  String _type = 'debit_card';
  bool _liability = false;

  static const _types = <(String, String)>[
    ('cash', '现金'),
    ('debit_card', '储蓄卡'),
    ('credit_card', '信用卡'),
    ('bus_card', '公交卡'),
    ('fund', '基金'),
    ('stock', '股票'),
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _balanceCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      return;
    }
    final t = _balanceCtrl.text.trim().replaceAll(',', '');
    final v = double.tryParse(t);
    final cents = v == null ? 0 : (v * 100).round();
    final db = ref.read(dbProvider);
    final id = await db.insertAsset(
      name: name,
      assetType: _type,
      balanceCents: cents,
      isLiability: _liability,
    );
    if (mounted) {
      Navigator.pop(context, id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('新建账户'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameCtrl,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: '账户名称',
                hintText: '如：招商银行储蓄卡',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _type,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: '资产类型',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              items: [
                for (final e in _types)
                  DropdownMenuItem(value: e.$1, child: Text(e.$2)),
              ],
              onChanged: (v) => setState(() => _type = v ?? 'debit_card'),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('负债账户'),
              subtitle: const Text('开启后该账户记为负债'),
              value: _liability,
              onChanged: (v) => setState(() => _liability = v),
            ),
            const SizedBox(height: 4),
            TextField(
              controller: _balanceCtrl,
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: '初始余额（元）',
                hintText: '可留空为 0',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, null),
          child: const Text('取消'),
        ),
        FilledButton(onPressed: _save, child: const Text('确定')),
      ],
    );
  }
}
