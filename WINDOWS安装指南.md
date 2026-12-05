# Windows 用户安装指南

## 先搞清楚为什么这么麻烦

iOS 应用必须在 macOS 上用 Xcode 编译——这是苹果的硬性规定，Windows 上没有任何正规工具能直接编译 iOS App。

你的方案是：**让 GitHub 云端的 Mac 帮忙编译 → 下载编译好的 IPA → 在 Windows 上用 Sideloadly 签名装进手机**。

整个过程不需要买 Mac，不需要付费开发者账号，只需要一个 GitHub 账号和你的 Apple ID。

---

## 准备工作（只做一次）

### 1. GitHub 账号

去 [github.com](https://github.com) 注册一个免费账号。

> **建议把仓库设为 Public（公开）**：GitHub 对公开仓库的 macOS 构建分钟数完全免费、不限量。私有仓库免费额度约 200 分钟/月，本项目每次构建约 5–8 分钟，偶尔改代码够用；但如果免费额度用完，构建会失败。源码里没有任何证书或密钥，公开没有安全风险。

### 2. Apple ID

用你现有的 Apple ID 即可。如果担心主账号安全，可以专门注册一个备用 Apple ID 用于签名。

> **注意**：免费 Apple ID 签名有 7 天有效期，到期要重新签名。Sideloadly 有自动续签功能可以缓解。

### 3. 安装 Sideloadly

从官网 [sideloadly.io](https://sideloadly.io) 下载 Windows 版（`SideloadlySetup64.exe`）并安装。

**关键前提**：Windows 上必须先安装**官网网页版**的 iTunes 和 iCloud（不是 Microsoft Store 版），否则 Sideloadly 识别不了你的 iPhone。如果已经装了商店版，先卸载再去苹果官网下载安装版。

### 4. 打开 iPhone 开发者模式

iPhone 进入 **设置 → 隐私与安全性 → 开发者模式**，打开后按提示重启手机。iOS 16+ 必须做这一步，否则侧载的 App 打不开。

---

## 第一步：把源码传到 GitHub

### 方式 A：用 GitHub 网页上传（最简单，不用装 Git）

1. 登录 GitHub，点右上角 `+` → `New repository`
2. Repository name 填 `clipboard-keyboard`（或任意名字）
3. 选 **Public**，勾选 **Add a README file**，点 `Create repository`
4. 进入仓库页面，点 `Add file` → `Upload files`
5. 把这个文件夹里的**所有文件和子文件夹**全选拖进去（包括 `.github` 隐藏文件夹——在资源管理器里点"查看 → 显示 → 隐藏的项目"才能看到）
6. 点 `Commit changes`

> 注意：`.github` 文件夹必须传上去，里面是自动编译配置。如果传的时候发现 `.github` 不见了，可以点 `Add file` → `Create new file`，路径填 `.github/workflows/build-ipa.yml`，然后把文件内容复制进去。

### 方式 B：用 Git 命令行（推荐，以后改代码方便）

在本文件夹打开 Git Bash 或 PowerShell，执行：

```bash
git init
git add .
git commit -m "initial"
git branch -M main
git remote add origin https://github.com/你的用户名/你的仓库名.git
git push -u origin main
```

以后改了代码，只需：

```bash
git add .
git commit -m "改动说明"
git push
```

---

## 第二步：等待自动编译，下载 IPA

1. 源码推送后，打开仓库页面，点顶部 **Actions** 标签
2. 左侧会看到「编译未签名 IPA」的运行记录，点进去
3. 首次运行需要等 5–8 分钟（Mac 在云端编译）。可以点右侧刷新按钮看进度
4. 编译成功后，页面底部 **Artifacts** 区域会出现 `ClipboardKeyboard-unsigned-IPA`，点击下载
5. 下载得到一个 ZIP，解压后是 `ClipboardKeyboard-unsigned.ipa`

> 如果 Actions 页面显示红色叉号，点进去看日志。常见错误：
> - `brew install xcodegen` 失败 → 网络抖动，点右上角 `Re-run all jobs` 重试
> - 找不到构建产物 → 代码有编译错误，把日志发给我

---

## 第三步：用 Sideloadly 签名安装

1. iPhone 用数据线连上电脑，手机上弹「信任此电脑吗」点**信任**，输入锁屏密码
2. 打开 Sideloadly，应该能看到你的设备信息出现在 `iDevice` 栏
3. 把 `ClipboardKeyboard-unsigned.ipa` **拖进** Sideloadly 的大方框
4. **重要**：确认「Remove app extensions (PlugIns)」之类的选项**没有勾选**——勾了会把键盘扩展删掉，装完就没键盘了
5. 在 `Apple account` 栏输入你的 Apple ID 邮箱，点 `Start`
6. 弹出密码框时输入 Apple ID 密码（如果开了双重认证，这里要输入**App 专用密码**，去 [appleid.apple.com](https://appleid.apple.com) 的「安全」里生成）
7. 等进度条走完，提示 `Installed`

### 手机端收尾

1. iPhone 打开 **设置 → 通用 → VPN 与设备管理**
2. 点你的 Apple ID 对应的开发者描述文件（显示为 `Apple Development: 你的邮箱`）
3. 点**信任**

然后就能在主屏幕上看到「剪贴板」App 了。

---

## 第四步：配置键盘

1. 打开「剪贴板」App，按引导操作
2. **设置 → 通用 → 键盘 → 键盘 → 添加新键盘** → 第三方键盘里选「剪贴板」
3. 点击刚添加的「剪贴板」，**打开「允许完全访问」**
4. 如果读取剪贴板时弹出「允许粘贴」，点允许
5. 在任意输入框长按地球键，切到「剪贴板」键盘

---

## 第五步：7 天续签

免费 Apple ID 签名 7 天后过期，App 会打不开。两个办法：

**办法 A：Sideloadly 自动续签（推荐）**
Sideloadly 自带后台服务，开启后会在到期前自动重新签名，保持网络连通即可。在 Sideloadly 设置里找到 `Auto Refresh`/自动刷新相关选项打开。

**办法 B：手动重签**
每 6 天左右，重复第三步（拖 IPA → 输入 Apple ID → Start）。**在过期前重签可以保留数据**；如果等过期了才重签，需要先卸载 App 再装，数据会清空。

> 收藏数据只存在手机本地。如果需要长期保存，建议把常用内容也在别处备份一份。

---

## 可能遇到的问题

### 键盘里是空的 / 收藏不生效
最大可能是「允许完全访问」没开。回 设置 → 通用 → 键盘 → 键盘 → 剪贴板 检查。

### 设置页显示「键盘共享存储：异常」
说明 Sideloadly 重签时剥离了 App Group 权限——主 App 和键盘扩展无法共享数据。这种情况：
- 先确认签名时没有勾选「移除扩展」
- 尝试换 AltStore 或 SideStore 签名（它们对 App Group 的处理不同）
- 或者用付费开发者账号（$99/年）签名，App Group 一定可用，且签名有效期 1 年

### 安装后打开提示「不受信任的开发者」
回 设置 → 通用 → VPN 与设备管理，信任你的 Apple ID 描述文件。

### 手机找不到 App / 安装失败
- 确认开发者模式已打开
- 确认 Sideloadly 用的是官网版 iTunes 驱动，不是 Microsoft Store 版
- 免费 Apple ID 每个账号最多同时侧载 3 个 App，满了要先删掉别的

### Actions 构建一直转圈
公开仓库理论上不限量，但 GitHub 偶尔排队。等一会儿或点 `Re-run all jobs`。

---

## 附：Mac 用户更简单的路

如果你后来有 Mac，可以直接跳过高云编译和 Sideloadly：

```bash
bash setup.sh
```

然后打开生成的 Xcode 工程，选自己的 Apple ID 作为 Team，按 `Cmd+R` 直接装到手机。能断点调试，迭代快得多。
