# MoneyKeep · 跨平台个人记账应用

一套 Flutter 代码同时跑 **Android** 和 **Windows 桌面**的个人记账软件。本地优先、数据不出设备，Android 侧额外实现了支付通知自动记账、无障碍读屏识别和小票 OCR。

当前版本 **v1.0.22（versionCode 46）**，累计 46 次构建迭代。

---

## 技术栈

| 层次 | 选型 | 说明 |
|---|---|---|
| UI 框架 | Flutter 3.x / Dart 3 | 一套代码覆盖 Android + Windows |
| 状态管理 | Riverpod | 依赖注入、可测试 |
| 本地数据库 | drift（SQLite） | 类型安全、编译期生成 DAO，支持复杂聚合查询 |
| 路由 | go_router | 多页面 + 深链 |
| 图表 | fl_chart | 月度趋势、分类占比、资产趋势 |
| Android 原生 | Kotlin | 通知监听服务、无障碍服务、悬浮窗、前台服务 |
| OCR | PaddleOCR 模型 + ONNX Runtime（C++ / JNI） | 小票、支付截图文字识别 |
| 数据交换 | CSV / JSON | 支付宝、微信账单导入导出 |
| 版本分发 | Python 更新服务 + 内网穿透 | `update.json` 版本清单 + APK 下载 |

---

## 功能清单

**记账**
- 6 种流水类型：支出 / 收入 / 转账 / 借还 / 报销 / 退款
- 分类 5 列图标网格，点一级展开二级子分类
- 4×4 数字键盘，支持「再记」连续记账
- 账户、标签、备注、日期、图片附加

**账单管理**
- 按日期分组，时间范围 / 分类 / 账户 / 标签 / 收支方向筛选，备注与金额搜索
- 批量修改分类、批量删除、标签管理

**统计与规划**
- 首页本月收支总览、多账本切换
- 报表：月度趋势、分类占比、收支对比、资产趋势
- 预算设置与进度、资产账户（含负债口径）、投资持仓、攒钱计划

**数据**
- JSON 加密快照导入导出（AES-256-GCM，PBKDF2 派生密钥）
- CSV 导出（UTF-8 BOM）与支付宝 / 微信账单导入（GBK 自动识别、分类关键词映射、重复跳过）

**Android 自动化记账**
- 支付通知监听：解析金额、商户、账户，记账页预填
- 无障碍读屏通道：支付完成页识别，通知未开也能触发，与通知通道共用解析逻辑去重
- 三层分类推荐：用户规则 → 内置规则 → 使用习惯学习
- 小票 OCR：PaddleOCR + ONNX Runtime 本地推理

**其它**
- 账单模板与定时记账、到期提醒横幅
- 深色主题、自定义背景照片
- 应用内检查更新（比对 `update.json` 的 versionCode）

---

## 目录结构

```
MoneyKeep/
├── app/                        # Flutter 工程
│   ├── lib/
│   │   ├── data/               # 数据库、DAO、统计口径、CSV、支付捕获
│   │   ├── features/           # 按功能分包（14 个模块）
│   │   │   ├── billing/        # 记账页、账单列表
│   │   │   ├── report/         # 报表
│   │   │   ├── asset/  budget/  holding/  saving/  ledger/
│   │   │   ├── pay/            # 支付捕获：规则、待确认、权限引导、日志
│   │   │   ├── template/  tags/  data/  profile/  home/
│   │   ├── shared/             # 金额文本、键盘、主题等通用组件
│   │   └── services/           # 更新检查
│   ├── test/                   # 11 个测试文件（数据库 / DAO / CSV / 支付解析 / 攒钱 / 组件）
│   └── android/app/src/main/
│       ├── kotlin/             # 通知监听、无障碍服务、悬浮窗、OCR 引擎封装
│       ├── cpp/                # ONNX Runtime JNI 推理
│       └── assets/ocr/         # 检测模型 + 识别模型
├── docs/
│   ├── 项目规划.md              # 技术选型、数据模型、里程碑
│   └── 设计大纲.md              # 页面明细、表设计、统计口径、流程
├── server/                     # 更新服务与分发脚本
│   ├── update_server.py        # 版本清单接口
│   └── 启动更新服务.bat / 启动内网穿透.bat
└── .gitignore                  # 排除 SDK、构建产物、签名密钥、APK、日志
```

---

## 本地构建

前置：Flutter 3.x、JDK 17、Android SDK（编译需 NDK，用于 ONNX Runtime）。

```bash
cd app
flutter pub get
flutter test                 # 单元测试与组件测试
flutter run                  # 连真机 / 模拟器调试
flutter build apk --release  # 产出 release APK
flutter build windows        # 产出 Windows 桌面版
```

两点注意：

- **签名配置不入库**。`android/key.properties` 与 keystore 已被 `.gitignore` 排除，自行构建需自备签名文件，否则只能用 debug 签名。
- **OCR 依赖较重**。`assets/ocr/` 与 `jniLibs/` 内为 PaddleOCR 模型和 ONNX Runtime 各架构动态库，约 100 MB，首次 clone 会慢一些。

---

## 迭代记录

| 阶段 | 内容 |
|---|---|
| M1 骨架 | Flutter 工程 + drift 建表 + 四 Tab 结构，Android / Windows 双端可跑 |
| M2 记账闭环 | 记账、账单列表、快照导出恢复，核心逻辑单测通过 |
| M3 进阶 | 多账本、资产账户、预算、报表 |
| M4 打磨 | 深色主题、图标配色兼容、异常兜底、空态核查，analyze + 测试 + Windows release 全过 |
| M5 P2 功能 | 攒钱计划（v1.0.10）、批量改删与标签 / 资产趋势 / CSV 导入导出（v1.0.11）、支付自动记账、账单模板与持仓（schema v4）、自定义背景、无障碍读屏通道（v1.0.13） |
| 后续打磨 | v1.0.14 – v1.0.22：记一笔页青账化改版（分类网格、4×4 键盘、再记）、OCR 通道、稳定性修复，累计 46 次构建 |

版本发布走自研分发：打包 → 更新 `server/update.json` → App 内比对 versionCode 提示更新。

---

## 说明

个人自用项目，无商业化用途，未上架应用商店。功能设计参考了同类记账产品的使用习惯，实现与数据模型均为独立完成。