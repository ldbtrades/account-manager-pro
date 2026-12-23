# Account Manager Pro

**A Windows desktop app for organizing account entries and managing separate browser profiles.**

Account Manager Pro brings account status, session limits, browser launch controls and supporting tools into one Windows application. It works with managed Google Chrome and Microsoft Edge profiles and keeps their browser data in the corresponding profile folders.

> [!WARNING]
> **Version 6.5.18 is an internal release candidate, not an approved stable release.** It is signed with a self-signed certificate. Clean Windows installation and upgrade testing, production update-feed setup, manual accessibility review and other validation work remain open. Read [RELEASE-6.5.18.md](RELEASE-6.5.18.md) before installing or sharing this build.

## What you can do

| Area | Features |
| --- | --- |
| **Accounts** | Organize account entries, view availability and activity states, and apply timed, monthly or permanent session limits. |
| **Browser profiles** | Launch accounts in separate managed Chrome or Edge profiles. |
| **Launch controls** | Run multiple accounts on the same verified VPN route and choose whether the app stays open after a browser launches. Both options are enabled by default and can be changed in **Settings → Launch behavior**. |
| **Network checks** | Check the configured VPN route and public IPv4 address before launch. Use proxy settings, Windows VPN profiles and provider-specific tools where configured. |
| **Task Queue** | Save ordered prompts, run the queue, pause or resume work, and review continuation handoffs. |
| **Maintenance** | Create and restore backups, review health checks and diagnostics, clear browser cache, and use system-tray controls. |

The Browser Assistant can fill a saved email address on supported sign-in pages and provide Task Queue signals. It does not read or store account passwords. You must complete CAPTCHA and other verification challenges yourself.

## Downloads

When the maintainer makes a build available, open this repository's **Releases** page and choose the version you intend to use. For version 6.5.18, the release assets are:

- **Account Manager Pro 6.5.18 Setup.exe** — per-user installer. Administrator rights are not normally required.
- **Account Manager Pro 6.5.18 Portable.zip** — extract to a folder where your Windows account has write access, then run `Account Manager Pro.exe`.
- **SHA256SUMS.txt** — hashes for the release assets and documentation.
- **AccountManagerPro-CodeSigning.cer** — the public code-signing certificate used for this build.

The portable package is not a self-contained USB mode. Both installation types store application data under `%LOCALAPPDATA%\AccountManagerPro`.

## Verify before running

Do not skip verification, especially for a self-signed build.

1. Download the installer or portable package, `SHA256SUMS.txt` and the `.cer` file from the same release.
2. Follow the PowerShell checksum and Authenticode verification steps in [INSTALLATION.md](INSTALLATION.md).
3. Compare the certificate fingerprint in [RELEASE-6.5.18.md](RELEASE-6.5.18.md) with the certificate you downloaded.
4. Stop if a checksum, signature or fingerprint does not match. Do not run the files.

The 6.5.18 certificate is self-signed; it is not issued by a public certificate authority and does not provide CA-backed publisher identity or SmartScreen reputation. Windows may show an Unknown Publisher or SmartScreen warning. Do not disable Microsoft Defender or SmartScreen to get around a warning. Importing the certificate is an optional trust decision and is covered in the installation guide.

## Requirements

- Windows 10, build 19041 or later, or Windows 11 (64-bit).
- Google Chrome or Microsoft Edge for managed browser profiles.
- The official Proton VPN Windows application when using Proton-protected launches.
- Internet access for VPN-route and public IPv4 checks.

Account Manager Pro does not include or provide a VPN. It does not guarantee anonymity or uninterrupted connectivity, and it does not replace the VPN provider's own connection or kill-switch controls.

## First launch

1. Verify the downloaded files as described above.
2. Run the setup program, review the licence terms and complete installation. For portable use, extract the ZIP and run `Account Manager Pro.exe`.
3. Open Account Manager Pro and add or import your account entries.
4. Create or select a managed browser profile for each account.
5. To use the Browser Assistant, open **Accounts**, choose **Set up assistant**, and follow the in-app instructions. The extension must be loaded in each managed browser profile.

See [INSTALLATION.md](INSTALLATION.md) for the full setup, verification, upgrade, portable-use and removal instructions.

## Data and privacy

Application data is stored locally under:

```text
%LOCALAPPDATA%\AccountManagerPro
```

Depending on how you use the app, this folder can contain account identifiers, session history, proxy and VPN settings, logs, backups and browser profiles. Browser profiles can contain authenticated session cookies; treat the folder and any backups as sensitive. Diagnostic exports may include email addresses, public IP addresses and local file paths. Review and redact them before sharing.

Account Manager Pro is not a password manager and does not request or store account passwords.

## Project and licence

This repository is for approved release packages and user-facing documentation. The application source code and development tooling are maintained separately and are not included here. Account Manager Pro is proprietary software; see [LICENSE.txt](LICENSE.txt) and [EULA.txt](EULA.txt) for the applicable terms. Third-party components remain subject to their own licences; see [THIRD_PARTY_NOTICES.txt](THIRD_PARTY_NOTICES.txt).

## Documentation

- [Installation and download verification](INSTALLATION.md)
- [Version history](CHANGELOG.txt)
- [6.5.18 release notes and validation status](RELEASE-6.5.18.md)
- [Security policy and vulnerability reporting](SECURITY.md)
- [Licence](LICENSE.txt) · [End User Licence Agreement](EULA.txt) · [Third-party notices](THIRD_PARTY_NOTICES.txt)

## Support and security reports

For general support, use the repository's normal issue or contact channel. Include the application version, Windows version/build and steps to reproduce the problem. Remove account details and other private information from reports.

Do not report suspected vulnerabilities in a public issue. Follow the private reporting instructions in [SECURITY.md](SECURITY.md). Never attach passwords, session cookies, browser profiles, private backups, signing keys or unredacted diagnostic bundles.
