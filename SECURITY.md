# Security Policy

## Supported versions

Lid Sleep Switch is developed as a 1.x series. Security fixes are provided for
the latest 1.x release.

| Version | Supported |
| --- | --- |
| 1.x (latest release) | Yes |
| Older versions | No |

## Reporting a vulnerability

Please **do not** report security vulnerabilities through public GitHub issues,
discussions, or pull requests.

Report them privately through GitHub Security Advisories:

1. Open the repository's [Security tab](https://github.com/liiiiyiiixiii/lid-sleep-switch/security).
2. Click **Report a vulnerability** and fill in the private advisory form.

If you cannot use Security Advisories, contact the maintainer
[@liiiiyiiixiii](https://github.com/liiiiyiiixiii) privately on GitHub.

Please include:

- a description of the vulnerability and its potential impact;
- steps to reproduce, or a proof of concept;
- the app version (`--version`, or the release/DMG name) and, for source builds,
  the contents of `VERSION`;
- your macOS version and Mac architecture (Apple silicon or Intel);
- any relevant configuration or command output, such as
  `pmset -g | grep SleepDisabled`;
- a suggested fix or mitigation, if you have one.

## What to expect

- Reports are handled on a best-effort basis. The maintainer will acknowledge
  your report as soon as possible and keep you informed of the investigation.
- Please do not disclose the issue publicly until a fix has been released or the
  maintainer has confirmed a disclosure date.

## Scope

Lid Sleep Switch runs locally as a regular macOS application. The main
security-relevant behavior is that it requests administrator authorization to
change a system power-management setting with `pmset`; it does not store your
administrator password.

In scope:

- vulnerabilities in the app's source code, build scripts, release artifacts, or
  packaging;
- ways to make the app run with elevated privileges without the expected macOS
  authorization prompt;
- unintended changes to system settings beyond the documented
  `pmset -a disablesleep` behavior.

Out of scope:

- vulnerabilities in macOS itself, `pmset`, or `osascript` (please report these
  to Apple);
- attacks that require physical access to an unlocked Mac or an
  already-compromised account;
- social engineering.
