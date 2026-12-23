# Security policy

Account Manager Pro handles local account metadata and browser profiles. Please treat security reports and diagnostic material with care.

## Supported versions

Security fixes are developed against the latest stable release. Older versions may not receive fixes. During pre-release testing, include the exact application version and Windows build you tested. A release candidate is not considered a supported stable release unless its release notes say so.

## Report a vulnerability privately

Please do not open a public issue for a suspected vulnerability. If GitHub private vulnerability reporting is enabled, use **Security → Report a vulnerability** in this repository.

Include:

- The affected application version and Windows version/build.
- A concise description of the security impact.
- Reproduction steps and any prerequisites.
- Relevant logs or proof of concept, after removing private data.

If private vulnerability reporting is unavailable, use the maintainer contact channel shown on the project's GitHub profile and ask for a private reporting route. Do not send passwords, session cookies, private keys or other secrets in a public issue or discussion.

Please allow the maintainer a reasonable opportunity to investigate and prepare a fix before disclosing details publicly. No fixed response or remediation deadline is promised.

## Data that needs protection

The application stores data locally under `%LOCALAPPDATA%\AccountManagerPro`. Depending on use, this may include account identifiers, proxy and VPN settings, session history, logs, backups and browser profiles. Browser profiles can contain authenticated session cookies and should be treated like credentials.

Diagnostic exports may contain account email addresses, public IP addresses and local file paths. Review and redact them before sharing. Never attach browser profiles, cookies, private backups or unredacted diagnostic bundles to a public report.

## Release and repository security

The development repository and its build tooling are maintained separately from the public distribution repository. The public repository should contain only approved release assets and customer-facing documentation. Do not commit private signing keys, PFX files, passwords, update-signing secrets, user data, browser profiles or internal diagnostics.

The release process is designed to check dependency pins, scan repository history for exposed secrets, run static analysis, verify release metadata and checksums, audit packaged files, sign application artifacts and generate software-bill-of-materials and provenance files where configured. A workflow definition describes intended automation; it is not evidence that a workflow has run successfully or that repository protections and secrets are configured correctly. Check the actual CI and release run results.

## Code-signing certificate for 6.5.18

The 6.5.18 release candidate uses a self-signed certificate with subject `CN=Account Manager Pro`:

- SHA-1 thumbprint: `8468A3464E7325CD3113661EAB41B4E810241C33`
- SHA-256 certificate fingerprint and `.cer` file hash: `7f0596650461548e178406368d4e9ad758de11b18e3801e4c7aa1581b0f11179`
- Validity: 2026-12-22 to 2029-12-22 (UTC)

This certificate is not issued by a public certificate authority. It does not establish a CA-backed publisher identity or provide SmartScreen reputation. Windows may warn even if the user has chosen to trust the certificate. Users should compare the fingerprint with the value published in the release documentation before importing the public certificate. Never advise users to disable Microsoft Defender or SmartScreen.

Only the public `.cer` file may be distributed. The PFX, private code-signing key, key password and update-signing private key must remain outside source control and all release packages. If private signing material is exposed, treat it as compromised, stop using it and follow the maintainer's key-rotation and incident-response process.

SHA-256 checksums detect corruption or changes relative to the checksum file. They do not establish publisher identity if both the release and checksum file are obtained from the same compromised location. Verify Authenticode signatures and the certificate fingerprint as described in [INSTALLATION.md](INSTALLATION.md).

## Automated security checks

The maintainer repository contains security and release workflows for dependency auditing, secret scanning, static analysis, release-artifact checks and signing. Their status must be confirmed from actual workflow runs. Do not interpret the presence of a workflow file as proof that a scan passed.

For security questions that are not vulnerability reports, use the project's normal support contact. Please avoid posting sensitive account or device information publicly.
