# Account Manager Pro

**Manage your accounts and browser sessions from one Windows desktop app.**

Account Manager Pro combines account availability, session limits, dedicated browser profiles, VPN checks and recovery tools in a native WinUI 3 application.

## AI assistance

AI tools assisted with coding, debugging, testing, documentation and release packaging. The maintainer reviewed the results and remains responsible for this release.

## Download

This document is intended for the public binary-distribution repository. Publish it there only alongside a tested release; source archives and maintainer build files are not public release assets.

Open the **Releases** page in this GitHub repository and download one of these files:

- **Account Manager Pro 6.5.18 Setup.exe** - recommended. Installs per-user and does not require administrator rights.
- **Account Manager Pro 6.5.18 Portable.zip** - portable alternative.
- **README.md** - product overview.
- **INSTALLATION.md** - install, upgrade, portable and uninstall instructions.
- **AccountManagerPro-CodeSigning.cer** - public certificate used to verify the self-signed Authenticode signatures.
- **CHANGELOG.txt** - version history.
- **THIRD_PARTY_NOTICES.txt** - dependency notices.
- **EULA.txt** and **LICENSE.txt** - end-user and proprietary licence terms.
- **SECURITY.md** - private vulnerability reporting guidance.
- **SHA256SUMS.txt** - SHA-256 checksums for every release-root download asset.

Run the installer and launch Account Manager Pro from the Windows Start menu. A second launch focuses the existing window rather than starting a second copy. Existing installations are upgraded in place. Your app data is kept during upgrades and, by default, when uninstalling.

## Verify the download before running it

The 6.5.18 build is signed with a **self-signed** code-signing certificate, `CN=Account Manager Pro`. It is not issued by a public certification authority. That means Windows does not trust the publisher by default, and a self-signed signature provides no CA-backed identity or SmartScreen reputation. It does let you verify that a file was signed by the exact certificate included with this release after you have independently confirmed that certificate's fingerprints:

| Value | Expected |
| --- | --- |
| Certificate subject and issuer | `CN=Account Manager Pro` (self-signed) |
| SHA-1 thumbprint | `8468A3464E7325CD3113661EAB41B4E810241C33` |
| SHA-256 certificate/DER fingerprint (also the `.cer` file SHA-256) | `7f0596650461548e178406368d4e9ad758de11b18e3801e4c7aa1581b0f11179` |
| Certificate validity | 2026-12-22 to 2029-12-22 (UTC) |

Only the public `.cer` is distributed. The PFX, private signing key and its password are never part of a release, an installer, a portable ZIP, the application or a public repository. Never accept or share a private signing key. If someone sends you one claiming it belongs to this project, treat it as compromised and do not trust it.

### 1. Verify SHA-256 checksums

Download `SHA256SUMS.txt` and all assets into one folder. Run this in Windows PowerShell from that folder:

```powershell
$release = (Get-Location).Path
$bad = $false
Get-Content -LiteralPath (Join-Path $release 'SHA256SUMS.txt') | ForEach-Object {
    if ($_ -notmatch '^([0-9a-fA-F]{64})  (.+)$') { return }
    $expected = $Matches[1].ToLowerInvariant()
    $file = Join-Path $release $Matches[2]
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
        Write-Host "MISSING  $($Matches[2])"
        $bad = $true
        return
    }
    $actual = (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($actual -ne $expected) {
        Write-Host "MISMATCH $($Matches[2])"
        $bad = $true
    } else {
        Write-Host "OK       $($Matches[2])"
    }
}
if ($bad) { throw 'Checksum verification failed. Do not run these files.' }
```

Every release-root download must print `OK`, and `SHA256SUMS.txt` must not contain missing-path errors. A checksum detects corruption or a changed download, but it does **not** prove who published the file if the file and checksum came from the same compromised source.

### 2. Inspect the public certificate fingerprint

```powershell
$cert = [System.Security.Cryptography.X509Certificates.X509Certificate2]::new(
    (Join-Path $release 'AccountManagerPro-CodeSigning.cer'))
$cert.Subject
$cert.Thumbprint
(Get-FileHash -LiteralPath (Join-Path $release 'AccountManagerPro-CodeSigning.cer') -Algorithm SHA256).Hash.ToLowerInvariant()
```

Compare the output with the table above. Do not trust the certificate if any fingerprint differs.

### 3. Verify the Authenticode signatures

```powershell
Get-AuthenticodeSignature -LiteralPath '.\Account Manager Pro 6.5.18 Setup.exe' |
    Select-Object Status, StatusMessage, @{n='Subject';e={$_.SignerCertificate.Subject}},
                  @{n='Thumbprint';e={$_.SignerCertificate.Thumbprint}}

$portable = Join-Path $env:TEMP 'amp-portable-verify'
Expand-Archive -LiteralPath '.\Account Manager Pro 6.5.18 Portable.zip' -DestinationPath $portable -Force
foreach ($name in 'Account Manager Pro.exe','Account Manager Pro.dll') {
    Get-AuthenticodeSignature -LiteralPath (Join-Path $portable $name) |
        Select-Object Status, StatusMessage, @{n='Subject';e={$_.SignerCertificate.Subject}},
                      @{n='Thumbprint';e={$_.SignerCertificate.Thumbprint}}
}
```

