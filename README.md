<p align="center">
  <img src="assets/nightsuite-logo.png" alt="NightSuite" width="140" />
</p>

<h1 align="center">NightSuite · 夜间模式双扩展</h1>

<p align="center">一弯明月对应「反色暗夜」，一缕暖阳对应「暖色夜览」—— 两个 Safari Web Extension，本地编译即可使用。</p>

两个独立的 Safari Web Extension：

| 目录 | 定位 | 核心效果 |
|---|---|---|
| `NightSuite/DarkInvert Extension/` | 全局反色夜间模式 | 网页整体反色，图片/视频二次反色；可调亮度、对比度、反色强度；站点白名单 |
| `NightSuite/WarmNight Extension/` | 暖色夜览 | 不反色，叠加暖黄/琥珀滤镜；可按时间段自动切换冷暖色温；可调暖色强度、亮度、蒙层 |

## 目录结构

```
safari-night-extensions/
└── NightSuite/
    ├── NightSuite macOS/                 # 容器 App 壳（Swift 源码 + Storyboard）
    │   ├── AppDelegate.swift
    │   ├── main.swift
    │   ├── Info.plist
    │   └── Main.storyboard
    ├── DarkInvert Extension/             # 反色扩展（资源 + Handler）
    │   ├── manifest.json
    │   ├── content.js / content.css
    │   ├── background/background.js
    │   ├── popup/ (html/css/js)
    │   ├── icons/
    │   ├── DarkInvertExtensionHandler.swift
    │   └── Info.plist
    └── WarmNight Extension/              # 暖色扩展（资源 + Handler）
        ├── manifest.json
        ├── content.js / content.css
        ├── background/background.js
        ├── popup/
        ├── icons/
        ├── WarmNightExtensionHandler.swift
        └── Info.plist
```

偏好存在 `chrome.storage.sync`，两个扩展互不干扰，可同时启用。

---

## 一、macOS Safari 本地加载

### 1. 打开 Safari 开发者模式

1. Safari 菜单栏 → **Safari → 设置 → 高级**
2. 勾选「**在菜单栏中显示开发菜单**」
3. 菜单栏出现「**开发**」→ 打开 → 勾选「**允许未签名的扩展**」（Developer Extras）

### 2. 用 Xcode 模板创建壳工程（一次性）

Safari 不能直接从 `manifest.json` 目录加载网页扩展，需要一个 Xcode 工程把扩展包进 `.appex`：

1. 打开 Xcode → **File → New → Project**
2. 选 **MultiPlatform → Application → Safari Extension App**，产品名填 `NightSuite`，语言选 Swift，创建
3. 模板默认是「主 App + 一个 Extension Target」。第二个扩展需要再加一个 Target：
   - **File → New → Target** → 选 **macOS → Safari Extension**（App Extension），命名 `WarmNightExtension`
4. 把本仓库 `NightSuite/` 下三个目录的内容，分别对应拖进 Xcode 工程：

   | 仓库目录 | 拖入 Xcode 位置 |
   |---|---|
   | `NightSuite macOS/` | 主 App Target（替换模板自带 AppDelegate / Storyboard / Info.plist） |
   | `DarkInvert Extension/` | 第一个 Extension Target 的 Resources 分组；`DarkInvertExtensionHandler.swift` 归到 Sources |
   | `WarmNight Extension/` | 第二个 Extension Target 的 Resources 分组；`WarmNightExtensionHandler.swift` 归到 Sources |

   拖拽时勾选 **Copy items if needed**；`manifest.json`、`content.js/css`、`popup/`、`background/`、`icons/` 全部作为 Resources 加入对应扩展 Target。

5. 主 App Target 的 **Embed App Extensions** 阶段会自动把两个 `.appex` 嵌进 `NightSuite.app`（模板默认行为）。
6. 选 **My Mac**，▶️ 运行；首次启动在 Safari **设置 → 扩展** 中勾选两个扩展。

