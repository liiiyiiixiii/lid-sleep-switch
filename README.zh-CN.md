<p align="center"><img src="docs/images/app-icon.png" width="128" alt="合盖休眠开关:屏幕里有一轮弯月的笔记本电脑"></p>

<h1 align="center">合盖休眠开关</h1>

<p align="center"><b>macOS 上「合盖是否休眠」的一键开关。</b><br>
不常驻后台、不改 sudoers、无第三方运行时依赖。</p>

<p align="center">
  <a href="https://github.com/liiiyiiixiii/lid-sleep-switch/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/liiiyiiixiii/lid-sleep-switch/actions/workflows/ci.yml/badge.svg"></a>
  <a href="https://github.com/liiiyiiixiii/lid-sleep-switch/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/liiiyiiixiii/lid-sleep-switch"></a>
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-blue.svg"></a>
  <img alt="Platform: macOS 13+" src="https://img.shields.io/badge/platform-macOS%2013%2B-lightgrey">
  <img alt="Swift 6" src="https://img.shields.io/badge/swift-6.0-orange">
</p>

<p align="center"><a href="README.md">English</a> · <strong>简体中文</strong></p>

![面板显示默认的「合盖自动休眠」](docs/images/panel-zh-dark.png)

## 为什么做这个

macOS 没有「合盖后继续运行」的开关,唯一的口子是
`sudo pmset -a disablesleep 1`;关掉之后又常常忘记改回来。这个小 App 把它包成
一个原生面板:

| 模式 | 合盖之后 | 底层设置 |
| --- | --- | --- |
| **合盖自动休眠**(默认) | Mac 进入睡眠 | `sudo pmset -a disablesleep 0` |
| **合盖不休眠** | 屏幕熄灭,系统继续运行 | `sudo pmset -a disablesleep 1` |

适合长时间下载、代理/隧道、远程会话,或者必须撑过合盖的 agent 任务;用完点一下
就回到默认,不用再记命令。

## 功能

- **原生、轻量**:AppKit 面板,不是 Electron;没有后台守护进程、没有菜单栏常驻、
  不随登录启动——只在窗口打开时运行。
- **状态永远真实**:每次打开面板都重新读取 `pmset -g`,不会显示过期的开关状态。
- **授权方式正规**:每次切换走 macOS 原生授权框(Touch ID 或登录密码);
  不保存密码,也不添加 `/etc/sudoers` 规则。
- **双语界面**:English / 简体中文,跟随系统语言;跟随系统深浅色外观。
- **通用二进制**:Apple silicon + Intel 合一,以 DMG 分发。
- **可验证**:零依赖检查器覆盖解析、命令构造、错误映射、CLI 与本地化文件;
  CI 会构建并冒烟测试 app bundle。

## 安装

### 下载安装包