Check the installer's, executable's and application assembly's signer subject and SHA-1 thumbprint. A `.zip` container itself is not Authenticode-signed; its SHA-256 is covered by `SHA256SUMS.txt`, and the `Account Manager Pro.exe` and `Account Manager Pro.dll` inside are Authenticode-signed and must report subject `CN=Account Manager Pro` and the thumbprint above. If Windows reports `NotTrusted` or another error, the certificate has not been trusted on that PC yet; it is not a sign that the file hash changed.

### 4. Optional: manually trust the certificate on this Windows account

Only do this after the fingerprints in steps 1 and 2 match the official release information. These commands affect only the current Windows user and require no administrator rights:

```powershell
Import-Certificate -FilePath (Join-Path $release 'AccountManagerPro-CodeSigning.cer') -CertStoreLocation Cert:\CurrentUser\TrustedPeople
Import-Certificate -FilePath (Join-Path $release 'AccountManagerPro-CodeSigning.cer') -CertStoreLocation Cert:\CurrentUser\Root
```

This is an explicit, optional trust decision. The signed build's built-in startup integrity check expects the certificate to be trusted in the current user's stores; if you choose not to trust it, the app may open in secure recovery mode with account operations disabled rather than run normally. To remove that local trust later, delete the certificate from those two stores in `certmgr.msc` under **Current User**. Never import a certificate obtained from a different source.

### 5. Why SmartScreen may still warn

Even after you manually trust the certificate, Microsoft Defender SmartScreen may still display a warning because the certificate is self-signed, has no CA-issued reputation, and a newly released binary has little download history. **Do not disable Microsoft Defender or SmartScreen to work around a warning.** Cancel if you have not verified the checksums and certificate fingerprints. Only proceed if you knowingly accept this self-signed internal release model.

## Enable automatic email entry and Task Queue

Account Manager Pro uses a small **Account Manager Browser Assistant** extension for automatic email entry and Task Queue signals. It must be loaded once in each managed browser profile:

1. Open **Accounts** in Account Manager Pro and choose **Set up assistant** in the information banner.
2. Choose **Open Extensions + folder**.
3. In the browser's Extensions page turn on **Developer mode**, choose **Load unpacked**, and select the folder that opened.
4. If the assistant is already listed, click **Reload** on it instead. Keep it enabled and launch the account normally.

The assistant fills the saved email on Claude's sign-in page and never reads or stores your password. Cloudflare verification still has to be completed manually in the browser. After an app update, click **Reload** once on the assistant.

## What you can do

- Manage account entries and their available, running or cooling-down state.
- Use dedicated Chrome and Edge browser profiles.
- Set timed, monthly or permanent session limits.
- Verify the Proton VPN route and public IPv4 address before launching a managed profile.
- Run multiple accounts at the same time (on by default) on the same verified VPN route, and choose in Settings → Launch behavior whether Account Manager stays open after launching a browser.
- Review activity, health checks and process diagnostics.
- Create backups, restore data and use system-tray controls.
- Save ordered prompts and start or pause the Task Queue from the WinUI app. Review continuation handoffs before confirming or discarding them. Tools also includes VPN route checks, per-account proxy settings, browser cache cleanup, managed-browser closure, Windows VPN profiles and Proton recovery. Update checks are available in Settings, but automatic updates remain inactive until a signed feed is configured.

## System requirements

- Windows 10 build 19041 or later, or Windows 11 (64-bit).
- Google Chrome or Microsoft Edge.
- The official Proton VPN Windows application for VPN-protected launches.
- Internet access for route and public IPv4 verification.

The app uses `https://api4.ipify.org` for its public IPv4 check. Account Manager Pro does not provide a VPN, guarantee anonymity or replace Proton VPN's own connection and kill-switch controls.

## Your data

Account Manager Pro stores its data locally under:

```text
%LOCALAPPDATA%\AccountManagerPro
```

This folder can contain account identifiers, session history, proxy/VPN settings, logs, backups and browser profiles. Browser profiles may contain authenticated cookies. Keep the folder and backups private.

Diagnostic exports may contain account email addresses, public IP addresses and local file paths. Review and redact them before sharing. The app is not a password manager and does not request or store account passwords.

## Troubleshooting

1. Confirm that you are running a supported 64-bit version of Windows.
2. If you use VPN-protected launches, open the official Proton VPN app, connect, then run **Verify connection** in Account Manager Pro.
3. If a browser profile does not open, confirm Chrome or Edge is installed and close any stuck browser process before trying again.
4. If the app behaves unexpectedly, create a diagnostic report and review it for private information before sharing it with support.
5. For an upgrade or installation problem, include the app version and Windows version when reporting it. Never attach browser profiles, cookies, backups or unredacted logs.

## Privacy and licence

Read [EULA.txt](EULA.txt) for the licence and privacy terms. See [SECURITY.md](SECURITY.md) for vulnerability reporting. Report suspected vulnerabilities privately through GitHub's **Report a vulnerability** option when it is enabled; do not post them in public issues.

## Release notes

See the release notes attached to each GitHub release.
