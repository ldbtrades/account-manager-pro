# Account Manager Pro 6.5.18 - Installation and verification

## Windows requirements

- Windows 10 version 19041 or newer (Windows 11 recommended).
- 64-bit Windows.
- A normal user account. Administrator access is not required.

## Self-signed publisher certificate

This distribution is signed with the self-signed `CN=Account Manager Pro` code-signing certificate. It is deliberately not a paid public-CA certificate. Windows does not trust it by default, and it does not establish a CA-backed publisher identity or a SmartScreen reputation.

Verify the public certificate before trusting anything:

| Value | Expected |
| --- | --- |
| Subject and issuer | `CN=Account Manager Pro` (self-signed) |
| SHA-1 thumbprint | `8468A3464E7325CD3113661EAB41B4E810241C33` |
| SHA-256 certificate/DER fingerprint and `.cer` file SHA-256 | `7f0596650461548e178406368d4e9ad758de11b18e3801e4c7aa1581b0f11179` |
| Validity | 2026-12-22 to 2029-12-22 (UTC) |

```powershell
$cert = [System.Security.Cryptography.X509Certificates.X509Certificate2]::new(
    (Resolve-Path '.\AccountManagerPro-CodeSigning.cer').Path)
$cert.Subject
$cert.Thumbprint
(Get-FileHash -LiteralPath '.\AccountManagerPro-CodeSigning.cer' -Algorithm SHA256).Hash.ToLowerInvariant()
```

Only the public `.cer` is distributed. The PFX, private signing key, password and any exported private key are never release assets and must never be shared. Keep signing material outside source control and outside the public repository.

### Verify the SHA-256 checksums

Put all downloaded release files and `SHA256SUMS.txt` in one folder, then run from that folder:

```powershell
$release = (Get-Location).Path
$bad = $false
Get-Content -LiteralPath (Join-Path $release 'SHA256SUMS.txt') | ForEach-Object {
    if ($_ -notmatch '^([0-9a-fA-F]{64})  (.+)$') { return }
    $expected = $Matches[1].ToLowerInvariant()
    $file = Join-Path $release $Matches[2]
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
        Write-Host "MISSING  $($Matches[2])"; $bad = $true; return
    }
    $actual = (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($actual -ne $expected) {
        Write-Host "MISMATCH $($Matches[2])"; $bad = $true
    } else { Write-Host "OK       $($Matches[2])" }
}
if ($bad) { throw 'Checksum verification failed. Do not run these files.' }
```

Every release-root asset must print `OK`. A matching checksum confirms integrity; it does not prove who published the file.

### Verify the Authenticode signatures

After optionally trusting the certificate (below), verify the installer and the extracted portable executables:

```powershell
Get-AuthenticodeSignature -LiteralPath '.\Account Manager Pro 6.5.18 Setup.exe' |
    Select-Object Status, StatusMessage, @{n='Subject';e={$_.SignerCertificate.Subject}},
                  @{n='Thumbprint';e={$_.SignerCertificate.Thumbprint}}

$portable = Join-Path $env:TEMP 'amp-portable-verify'
Expand-Archive -LiteralPath '.\Account Manager Pro 6.5.18 Portable.zip' -DestinationPath $portable -Force
Get-AuthenticodeSignature -LiteralPath (Join-Path $portable 'Account Manager Pro.exe') |
    Select-Object Status, StatusMessage, @{n='Subject';e={$_.SignerCertificate.Subject}},
                  @{n='Thumbprint';e={$_.SignerCertificate.Thumbprint}}
Get-AuthenticodeSignature -LiteralPath (Join-Path $portable 'Account Manager Pro.dll') |
    Select-Object Status, StatusMessage, @{n='Subject';e={$_.SignerCertificate.Subject}},
                  @{n='Thumbprint';e={$_.SignerCertificate.Thumbprint}}
```

The setup, main executable and main application assembly must be signed by `CN=Account Manager Pro` with the thumbprint above. The ZIP container itself is not Authenticode-signed; its SHA-256 is covered by `SHA256SUMS.txt`, and its first-party executables are signed. If Windows reports `NotTrusted`, the certificate is not trusted on that PC yet. Never treat that as a valid signature until you have verified the certificate fingerprint and chosen to trust it.

### Optional manual trust

Only if the fingerprints above match the official release information, you may import the certificate for your Windows user only (no administrator rights required):

```powershell
Import-Certificate -FilePath .\AccountManagerPro-CodeSigning.cer -CertStoreLocation Cert:\CurrentUser\TrustedPeople
Import-Certificate -FilePath .\AccountManagerPro-CodeSigning.cer -CertStoreLocation Cert:\CurrentUser\Root
```

