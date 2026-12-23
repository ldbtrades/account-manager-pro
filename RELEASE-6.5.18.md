# Account Manager Pro 6.5.18

**Release type:** Internal release candidate  
**Build version:** 6.5.18  
**Signing:** Self-signed Authenticode certificate (`CN=Account Manager Pro`)

> **Status:** This build is not yet approved as a stable public customer release. The remaining validation work is listed below. Do not describe the update service, clean-machine coverage or accessibility review as complete until the corresponding checks have actually passed.

## Highlights

- Adds signed update-manifest generation and an opt-in GitHub release-feed publishing workflow. Automatic updates remain inactive until a production feed is configured and verified.
- Waits for the updated application to report that its backend is ready. If startup fails, the updater restores the previous application directory and preserves the failed directory for investigation.
- Adds a guarded manual update-recovery path and prevents another update while an unresolved backup remains.
- Adds live Mullvad CLI and route-endpoint checks, with a Windows test script. Live verification still requires testing on a Windows system with Mullvad installed and connected.
- Improves launch settings. Users can keep Account Manager Pro open after launching a browser and allow multiple accounts to run at the same time. Both options are enabled by default; simultaneous profiles use the same verified VPN route.
- Makes workspace tab changes respond immediately using the latest cached snapshot while refreshed process information loads in the background.
- Expands WinUI localization and accessibility names, with coverage tools for nine interface locales.
- Adds or improves Task Queue controls, continuation handoff review, health checks, diagnostics, proxy settings and browser/VPN tools.
- Improves release artifact auditing, checksum verification, payload integrity checks and signing coverage.

## Interface languages

The static WinUI resource catalogs cover nine locales: English, German, French, Italian, Spanish, Brazilian Portuguese, Japanese, Korean and Simplified Chinese. The source-string coverage check reports 249 of 249 strings for each locale.

That coverage result does not mean every runtime message is translated. Some dynamic C# and backend status/count messages still fall back to English. Native-speaker review and visual review of translated layouts remain outstanding.

## Signing and download verification

The installer and first-party application binaries use a self-signed certificate with subject `CN=Account Manager Pro`. It is not issued by a public certificate authority and does not provide CA-backed publisher identity or SmartScreen reputation.

- SHA-1 thumbprint: `8468A3464E7325CD3113661EAB41B4E810241C33`
- SHA-256 certificate fingerprint and `.cer` file hash: `7f0596650461548e178406368d4e9ad758de11b18e3801e4c7aa1581b0f11179`
- Validity: 2026-12-22 through 2029-12-22 (UTC)

Only the public certificate is distributed. Never distribute a PFX, private signing key or signing-key password. Verify all downloads against `SHA256SUMS.txt` and compare the certificate fingerprint before making a trust decision. See [INSTALLATION.md](INSTALLATION.md) for the PowerShell commands and the implications of trusting a self-signed certificate.

## Validation summary

The maintainer's 6.5.18 readiness pass reports automated checks across Python tests, the C# update/rollback harness, Python compilation, release metadata, localization coverage, static accessibility checks, XAML/resources, workflow configuration, dependency checks, secret scanning, checksums, ZIP integrity and Windows signature checks.

These results are not a substitute for independent testing on clean Windows installations. Consult the maintainer's internal test report for command output and detailed limitations; that internal report is not included in this public distribution package. Do not infer that a check passed unless its result is available and recorded.

## Remaining work before stable public release

1. Complete clean Windows 10 and separate clean Windows 11 installation, launch, repair and uninstall tests.
2. Test upgrade from the actual 6.5.17 installer, including rollback, re-upgrade, repair, uninstall and data retention.
3. Configure and test the production signed HTTPS update feed and its protected signing configuration. The local test feed does not mean a public feed is live.
4. Complete native-speaker review of the eight non-English locales, translate remaining dynamic strings and check long-text layouts.
5. Complete manual Narrator/NVDA, keyboard focus-order, high-contrast and 100%, 150% and 200% display-scaling checks. Static accessible-name checks are not screen-reader testing.
6. Run the live Mullvad verification script on a Windows machine with Mullvad installed and connected.
7. Verify repository protections, release permissions, CI results and the approved release workflow before publishing a stable customer release.

## Known trust limitations

Windows may display an Unknown Publisher or SmartScreen warning because this build uses a self-signed certificate and has no established download reputation. Do not disable Defender or SmartScreen to bypass a warning. If the certificate fingerprint or file checksums do not match, do not run the build.

Account Manager Pro does not provide a VPN, guarantee anonymity or replace the VPN provider's own connection and kill-switch controls. Browser verification challenges must be completed by the user; the Browser Assistant does not bypass them.
