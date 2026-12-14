# Contributing to Lid Sleep Switch

Thank you for your interest in improving **Lid Sleep Switch** (合盖休眠开关). This document explains how to set up the project, run the checks, and submit changes.

By participating in this project, you agree to follow the [Code of Conduct](CODE_OF_CONDUCT.md).

## Project overview

Lid Sleep Switch is a small native macOS app that toggles how the Mac behaves when the lid is closed:

| Mode | Lid-close behavior | Underlying setting |
| --- | --- | --- |
| Sleep on lid close (default) | The Mac goes to sleep | `pmset -a disablesleep 0` |
| Stay awake on lid close | The display turns off, but the Mac keeps running | `pmset -a disablesleep 1` |

The app is built with Swift 6 and AppKit using Swift Package Manager. It has no third-party runtime dependencies, requires macOS 13 or later, and ships as a universal binary (Apple silicon and Intel) in a DMG. The user interface is available in English and Simplified Chinese. Changing the power-management setting requires administrator authorization, which macOS requests through its standard system prompt.

## Ways to contribute

- **Report a bug** — open a [bug report](https://github.com/liiiiyiiixiii/lid-sleep-switch/issues/new?template=bug_report.yml).
- **Suggest an improvement** — open a [feature request](https://github.com/liiiiyiiixiii/lid-sleep-switch/issues/new?template=feature_request.yml).
- **Improve documentation** — fixes to wording, examples, and explanations are welcome.
- **Submit code** — see [Getting started](#getting-started) and [Pull requests](#pull-requests).
- **Report a security vulnerability** — please do not open a public issue; follow [SECURITY.md](SECURITY.md).

## Requirements

- macOS 13 or later, to run the app.
- The Swift 6 toolchain with the macOS SDK, installed with Xcode or the Xcode Command Line Tools (`xcode-select --install`). The checks runner does not require a full Xcode installation.
- `xcrun swift-format` for formatting and linting; it is bundled with the Swift 6.3 toolchain.
- `make` for the convenience targets below.

## Getting started

1. Fork the repository and clone your fork:

   ```bash
   git clone https://github.com/<your-username>/lid-sleep-switch.git
   cd lid-sleep-switch
   ```

2. Build the app bundle into `dist/`:

   ```bash
   make app
   ```

3. Run the checks:

   ```bash
   make test
   ```

If you prefer to invoke Swift Package Manager directly:

```bash
swift build -c release
swift run LidSleepChecks
```

## Common commands

| Command | Description |
| --- | --- |
| `make app` | Builds the universal `dist/Lid Sleep Switch.app` bundle (Apple silicon and Intel). |
| `make test` | Runs the checks with `swift run LidSleepChecks` (alias: `make checks`). |
| `make dmg` | Packages `dist/Lid Sleep Switch.app` into `dist/LidSleepSwitch-<version>.dmg` with a SHA-256 checksum. |
| `make install` | Installs the built app into `/Applications`. |
| `make format` | Formats the source code with `xcrun swift-format`. |
| `make lint` | Verifies formatting with `xcrun swift-format` without changing files. |
| `make clean` | Removes build artifacts. |

The Makefile also provides `make build`, `make run`, `make smoke`, `make install-desktop`, `make icon`, and `make release`. Run `make` or `make help` to list all targets.

## Command-line interface

Besides the window, the executable provides read-only command-line options. For the built app bundle:

```bash
"dist/Lid Sleep Switch.app/Contents/MacOS/LidSleepSwitch" --print-state   # print "enabled" or "disabled" and exit
"dist/Lid Sleep Switch.app/Contents/MacOS/LidSleepSwitch" --version       # print the app version and exit
"dist/Lid Sleep Switch.app/Contents/MacOS/LidSleepSwitch" --help          # print usage and exit
```

When running from source (`swift run LidSleepSwitch <option>`), the same options are available. These options do not request administrator authorization. `--print-state` prints the current mode without changing it, which is useful when filing a bug report.

## Versioning

The `VERSION` file at the repository root is the single source of truth for the app version. The version reported by the app (`--version`) and included in release artifacts is derived from it. When the executable runs outside an app bundle (for example with `swift run`), `--version` prints `dev` because the bundle metadata is unavailable. Do not bump `VERSION` in a regular pull request; the version is set as part of the release process.

## Localization

The UI ships in English and Simplified Chinese. When you add or change a user-facing string, update all of the following:

1. `Sources/LidSleepCore/L10nKey.swift` — the key enum and the English fallback copy.
2. `Sources/LidSleepSwitch/L10n.swift` — the lookup helper (normally unchanged).
3. `Sources/LidSleepSwitch/Resources/en.lproj/Localizable.strings` — English strings.
4. `Sources/LidSleepSwitch/Resources/zh-Hans.lproj/Localizable.strings` — Simplified Chinese strings.

Then run `make test`. The checks include a localization audit that fails when a key is missing from or unknown to a language file, when a key is duplicated or its value is empty, or when a Chinese string still matches the English one. Please verify UI changes in both languages. The localized app name lives in `InfoPlist.strings` in the same `.lproj` folders; update it if you change `app.name`.

## Code style

- Format with `make format` before committing; `make lint` must pass.
- The project uses `xcrun swift-format` (bundled with the Swift 6.3 toolchain) with the repository's `.swift-format` configuration.
- Indent with 4 spaces.
- Do not add third-party runtime dependencies.
- Keep the app small and focused: it is a single-purpose utility that does not run in the background.

## Commit messages

Conventional Commits are recommended, for example:

```text
feat: add --print-state option
fix: refresh the switch after a cancelled authorization
docs: clarify first-run steps
```

Keep each commit focused on one logical change and write the subject line in the imperative mood.

## Pull requests

1. Create a topic branch from `main` and make your changes there.
2. Run `make format`, `make lint`, and `make test` locally and make sure they pass.
3. Update the documentation if behavior or setup changed, and add a `CHANGELOG.md` entry under `Unreleased` for user-visible changes.
4. Open a pull request and fill in the template. Link related issues with `Closes #<number>`.
5. For UI changes, include before/after screenshots in both English and Simplified Chinese.
6. CI (`.github/workflows/ci.yml`) runs on pull requests and on pushes to `main`: it builds the package, runs the checks, builds the universal app bundle, smoke-tests the bundled CLI, and uploads the app artifact. All checks must pass before a change is merged.

Releases are cut by pushing a `v*` tag. The release workflow (`.github/workflows/release.yml`) verifies that `VERSION` matches the tag, runs the checks, builds the universal app and DMG, and publishes the GitHub release with the DMG and its SHA-256 checksum.

## Questions

If something in this guide is unclear, open a feature request with your question or contact the maintainer [@liiiiyiiixiii](https://github.com/liiiiyiiixiii) on GitHub.

## License

By contributing, you agree that your contributions are licensed under the MIT License.