> 想先零打包验证脚本逻辑：Chrome/Edge 打开 `chrome://extensions` → 开启开发者模式 →「加载已解压的扩展程序」，选 `DarkInvert Extension/` 或 `WarmNight Extension/` 目录。content script / popup 逻辑与 Safari 基本一致，`chrome.*` API 在 Safari Web Extension 下同样可用。
>
> 注意：官方 Google Chrome 出于策略限制，命令行 `--load-extension` 会被忽略，需在 `chrome://extensions` 页面手动点「加载已解压的扩展程序」。

### 3. 调试

- **页面脚本**：Safari 菜单栏 → 开发 → 对应网页 → 打开 Web Inspector，Console 看 `content.js` 日志
- **popup 页面**：在扩展图标上右键 → 检查弹出内容（Web Inspector）
- **background**：开发菜单 → 扩展 → 选中对应 Service Worker

---

## 二、iOS / iPadOS 调试

### 方式 A：模拟器（推荐先跑通）

1. Xcode 新建 **iOS App**，内嵌一个 **Safari Extension Target**（模板选 Safari Extension）
2. 把对应扩展目录（`DarkInvert Extension/` 或 `WarmNight Extension/`）的资源拷进该 Target
3. 选 iOS 模拟器，▶️ 运行安装容器 App
4. 模拟器里 **设置 → Safari → 扩展**，允许该扩展
5. Safari 打开任意网页，地址栏扩展图标里启用

### 方式 B：真机

1. iPhone/iPad 与 Mac 同一 Apple ID，Xcode 登录开发者账号（免费账号即可本机调试）
2. 真机插线 / 无线连接，Xcode 选真机作为目标
3. 运行后在设备 **设置 → Safari → 扩展** 中启用
4. Web Inspector 调试：Mac Safari 开发菜单 → 选中真机上的页面

---

## 三、后续打包 / 上架（暂不做）

调试满意后再走：

1. Xcode 工程 Archive，签名导出 `.app`（macOS）或 `.ipa`（iOS）
2. 上架 App Store 需要开发者账号（$99/年）；本地长期使用可直接保留签名后的 App
3. 两个扩展已合并在一个容器 App 里的两个 Extension Target，便于统一管理

## 四、已知边界

- 只能改网页内容，不能改 Safari 原生 UI（地址栏、标签栏颜色）
- 反色方案对深色背景站点可能偏亮，可用白名单排除
- 视频/图片二次反色已默认开启；个别 `<picture>`、背景图场景可能仍需微调选择器
- `mix-blend-mode` 蒙层在少数复杂排版页面可能被遮挡，可在 popup 里降低「暖色蒙层」强度

## 五、Xcode 工程（已可编译并被 Safari 识别）

工程由 **XcodeGen** 根据 `NightSuite/project.yml` 生成，已通过命令行编译并在真实 Safari 的「设置 → 扩展」列表中被识别：

- 3 个 Target：`NightSuite`（容器 App）+ `DarkInvertExtension` + `WarmNightExtension`
- 两个 `.appex` 自动嵌入 `NightSuite.app/Contents/PlugIns`
- 产物目录结构与 `manifest.json` 引用路径一致

重新生成 / 编译命令（手动指定本机 Apple Development 身份，避免命令行自动签名拉取描述文件失败）：

```bash
cd NightSuite
/opt/homebrew/bin/xcodegen generate
/Applications/Xcode.app/Contents/Developer/usr/bin/xcodebuild \
  -project NightSuite.xcodeproj -scheme NightSuite -configuration Debug \
  -destination 'platform=macOS' \
  CODE_SIGN_IDENTITY="Apple Development: Cheng Jiang (28MLGZ54B8)" CODE_SIGN_STYLE=Manual
```

编译产物位于 `~/Library/Developer/Xcode/DerivedData/NightSuite-*/Build/Products/Debug/NightSuite.app`，直接 `open` 启动容器 App 后，到 Safari「设置 → 扩展」勾选即可。

