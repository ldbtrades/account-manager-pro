# Install and verify Account Manager Pro 6.5.18

This guide covers download verification, installation, Browser Assistant setup, upgrades, portable use and removal.

> **Release status:** The accompanying 6.5.18 release notes identify this build as an internal, self-signed release candidate. Review [RELEASE-6.5.18.md](RELEASE-6.5.18.md) and its remaining validation gates before installing or distributing it.

## Requirements

- Windows 10 build 19041 or later, or Windows 11 (64-bit).
- A standard Windows user account. The installer is designed for per-user installation and normally does not require administrator rights.
- Google Chrome or Microsoft Edge for managed browser profiles.
- The official Proton VPN Windows application when using Proton-protected launches.
- Internet access for public IP and VPN-route checks.

## 1. Download the release files

Download the installer or portable package from the project's official GitHub Releases page. Download `SHA256SUMS.txt` and `AccountManagerPro-CodeSigning.cer` as well. Keep the files together in one directory until verification is complete.

## 2. Verify the SHA-256 checksums

Open PowerShell in the download directory and run:

```powershell
$bad = $false
Get-Content -LiteralPath '.\SHA256SUMS.txt' | ForEach-Object {
    if ($_ -notmatch '^([0-9a-fA-F]{64})  (.+)$') {
        Write-Host "INVALID  $_"; $bad = $true; return
    }
    $name = $Matches[2]
    $expected = $Matches[1].ToLowerInvariant()
    if (-not (Test-Path -LiteralPath $name -PathType Leaf)) {
        Write-Host "MISSING  $name"; $bad = $true; return
    }
    $actual = (Get-FileHash -LiteralPath $name -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($actual -ne $expected) {
        Write-Host "MISMATCH $name"; $bad = $true
    } else {
        Write-Host "OK       $name"
    }
}
if ($bad) { throw 'Checksum verification failed. Do not run the release files.' }
```

Every listed file must report `OK`. A checksum can detect accidental corruption or a changed file. It cannot establish publisher identity if an attacker can replace both the download and its checksum.

## 3. Verify the signing certificate

Version 6.5.18 uses a self-signed Authenticode certificate. It is not issued by a public certificate authority, so Windows does not trust it by default and it does not carry CA-backed publisher identity or SmartScreen reputation.

| Certificate detail | Expected value |
| --- | --- |
| Subject and issuer | `CN=Account Manager Pro` (self-signed) |
| SHA-1 thumbprint | `8468A3464E7325CD3113661EAB41B4E810241C33` |
| SHA-256 certificate fingerprint / `.cer` file hash | `7f0596650461548e178406368d4e9ad758de11b18e3801e4c7aa1581b0f11179` |
| Validity | 2026-12-22 to 2029-12-22 (UTC) |

Check the downloaded certificate:

```powershell
$cert = [System.Security.Cryptography.X509Certificates.X509Certificate2]::new(
    (Resolve-Path '.\AccountManagerPro-CodeSigning.cer').Path)
$cert.Subject
$cert.Issuer
$cert.Thumbprint
(Get-FileHash '.\AccountManagerPro-CodeSigning.cer' -Algorithm SHA256).Hash.ToLowerInvariant()
```

Do not trust the certificate if any value differs. Only the public `.cer` is distributed. A PFX, private signing key or signing-key password must never be included in a release or shared with users.

## 4. Verify Authenticode signatures

Check the installer:

```powershell
Get-AuthenticodeSignature -LiteralPath '.\Account.Manager.Pro.6.5.18.Setup.exe' |
    Select-Object Status, StatusMessage, @{n='Subject';e={$_.SignerCertificate.Subject}},
                  @{n='Thumbprint';e={$_.SignerCertificate.Thumbprint}}
```

For the portable package, extract it and check the first-party application files:

```powershell
$portable = Join-Path $env:TEMP 'amp-portable-verify'
Expand-Archive -LiteralPath '.\Account.Manager.Pro.6.5.18.Portable.zip' -DestinationPath $portable -Force
foreach ($name in 'Account Manager Pro.exe','Account Manager Pro.dll') {
    Get-AuthenticodeSignature -LiteralPath (Join-Path $portable $name) |
        Select-Object Status, StatusMessage, @{n='Subject';e={$_.SignerCertificate.Subject}},
                      @{n='Thumbprint';e={$_.SignerCertificate.Thumbprint}}
}
```

The installer and the listed first-party executables should be signed by `CN=Account Manager Pro` with the thumbprint above. The ZIP container itself is not Authenticode-signed; its SHA-256 hash is checked separately. A `NotTrusted` result indicates that Windows does not trust the certificate on this account. Verify the fingerprint before deciding whether to trust it.

## 5. Optional: trust the certificate for your Windows account

Only after independently verifying the fingerprints, you may choose to import the certificate into the current user's stores:

```powershell
Import-Certificate -FilePath '.\AccountManagerPro-CodeSigning.cer' -CertStoreLocation Cert:\CurrentUser\TrustedPeople
Import-Certificate -FilePath '.\AccountManagerPro-CodeSigning.cer' -CertStoreLocation Cert:\CurrentUser\Root
```

This is optional and changes trust settings for the current Windows user. The 6.5.18 startup integrity check expects the certificate to be trusted. Without it, the application may enter secure recovery mode and disable account operations. To undo the change, remove the certificate from both current-user stores using `certmgr.msc`.

SmartScreen may still show a warning because the certificate is self-signed and the binary has no established reputation. Do not disable Microsoft Defender or SmartScreen to bypass a warning. If you cannot verify the files or do not accept this trust model, stop here.

## Install with the setup program

1. Verify the downloaded files using the steps above.
2. Run `Account.Manager.Pro.6.5.18.Setup.exe`.
3. Review and accept the licence terms if you agree with them.
4. Keep the default per-user installation location unless you have a specific reason to change it.
5. Complete setup, then launch Account Manager Pro from the Start menu or the optional desktop shortcut.

The application starts its local account service when needed. Application data is stored separately from the program files under `%LOCALAPPDATA%\AccountManagerPro`.

## Set up the Browser Assistant

The Account Manager Browser Assistant extension supports automatic email entry and Task Queue signals. Set it up once in each managed browser profile:

1. Open **Accounts** in Account Manager Pro and select **Set up assistant** in the information banner.
2. Select **Open Extensions + folder**. The managed profile's Extensions page opens along with the generated assistant folder.
3. On the browser's Extensions page, enable **Developer mode**, choose **Load unpacked**, and select the folder that opened.
4. If **Account Manager Browser Assistant** is already listed, choose **Reload** instead.
5. Keep the extension enabled and launch the account normally.

The assistant fills the saved email address on Claude's sign-in page. It does not read or store your password. Complete Cloudflare verification yourself when prompted. After an application update, reload the extension in each managed profile.

## Upgrade

Run the newer installer over the existing installation. The installer uses the same application identity and preserves the installation location. User data is stored outside the application directory and is not removed during an upgrade.

Create a backup before a major upgrade. Keep a separate copy of important account data and browser profiles. If an update fails, the updater is designed to restore the previous application directory and preserve the failed directory for diagnosis; this does not replace a user-managed backup.

## Use the portable package

Extract `Account.Manager.Pro.6.5.18.Portable.zip` to a directory where your Windows account has write access, then run `Account Manager Pro.exe`.

The portable package still stores managed data under `%LOCALAPPDATA%\AccountManagerPro`. It is not a self-contained USB mode. The installer and portable package are intended to contain the same application payload.

## Uninstall

Use **Settings → Apps → Installed apps** or the Account Manager Pro uninstall entry in the Start menu. During an interactive uninstall, the installer lets you choose whether to keep or delete the local application data folder. Silent uninstall operations preserve user data.

Uninstalling Account Manager Pro does not uninstall Chrome, Edge, VPN software, browser extensions or other third-party applications. If you choose to delete the application data folder, make sure you have copied anything you need first.

## Troubleshooting

- **The application will not start its local service:** Check `%LOCALAPPDATA%\AccountManagerPro\logs\ui-startup.log` and `%LOCALAPPDATA%\AccountManagerPro\account_manager.log`. Review logs before sharing them; they may contain private information.
- **The application opens in SECURE RECOVERY:** Do not delete your data. Back it up, verify the release checksums and certificate, and confirm that the expected certificate trust is configured. Reinstall only from the verified release package.
- **A browser profile will not open:** Confirm Chrome or Edge is installed and close any stuck browser process before trying again.
- **The VPN check fails:** Open the VPN provider's official application, connect using the intended configuration, then run the relevant verification tool in Account Manager Pro. A successful IP check alone does not guarantee anonymity or protection from every network leak.
- **SmartScreen warns about the installer:** Do not disable SmartScreen or Defender. Recheck the checksum and certificate fingerprint. Cancel if they do not match or if you are unsure about trusting the self-signed certificate.
- **The portable and installed versions behave differently:** Confirm that both packages came from the same release. Report the steps and application version; maintainer-only parity scripts are not part of the public package.
- **Configuration appears damaged:** Preserve a copy of the data directory before attempting recovery. Use a known-good backup rather than deleting the folder immediately.

## Data and privacy

Account Manager Pro stores account identifiers, session history, proxy and VPN settings, logs, backups and browser profiles locally. Browser profiles may contain authenticated session cookies. Keep the Windows account and device secure, and protect the application data directory and backups.

Diagnostic exports may include account email addresses, public IP addresses and local file paths. Review and redact them before sharing. Account Manager Pro is not a password manager and does not request or store account passwords.

For vulnerability reports, use the private process in [SECURITY.md](SECURITY.md). For licence terms, see [EULA.txt](EULA.txt) and [LICENSE.txt](LICENSE.txt).