到 [Releases](https://github.com/liiiyiiixiii/lid-sleep-switch/releases/latest)
下载最新 DMG,打开后把 **Lid Sleep Switch / 合盖休眠开关** 拖进「应用程序」。

构建产物是 ad-hoc 签名、未公证(没有付费 Apple 开发者账号),首次打开可能被
Gatekeeper 提示。右键点击 App 选「打开」,或在终端执行:

```bash
xattr -dr com.apple.quarantine "/Applications/Lid Sleep Switch.app"
```

### 从源码构建

需要 macOS 13 或更高版本,以及 Swift 6 工具链(Xcode 16 或 Command Line Tools)。

```bash
git clone https://github.com/liiiyiiixiii/lid-sleep-switch.git
cd lid-sleep-switch

make app          # 生成 dist/Lid Sleep Switch.app(通用二进制)
make install      # 可选:安装到 /Applications
make dmg          # 可选:生成 dist/LidSleepSwitch-<版本>.dmg 和 SHA-256
```

## 使用

双击 App,看一眼当前模式,点开关,Touch ID 确认。窗口就是这个 App 的全部:
`Esc` 或 `⌘W` 关闭即可。

![面板显示「合盖不休眠」](docs/images/panel-zh-awake-dark.png)

界面跟随系统语言与深浅色外观:

<p align="center">
  <img src="docs/images/panel-zh-light.png" width="420" alt="浅色外观下的同一个面板">
</p>

### 命令行

App bundle 里带了一个只读 CLI,方便写脚本和排查问题:

```bash
APP="/Applications/Lid Sleep Switch.app/Contents/MacOS/LidSleepSwitch"

"$APP" --print-state   # enabled  -> 合盖自动休眠(默认)
                       # disabled -> 合盖不休眠
"$APP" --version
"$APP" --help
```

`--print-state` 只读取状态,不会弹出授权框。

## 实现原理

1. 面板打开时执行 `pmset -g`,查找 `SleepDisabled 1` 标志。
2. 点击开关时执行:

   ```text
   osascript -e 'do shell script "/usr/bin/pmset -a disablesleep <0|1>" with administrator privileges'
   ```

3. macOS 弹出授权框,`pmset` 生效,面板重新读取状态。

机制就这么简单:没有特权 helper、没有 LaunchDaemon、不保存凭据、不访问网络。

### 不会影响的东西

- 其他防睡眠断言(`caffeinate`、远程桌面、音视频 App 等)不受影响,
  `pmset -g` 里仍会显示 “sleep prevented by …”。
- 该标志是系统级(`pmset -a`),电池和电源适配器都生效。
- 「合盖不休眠」同时也会禁用*空闲*睡眠,不只是合盖;如果合盖放进包里,注意
  发热和耗电,用完切回默认。

## 常见问题

| 现象 | 处理 |
| --- | --- |
| 提示「Apple 无法检查其是否包含恶意软件」 | 右键 →「打开」,或 `xattr -dr com.apple.quarantine <app>` |
| 开关弹回,并出现红色提示 | 授权框被取消了;再切一次并确认授权 |
| 面板提示「无法读取电源状态」 | 在终端执行 `pmset -g`,确认命令本身可用 |
| 状态看起来不对 | 关闭窗口再打开,App 每次打开都会重新读取 `pmset -g` |
| 不用 App 想恢复默认 | `sudo pmset -a disablesleep 0` |

## 开发

```text
Package.swift             SwiftPM 清单(macOS 13+,Swift 6)
Sources/LidSleepCore/     纯逻辑:pmset 解析、提权命令、CLI 解析
Sources/LidSleepSwitch/   AppKit 界面:面板、菜单、本地化资源
Tests/LidSleepChecks/     零依赖检查器(只装 Command Line Tools 也能跑)
scripts/build-app.sh      通用 .app 组装 + ad-hoc 签名
scripts/make-dmg.sh       拖拽安装 DMG + SHA-256
Tools/make_icon.py        图标生成(Pillow;仅改图标时需要)
packaging/                Info.plist 模板
```

```bash
make test     # 运行检查器
make app      # 构建 dist/Lid Sleep Switch.app(arm64 + x86_64)
make dmg      # 打包 DMG
make format   # swift-format,4 空格缩进,100 列
make lint
make help     # 查看全部目标
```

检查器是刻意不用 XCTest 的:XCTest 需要完整 Xcode,而这里只装 Command Line
Tools 就能跑。它覆盖 `pmset` 解析、命令构造、错误映射、CLI 解析、`VERSION` 文件、
`packaging/Info.plist.template`,以及本地化文件的完整性。

### 本地化

- 文案:`Sources/LidSleepSwitch/Resources/{en,zh-Hans}.lproj/Localizable.strings`
- Key:`Sources/LidSleepCore/L10nKey.swift`(英文兜底写在这里)
- `InfoPlist.strings` 负责 Finder 里显示的 App 名称

新增文案时要同时改 key 枚举和两份 `.strings`;缺失、空值、重复、未翻译或未知
key 都会让 `make test` 失败。

## 参与贡献

欢迎提交贡献,见 [CONTRIBUTING.md](CONTRIBUTING.md);请先阅读
[CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md),安全问题请按
[SECURITY.md](SECURITY.md) 私密报告。[CHANGELOG.md](CHANGELOG.md) 记录每个版本。

## 许可证

[MIT](LICENSE) © 2026 liiiyiiixiii.
