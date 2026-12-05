# 剪贴板键盘（iOS 自用版）

一个 iOS 自定义键盘扩展：保留最近 10 次复制的文本，支持收藏常用内容，点按条目即可直接插入当前输入框——不依赖网页是否支持长按粘贴。

- 仅存文本，不联网，所有数据保存在本机
- 最低 iOS 17，已在 iOS 26.5.2 场景下设计
- 主 App 负责引导与管理，键盘扩展负责快速粘贴

> **你是 Windows 用户？** 直接看 **[WINDOWS安装指南.md](WINDOWS安装指南.md)**——用 GitHub Actions 云端编译 + Sideloadly 侧载，全程不用 Mac，不花一分钱。

## 一、环境要求（Mac 本地编译路径）

- 一台 Mac
- Xcode 16 或更新版本（建议 Xcode 26，以便用真机调试 iOS 26 设备）
- 你的 Apple ID（免费账号即可，用于个人团队签名）
- 一部 iPhone，用数据线连到 Mac

## 二、生成工程

在本目录打开终端，执行：

```bash
bash setup.sh
```

脚本会检查 Xcode、安装 xcodegen（首次需要 Homebrew），然后生成 `ClipboardKeyboard.xcodeproj`。

如果不想用脚本，可以手动执行：

```bash
brew install xcodegen
xcodegen generate
```

## 三、签名与安装

1. 双击打开 `ClipboardKeyboard.xcodeproj`
2. 在左侧选中 **ClipboardKeyboard** 和 **ClipboardKeyboardExtension** 两个 target，分别进入 **Signing & Capabilities**
3. 勾选 **Automatically manage signing**，在 **Team** 里选择你的 Apple ID（显示为 `Your Name (Personal Team)`）
4. 如果提示 Bundle ID 已被占用，把 `com.clipboardhelper.app` 改成任意唯一值（键盘扩展要同步改成 `你的值.keyboard`，`Shared/Constants.swift` 里的 App Group 也建议一起改，两个 entitlements 文件同步改）
5. 选择你的 iPhone 作为运行目标，按 `Cmd + R`

> 免费 Apple ID 签名有效期 7 天，到期后 App 和键盘会无法打开，重新用 Xcode 运行一次即可续期。想避免麻烦可以加入 Apple Developer Program（每年 99 美元）。

## 四、手机端配置（首次必须做）

安装后打开 App，会看到三步引导。关键是前两步：

1. **添加键盘**：设置 → 通用 → 键盘 → 键盘 → 添加新键盘 → 第三方键盘里选「剪贴板」
2. **开启完全访问**：在刚添加的「剪贴板」一项里打开「允许完全访问」。不开的话键盘读不到剪贴板，也读不到收藏数据
3. **允许粘贴**：如果读取时系统弹出「允许粘贴」，点允许。也可以在 设置 → 剪贴板键盘 → 从其他 App 粘贴 里设为「允许」

配置完成后，在任意输入框长按左下角地球键，切换到「剪贴板」即可。

## 五、使用方法

- **自动记录**：每次唤起剪贴板键盘时，会读取系统剪贴板。如果内容有变化，就存为一条新记录（最多 10 条）
- **粘贴**：点按任意条目，文字直接插入到光标位置
- **收藏**：点条目右侧的星标；收藏不受 10 条上限影响，也不会被「清空」删掉
- **删除**：点条目右侧的垃圾桶
- **主 App**：「最近」页可搜索、左滑删除、点击条目复制回剪贴板；「收藏」页可新增、编辑、删除；「设置」页可查看完全访问状态、关闭自动捕获

## 六、已知限制（iOS 平台决定，无法绕过）

- **后台不监听**：iOS 不允许 App 在后台监听剪贴板。只有在键盘被唤起、或主 App 在前台时才会读取。如果连续复制多次且中间从未打开过本键盘，只能捕获最后一次
- **密码框不可用**：系统会自动把密码输入框切回原生键盘，这是苹果的安全策略
- **图片不支持**：本版本只处理纯文本
- **验证码过滤**：4–8 位纯数字不会记录，避免误存验证码
- **长按粘贴被禁用的输入框**：本键盘通过输入法协议直接写入文本，绝大多数情况下可用；极少数 App 主动禁用第三方键盘时无解

## 七、常见问题

**键盘里是空的 / 看不到收藏**
99% 是「允许完全访问」没开。回到 设置 → 通用 → 键盘 → 键盘 → 剪贴板 检查。

**打开键盘时弹出「允许粘贴」**
正常，点允许即可。嫌烦就把该 App 的「从其他 App 粘贴」设为「允许」。

**主 App 显示「完全访问未开启」，但我明明开了**
先切到剪贴板键盘一次，让扩展把状态写回共享区，再回到主 App。

**安装后 7 天打不开**
免费签名的正常现象，用 Xcode 重新运行一次即可。

**想改 App 名字或图标**
改 `project.yml` 里的 `PRODUCT_NAME` / `PRODUCT_BUNDLE_IDENTIFIER`；图标需要在 Xcode 里给 `Assets.xcassets` 添加 `AppIcon` 并放入图片。

## 八、文件结构

```
.
├── WINDOWS安装指南.md          # Windows 用户看这个
├── README.md                   # 本文件（Mac 本地编译路径）
├── project.yml                 # xcodegen 工程配置
├── setup.sh                    # Mac 上一键生成工程
├── .github/workflows/
│   └── build-ipa.yml           # GitHub Actions 云端编译配置
├── Shared/                     # 主 App 与键盘共用
│   ├── Constants.swift         # 存储键与常量
│   ├── AppGroupResolver.swift  # 动态解析签名后的 App Group
│   ├── ClipItem.swift          # 数据模型
│   └── ClipStore.swift         # 捕获、去重、裁剪、收藏
├── App/                        # 主 App
│   ├── ClipboardKeyboardApp.swift
│   ├── ContentView.swift
│   ├── HistoryView.swift
│   ├── FavoritesView.swift
│   ├── SettingsView.swift
│   └── OnboardingView.swift
└── Keyboard/                   # 键盘扩展
    ├── KeyboardViewController.swift
    ├── KeyboardView.swift
    └── Info.plist 等配置
```