> 签名要点：本项目 App / 两个 appex 的 `CFBundleIdentifier` 必须在各自 `Info.plist` 中显式写出（不能只靠工程设置），否则 `embeddedBinaryValidationUtility` 会判「嵌入式二进制 bundle id 未以父 App 为前缀」而构建失败；本机开发证书团队标识为 `M3A6LK593A`，证书名称后缀括号内为 `28MLGZ54B8`。

## 六、公共逻辑与目录约定

两边完全一致的工具函数集中在 `shared/nightsuite-common.js`，随两个扩展资源分别打包：

- 白名单归一化、宿主判断、白名单命中
- 数值钳制（0–100）、24h 时间格式校验与分钟换算
- 状态变更消息广播、读取当前标签页宿主

两个 Target 只保留各自滤镜相关的私有状态与逻辑，避免两份骨架长期漂移。`content.js` 与 `popup.js` 通过 `NightSuiteCommon` 命名空间引用公共方法。

## 七、完整性校验

`NightSuite/verify-extensions.py` 一键检查两个扩展（含共享脚本）：manifest 必备字段、引用文件是否存在、本地化 JSON、JS 语法（需本机有 node）。

```bash
cd NightSuite
python3 verify-extensions.py
```

### 本地测试页

`NightSuite/test-page/index.html` 含文字、彩色色块、卡片、表格和图形占位，便于加载扩展后对比效果：

```bash
cd NightSuite/test-page
python3 -m http.server 8080
# 浏览器打开 http://localhost:8080/
```

## 八、App Store 上架清单

当前打包形态：**一个容器 App 内嵌两个独立 Safari Web Extension Target**（苹果推荐方式），一次归档、一次审核，两个扩展随 App 一起分发到 macOS / iOS / iPadOS。

上架前核对：

- [ ] 容器 App 说明页已清晰披露内含 **Dark Invert**（反色）与 **Warm Night**（暖色）两个扩展及其作用
- [ ] 扩展内不含广告、外链营销、内购项目（审核指南：扩展不得包含 marketing / advertising / IAP）
- [ ] 三个 `Info.plist` 均填写 `CFBundleShortVersionString` / `CFBundleVersion`，App 与两个 appex 版本号一致
- [ ] 扩展权限与设置入口可在 App 或 Safari 设置中看到；iOS/iPadOS 上权限提示可触达
- [ ] 在 Xcode 中登录开发者账号，Archive 后通过 App Store Connect 上传；本地 Debug 签名不用于上架
- [ ] 产品页截图覆盖反色、暖色两种效果；描述写明「两个独立模式可分别启用」

> 合规依据：App 审核指南要求托管扩展的 App 清楚披露可用扩展、扩展本身不含营销/广告/内购；跨平台扩展建议作为同一产品统一分发。

## 九、当前验证状态

- ✅ 两个 `manifest.json` JSON 合法；含共享脚本在内的 JS 文件 `node --check` 语法通过
- ✅ 中英文本地化 `_locales/zh_CN`、`_locales/en` 齐全，占位符 `__MSG_extName__` / `__MSG_extDesc__` 已对应
- ✅ 图标为月亮（反色）/ 太阳（暖色）矢量风格 PNG，48/96 两档
- ✅ 命令行 `xcodebuild` 编译成功，App + 两个 appex 均以本机 Apple Development 身份签名（团队 `M3A6LK593A`）
- ✅ 容器 App 内置说明窗口与「打开 Safari 扩展设置」入口，可正常启动不崩溃
- ✅ Safari「设置 → 扩展」已识别出 **Dark Invert**（反色）与 **Warm Night**（暖色）两项
- ⏳ 上架前需在 Xcode GUI 登录开发者账号并 Archive 上传；本机命令行环境存在 CoreDevice 插件符号缺失、CoreSimulator 版本过旧告警，属环境插件问题，不影响 macOS 编译打包；iOS/iPadOS 真机或模拟器调试需在 Xcode GUI 连接设备后运行
