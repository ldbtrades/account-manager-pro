# Security policy

## Supported release

Security fixes are developed against the latest stable release. Older releases may not receive fixes. During pre-release testing, report issues against the exact source/build version and Windows build you tested.

## Reporting a vulnerability

Please do not open a public issue for a suspected security vulnerability. Use GitHub's **Report a vulnerability** control in the repository's Security tab when private vulnerability reporting is enabled. Include the affected version, Windows version, reproduction steps and impact. Do not include real account credentials, browser profiles, cookies, private backups or unredacted diagnostics.

If private vulnerability reporting is unavailable, contact the project maintainer through the contact channel shown on the GitHub profile and ask for a private reporting route. Do not send secrets in a public issue or discussion.

## Sensitive local data

The application stores account identifiers, proxy/VPN settings, session history, logs, backups and browser profiles locally. Browser profiles may contain authenticated session cookies. Treat the profile directory and backups as sensitive credentials. Diagnostic exports may contain account email addresses, public IP addresses and local file paths. Review and redact them before sharing.

## Repository and release integrity

The application source and release workflow belong in a private maintainer repository. The planned public distribution repository contains customer documentation and compiled release assets only. The release workflow is configured to require a protected, GPG-signed tag and a configured Authenticode certificate for tagged public releases. Do not assume these controls are active until repository rulesets, secrets, environments and certificate configuration have been set up and tested.

The release pipeline is designed to sign executable artifacts, sign and verify the payload integrity manifest, generate a CycloneDX SBOM, create a SHA-256 release manifest, produce a Sigstore signature bundle and attach GitHub build-provenance attestations. These are workflow capabilities, not evidence that a production release has already completed those steps.

The current 6.5.18 internal release candidate uses the existing self-signed `CN=Account Manager Pro` certificate. Its SHA-1 thumbprint is `8468A3464E7325CD3113661EAB41B4E810241C33`; its SHA-256 certificate/DER fingerprint (also the `.cer` file SHA-256) is `7f0596650461548e178406368d4e9ad758de11b18e3801e4c7aa1581b0f11179`. Its validity is 2026-12-22 to 2029-12-22 UTC. This is not a CA-backed publisher identity, does not provide SmartScreen reputation, and may still trigger warnings after a user manually trusts it. Users must verify the certificate fingerprint before optionally importing it into their current-user TrustedPeople and Root stores. Never tell users to disable Microsoft Defender or SmartScreen.

SHA-256 checksums help detect accidental, incomplete or modified downloads; they do not establish publisher identity when both the file and checksum come from the same compromised source. For publisher identity and post-signing tamper detection, verify the Windows Digital Signatures tab or run `Get-AuthenticodeSignature` on the downloaded installer and on the extracted `Account Manager Pro.exe` and `Account Manager Pro.dll`. Treat unsigned files as unverified. The release also includes `app-integrity.json` and its detached `app-integrity.sig`, bound to a per-build public key embedded in the application; the signed app verifies them before use. Verify checksums with `python tools/verify_release_checksums.py release` (maintainers) or the PowerShell procedure in the public `INSTALLATION.md`. `python tools/audit_release_artifacts.py release` additionally rejects missing/modified/unexpected files, private-key material and source/debug files in the portable package.

Only the public `.cer` is distributed. The PFX, private signing key, password and update-signing private key must never be in source control, a release asset, an installer, a portable ZIP or an application. If anyone offers such a private key claiming it belongs to this project, treat it as compromised and do not trust it. The maintainer source repository contains additional internal threat-model and release-engineering notes; those files are not part of the public binary distribution.

## Automated checks

The repository security workflow is configured to audit pinned Python build dependencies and transitive NuGet packages, scan repository history for accidentally committed secrets, and run Ruff, Bandit and CodeQL static analysis. The release workflow is configured to run the metadata, checksum, artifact-security and signature checks, audit the portable/installer payload, generate an SBOM and provenance for release artifacts. Workflow definitions do not prove that external GitHub settings are correct or that a workflow has passed; review actual run results before a release. Results from the latest local release-readiness pass are in `docs/TEST-REPORT-6.5.18.md`.