This is an explicit trust decision, not something the installer does silently. The release candidate's signed startup check expects that trust; without it, the app may open in secure recovery mode with account operations disabled. To undo local trust later, remove the certificate from those two current-user stores in `certmgr.msc`.

### Why SmartScreen may still warn

Even after manually trusting the certificate, Microsoft Defender SmartScreen may still warn because this is a self-signed certificate with no CA reputation and the binary is new. Do not disable Microsoft Defender or SmartScreen. Cancel if the checksums or certificate fingerprints do not match. Only continue if you knowingly accept the self-signed internal-release trust model.

## Install

1. Download `Account Manager Pro 6.5.18 Setup.exe` and the other files from the official release into one folder.
2. Verify `SHA256SUMS.txt` and the installer's Authenticode signature as described above.
3. Decide whether to trust the public certificate for your current user.
4. Run the installer and review the licence agreement.
5. Keep the default per-user installation folder unless you have a reason to change it.
6. Launch Account Manager Pro from the Start menu or the optional desktop shortcut.

The application starts its local account service on demand. Account data and settings remain under `%LOCALAPPDATA%\AccountManagerPro` and are separate from the application folder.

## Enable automatic email entry and Task Queue signals

Account Manager Pro needs its **Browser Assistant** extension installed once in each managed browser profile. Chrome 137 and newer do not allow the app to load extensions from its launch command, so this setup is user-confirmed.

1. In Account Manager Pro open **Accounts** and choose **Set up assistant** in the information banner.
2. Choose **Open Extensions + folder**. The managed profile's Extensions page opens, along with the exact generated assistant folder.
3. In the browser's Extensions page turn on **Developer mode**, choose **Load unpacked**, and select the folder that opened. If **Account Manager Browser Assistant** is already listed, click **Reload** on it instead.
4. Keep the assistant enabled and launch the account normally. It fills the saved email in Claude's sign-in page; it never reads or stores your password.

Repeat this once for every account/profile you use. After an app update, click **Reload** on the existing assistant. The setup dialog can also be reopened from the same banner at any time.

## Upgrade

Run the newer installer over the existing installation. The installer uses the same application identity and preserves the existing installation location. User data is stored outside the application directory and is not removed during an upgrade. Automatic update rollback never deletes user data; a failed upgraded application directory is preserved as `*.failed-update-*` for diagnosis while the previous application directory is restored.

Before a major upgrade, create a backup from the application. Keep a separate copy of important browser profiles and account data.

## Uninstall

Use **Settings > Apps > Installed apps** or the Start menu uninstall entry. During an interactive uninstall, you can choose whether to keep or permanently delete the local Account Manager Pro data folder. Silent uninstall operations preserve user data. The installer marks `%LOCALAPPDATA%\AccountManagerPro` as `uninsneveruninstall`.

Uninstalling the application does not uninstall browsers, VPN software, browser extensions, or other third-party applications.

## Portable package

Extract `Account Manager Pro 6.5.18 Portable.zip` to a folder where your Windows account has write access, then run `Account Manager Pro.exe`. The portable package still stores managed data in `%LOCALAPPDATA%\AccountManagerPro`; it is not a self-contained data-on-USB mode. The portable package and installer contain the same application payload; compare `app-integrity.json` and Authenticode signatures if in doubt.

## Troubleshooting

- If the application cannot start its local service, inspect `%LOCALAPPDATA%\AccountManagerPro\logs\ui-startup.log` and `%LOCALAPPDATA%\AccountManagerPro\account_manager.log`. The startup log is per-session and begins with `Startup session | PID <pid>`.
- If the app opens in **SECURE RECOVERY**, its self-signature or payload-integrity check did not pass. Do not delete your data. Close the app, verify that the public certificate is trusted for your user and that the downloaded files match `SHA256SUMS.txt`, then reinstall from the official release after backing up your data.
- If the portable copy behaves differently from the installed copy, confirm both came from the same release and run `tools/Test-PortableInstallerParity.ps1` from the private source checkout. Do not publish that tool with the public release.
- Windows may show a SmartScreen or Unknown publisher warning for this self-signed build. Do not disable Defender or SmartScreen; verify the checksum and certificate fingerprint, cancel if they do not match, and treat installing the certificate as an explicit trust decision.
- If a configuration file is damaged, do not delete the data folder immediately. Preserve a copy first, then use a known-good backup.

## Privacy and data handling

Account Manager Pro stores its application data locally. Browser sessions and profiles may contain sensitive information. Protect your Windows account, keep the device updated, and do not share diagnostic logs or backups without reviewing them for private information.
