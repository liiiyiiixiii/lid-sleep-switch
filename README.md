<p align="center"><img src="docs/images/app-icon.png" width="128" alt="Lid Sleep Switch: a laptop showing a crescent moon"></p>

<h1 align="center">Lid Sleep Switch</h1>

<p align="center"><b>A one-click switch for “sleep on lid close” on macOS.</b><br>
No daemon. No sudoers edits. No third-party runtime dependencies.</p>

<p align="center">
  <a href="https://github.com/liiiyiiixiii/lid-sleep-switch/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/liiiyiiixiii/lid-sleep-switch/actions/workflows/ci.yml/badge.svg"></a>
  <a href="https://github.com/liiiyiiixiii/lid-sleep-switch/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/liiiyiiixiii/lid-sleep-switch"></a>
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-blue.svg"></a>
  <img alt="Platform: macOS 13+" src="https://img.shields.io/badge/platform-macOS%2013%2B-lightgrey">
  <img alt="Swift 6" src="https://img.shields.io/badge/swift-6.0-orange">
</p>

<p align="center"><strong>English</strong> · <a href="README.zh-CN.md">简体中文</a></p>

![The panel showing "Sleep on lid close", the macOS default](docs/images/panel-en-dark.png)

## Why

macOS has no switch for “keep running when the lid is closed”. The only knob is
`sudo pmset -a disablesleep 1`, which is easy to forget to turn back off. This
app wraps that flag in a tiny native panel:

| Mode | When the lid closes | Under the hood |
| --- | --- | --- |
| **Sleep on lid close** (default) | The Mac sleeps | `sudo pmset -a disablesleep 0` |
| **Stay awake with lid closed** | Display off, Mac keeps running | `sudo pmset -a disablesleep 1` |

Useful for long downloads, proxies and tunnels, remote sessions, or agent jobs
that must survive a closed lid — and then one click brings the default back.

## Features

- **Native and tiny.** An AppKit panel, not an Electron app. No background
  daemon, no menu-bar agent, no launch-at-login — the app only runs while its
  window is open.
- **Always truthful.** The mode is re-read from `pmset -g` every time the panel
  opens, so it can never show a stale toggle state.
- **Authorization done right.** Changes go through the macOS authorization
  sheet (Touch ID or login password). No passwords are stored and no
  `/etc/sudoers` rule is added.
- **Bilingual.** English and Simplified Chinese, following the system language
  and appearance (light/dark).
- **Universal.** Apple silicon + Intel in one binary, shipped as a DMG.
- **Verifiable.** Dependency-free checks cover the parsing/command/CLI logic
  and audit the localization files; CI builds and smoke-tests the bundle.

## Install

### Download

