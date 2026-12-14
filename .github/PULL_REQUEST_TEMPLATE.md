## Summary

<!-- Describe the change and why it is needed. -->

## Type of change

<!-- Put an `x` in the boxes that apply. -->

- [ ] Bug fix
- [ ] New feature
- [ ] Documentation update
- [ ] Refactor or internal change (no user-visible behavior)
- [ ] Build, CI, or packaging change
- [ ] Other (please describe)

## How tested

<!-- Describe how you verified the change, including commands and manual tests. -->

Commands run:

- [ ] `make format`
- [ ] `make lint`
- [ ] `make test` (or `swift run LidSleepChecks`)
- [ ] `swift build -c release`

Manual testing notes (macOS version, Apple silicon or Intel, languages checked):

## Checklist

- [ ] The build and checks pass locally (`swift build -c release`, `make test`).
- [ ] Formatting and lint pass (`make format`, `make lint`).
- [ ] Documentation is updated, and `CHANGELOG.md` has an entry under `Unreleased` for user-visible changes.
- [ ] UI changes include before/after screenshots.
- [ ] If user-facing strings changed: `Sources/LidSleepCore/L10nKey.swift` and both `Localizable.strings` files are updated, and the localization checks pass.

## Related issues

<!-- Link related issues, for example: Closes #123, Fixes #456 -->
