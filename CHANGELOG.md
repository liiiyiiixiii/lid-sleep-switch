# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

<!--
Add new entries here under the appropriate heading: Added, Changed, Deprecated,
Removed, Fixed, or Security.
-->

## [1.0.0] - 2026-12-14

### Added

- Native macOS app (Swift 6 and AppKit) that switches between sleeping on lid
  close and staying awake on lid close, backed by
  `pmset -a disablesleep 0/1`.
- One-click switch that displays the current mode.
- English and Simplified Chinese user interface.
- Command-line options: `--print-state`, `--version`, and `--help`.
- Universal binary for Apple silicon and Intel Macs, requiring macOS 13 or
  later, distributed as a DMG.
- Swift Package Manager based build with `make` shortcuts for building
  (`make app`), testing (`make test`), packaging (`make dmg`), installing
  (`make install`), formatting (`make format`, `make lint`), and cleaning
  (`make clean`).
- Continuous integration that builds the package, runs the checks, and builds
  and smoke-tests the universal app bundle; releases are cut from `v*` tags,
  which build and publish the DMG with a SHA-256 checksum.