Grab the latest DMG from [Releases](https://github.com/liiiyiiixiii/lid-sleep-switch/releases/latest),
open it and drag **Lid Sleep Switch** into *Applications*.

The build is ad-hoc signed, not notarized (no paid Apple Developer account), so
macOS may warn on first launch. Right-click the app and choose **Open**, or run:

```bash
xattr -dr com.apple.quarantine "/Applications/Lid Sleep Switch.app"
```

### Build from source

Requirements: macOS 13 or later plus a Swift 6 toolchain (Xcode 16, or the
Command Line Tools).

```bash
git clone https://github.com/liiiyiiixiii/lid-sleep-switch.git
cd lid-sleep-switch

make app          # -> dist/Lid Sleep Switch.app (universal)
make install      # optional: copy into /Applications
make dmg          # optional: dist/LidSleepSwitch-<version>.dmg + SHA-256
```

## Usage

Double-click the app, check the current mode, flip the switch, approve with
Touch ID. The window *is* the app: `Esc` or `⌘W` closes it.

![The panel showing "Stay awake with lid closed"](docs/images/panel-en-awake-dark.png)

It follows the system language and appearance:

<p align="center">
  <img src="docs/images/panel-en-light.png" width="420" alt="The same panel in light appearance">
</p>

### Command line

The bundle ships a small read-only CLI, handy for scripts and diagnostics:

```bash
APP="/Applications/Lid Sleep Switch.app/Contents/MacOS/LidSleepSwitch"

"$APP" --print-state   # enabled  -> sleep on lid close (default)
                       # disabled -> stays awake with the lid closed
"$APP" --version
"$APP" --help
```

`--print-state` never triggers an authorization prompt.

## How it works

1. On open, the panel runs `pmset -g` and looks for the `SleepDisabled 1` flag.
2. Flipping the switch runs:

   ```text
   osascript -e 'do shell script "/usr/bin/pmset -a disablesleep <0|1>" with administrator privileges'
   ```

3. macOS shows its authorization sheet, `pmset` applies the change, and the
   panel re-reads the state.

That is the whole mechanism. There is no privileged helper, no LaunchDaemon, no
persisted credential and no network access.

### What it does *not* touch

- Other sleep assertions — `caffeinate`, remote-desktop agents, audio/video
  apps — are left alone; `pmset -g` still lists them under
  “sleep prevented by …”.
- The flag is system-wide (`pmset -a`), covering both battery and AC power.
- “Stay awake” also disables *idle* sleep, not just lid-close sleep: expect
  battery drain and heat if the Mac spends time in a bag. Switch back when done.

## Troubleshooting

| Symptom | Fix |
| --- | --- |
| “Apple cannot check it for malicious software” | Right-click → **Open**, or `xattr -dr com.apple.quarantine <app>` |
| The switch flips back and a red message appears | The authorization sheet was dismissed — flip it again and approve |
| The panel says “Can't read power settings” | Run `pmset -g` in Terminal to confirm the command works on this machine |
| The mode looks out of date | Close and reopen the window; the app re-reads `pmset -g` on open |
| I want to restore the default without the app | `sudo pmset -a disablesleep 0` |

## Development

```text
Package.swift             SwiftPM manifest (macOS 13+, Swift 6)
Sources/LidSleepCore/     Pure logic: pmset parsing, privileged command, CLI parsing
Sources/LidSleepSwitch/   AppKit app: panel, menu, localized resources
Tests/LidSleepChecks/     Dependency-free checks (run with Command Line Tools only)
scripts/build-app.sh      Universal .app assembly + ad-hoc signing
scripts/make-dmg.sh       Drag-to-install DMG + SHA-256
Tools/make_icon.py        Icon generator (Pillow; only needed for artwork changes)
packaging/                Info.plist template
```

```bash
make test     # run the checks runner
make app      # build dist/Lid Sleep Switch.app (arm64 + x86_64)
make dmg      # package the app into a DMG
make format   # swift-format, 4-space indent, 100 columns
make lint
make help     # all targets
```

The checks runner exists on purpose: XCTest needs a full Xcode installation,
while these checks run with the Command Line Tools alone. They validate the
`pmset` parser, command construction, error mapping, CLI parsing, the `VERSION`
file, `packaging/Info.plist.template`, and the localization files.

### Localization

- Copy lives in `Sources/LidSleepSwitch/Resources/{en,zh-Hans}.lproj/Localizable.strings`.
- Keys live in `Sources/LidSleepCore/L10nKey.swift` (with English fallbacks).
- `InfoPlist.strings` localizes the app name shown by Finder.

When you add a string, update the key enum and both `.strings` files.
`make test` fails if a translation is missing, empty, duplicated, untranslated
or unknown.

## Contributing

Contributions are welcome — see [CONTRIBUTING.md](CONTRIBUTING.md). Please read
the [Code of Conduct](CODE_OF_CONDUCT.md), and report security issues per
[SECURITY.md](SECURITY.md). [CHANGELOG.md](CHANGELOG.md) tracks every release.

## License

[MIT](LICENSE) © 2026 liiiyiiixiii.
