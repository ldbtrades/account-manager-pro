<div align="center">

<p><img src="assets/account-manager-pro.png" alt="Account Manager Pro application icon" width="112"></p>

# Account Manager Pro

**A Windows desktop workspace for account entries, browser profiles and controlled launches.**

Manage separate browser profiles, check connection state, organize account activity and run queued tasks from one Windows application.

[**View the 6.5.18 release candidate**](https://github.com/ldbtrades/account-manager-pro/releases/tag/v6.5.18) · [Installation guide](INSTALLATION.md) · [Security policy](SECURITY.md)

![Windows 10 and 11](https://img.shields.io/badge/platform-Windows%2010%20%7C%2011-0078D4?logo=windows&logoColor=white)
![Pre-release](https://img.shields.io/badge/release-v6.5.18%20prerelease-orange)
![Licence](https://img.shields.io/badge/licence-Proprietary-6f42c1)

</div>

---

## Release status

> [!WARNING]
> **Version 6.5.18 is published as a prerelease candidate, not an approved stable release.** Treat it as a test build until the remaining validation work in the release notes is complete.
>
> The build uses a self-signed code-signing certificate. Windows may show an Unknown Publisher or SmartScreen warning. Read [RELEASE-6.5.18.md](RELEASE-6.5.18.md) before installing it.

## What Account Manager Pro does

| Area | What it provides |
| --- | --- |
| **Account workspace** | Organize account entries, review availability and activity states, and apply timed, monthly or permanent session limits. |
| **Browser profiles** | Launch accounts in separate managed Google Chrome or Microsoft Edge profiles. |
| **Launch controls** | Keep the app open after a browser starts, or run multiple accounts at once. Simultaneous profiles use the same verified VPN route. |
| **Connection checks** | Check the configured VPN route and public IPv4 address. Proxy settings, Windows VPN profiles and provider-specific tools are available where configured. |
| **Task Queue** | Save ordered prompts, run or pause a queue, and review continuation handoffs. |
| **Maintenance** | Create and restore backups, run health checks, review diagnostics, clear browser cache and use system-tray controls. |

The Browser Assistant can fill a saved email address on supported sign-in pages and provide Task Queue signals. It does not read or store account passwords. CAPTCHA and other verification challenges must be completed by you.

## Screenshots

These screenshots show the real 6.5.18 builds running with demonstration data only. No real accounts, browser profiles or diagnostic data are shown. The Windows application is shown first; the Linux desktop preview is shown in its own section below.

| Dashboard | Accounts |
| --- | --- |
| [![Dashboard with demo accounts and recent activity](screenshots/dashboard.png)](screenshots/dashboard.png) | [![Accounts page with ready and cooling-down demo profiles](screenshots/accounts.png)](screenshots/accounts.png) |
| **Task Queue** | **Settings** |
| [![Task Queue with saved demo prompts](screenshots/task-queue.png)](screenshots/task-queue.png) | [![Settings page with language, appearance and launch options](screenshots/settings.png)](screenshots/settings.png) |

## Download

Get the files from the [**v6.5.18 GitHub Release**](https://github.com/ldbtrades/account-manager-pro/releases/tag/v6.5.18).

| Asset | Use |
| --- | --- |
| **Account.Manager.Pro.6.5.18.Setup.exe** | Per-user Windows installer. Administrator rights are not normally required. |
| **Account.Manager.Pro.6.5.18.Portable.zip** | Extract to a folder where your Windows account has write access, then run `Account Manager Pro.exe`. |
| **SHA256SUMS.txt** | SHA-256 hashes for the release files. |
| **AccountManagerPro-CodeSigning.cer** | Public certificate used to sign this build. |

The portable package is not a self-contained USB mode. Both installation types store application data under `%LOCALAPPDATA%\AccountManagerPro`.

### Linux desktop preview

A Linux desktop preview is available from the [**v6.5.18-linux.1 prerelease**](https://github.com/ldbtrades/account-manager-pro/releases/tag/v6.5.18-linux.1). It uses the Python/Tk compatibility workspace instead of the WinUI shell. See [LINUX.md](LINUX.md) for download verification, requirements, installation, data locations and known limitations.

| Linux Accounts | Linux Task Queue |
| --- | --- |
| [![Linux Accounts workspace with demo accounts](screenshots/linux-accounts.png)](screenshots/linux-accounts.png) | [![Linux Task Queue with saved demo prompts](screenshots/linux-task-queue.png)](screenshots/linux-task-queue.png) |

## Get started

1. Download the installer or portable package from the release page.
2. Download `SHA256SUMS.txt` and `AccountManagerPro-CodeSigning.cer` from the same release.
3. Follow the [download and signature verification steps](INSTALLATION.md). Do not run files if a checksum or certificate fingerprint does not match.
4. Install the application, or extract the portable ZIP and run `Account Manager Pro.exe`.
5. Add or import your account entries and create or select a managed browser profile for each one.
6. To use the Browser Assistant, open **Accounts → Set up assistant** and follow the in-app instructions for each managed profile.

The [installation guide](INSTALLATION.md) covers verification, certificate trust, upgrades, portable use, removal and troubleshooting.

## System requirements

- Windows 10, build 19041 or later, or Windows 11 (64-bit).
- Google Chrome or Microsoft Edge for managed browser profiles.
- The official Proton VPN Windows application when using Proton-protected launches.
- Internet access for VPN-route and public IPv4 checks.

Account Manager Pro does not include a VPN. It does not guarantee anonymity or uninterrupted connectivity, and it does not replace the VPN provider's own connection or kill-switch controls.

## Data and privacy

Application data is stored locally under:

```text
%LOCALAPPDATA%\AccountManagerPro
```

Depending on how you use the app, this directory can contain account identifiers, session history, proxy and VPN settings, logs, backups and browser profiles. Browser profiles may contain authenticated session cookies; treat the directory and its backups as sensitive.

Diagnostic exports may include email addresses, public IP addresses and local file paths. Review and redact them before sharing. Account Manager Pro is not a password manager and does not request or store account passwords.

## Security and download trust

The 6.5.18 certificate is self-signed. It is not issued by a public certificate authority and does not provide CA-backed publisher identity or SmartScreen reputation.

Before running a download:

- Verify its SHA-256 hash against `SHA256SUMS.txt`.
- Compare the certificate fingerprint with the value in [RELEASE-6.5.18.md](RELEASE-6.5.18.md).
- Check the Authenticode signature as described in [INSTALLATION.md](INSTALLATION.md).
- Stop if any value differs. Do not disable Microsoft Defender or SmartScreen to bypass a warning.

Importing the certificate is an optional trust decision. The installation guide explains what that changes on your Windows account.

## Documentation

| Document | Contents |
| --- | --- |
| [INSTALLATION.md](INSTALLATION.md) | Download verification, installation, upgrades, portable use, removal and troubleshooting |
| [LINUX.md](LINUX.md) | Linux desktop preview download, installation, data directory and limitations |
| [RELEASE-6.5.18.md](RELEASE-6.5.18.md) | Release highlights, signing details, validation results and remaining work |
| [CHANGELOG.txt](CHANGELOG.txt) | Version history |
| [SECURITY.md](SECURITY.md) | Private vulnerability reporting and security guidance |
| [EULA.txt](EULA.txt) | End User Licence Agreement |
| [LICENSE.txt](LICENSE.txt) | Proprietary licence notice |
| [THIRD_PARTY_NOTICES.txt](THIRD_PARTY_NOTICES.txt) | Third-party component notices |
| [SHA256SUMS.txt](SHA256SUMS.txt) | File integrity hashes |

## Repository scope

This repository contains approved distribution files and user-facing documentation. The application source code and development tooling are maintained separately and are not included here.

Account Manager Pro is proprietary software. See [LICENSE.txt](LICENSE.txt) and [EULA.txt](EULA.txt) for the applicable terms. Third-party components remain subject to their own licences.

## Support

For a support request, include the application version, Windows version/build and clear steps to reproduce the issue. Remove account details and other private information before posting.

**Do not report suspected vulnerabilities in a public issue.** Follow the private reporting instructions in [SECURITY.md](SECURITY.md). Never attach passwords, session cookies, browser profiles, private backups, signing keys or unredacted diagnostic bundles.
