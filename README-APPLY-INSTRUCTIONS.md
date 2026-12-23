# Account Manager Pro GitHub polish pack

This pack prepares a focused cleanup for `ldbtrades/account-manager-pro`.

## Included

- `README.md`: GitHub landing page using the real application icon and exact GitHub Release asset filenames.
- `INSTALLATION.md`: download verification commands updated for the filenames used by the v6.5.18 release.
- `SHA256SUMS.txt`: corrected 11-file manifest. The filename entries match the actual uploaded release assets; README and installation hashes are regenerated.
- `assets/account-manager-pro.png`: 256×256 PNG exported from the application's existing `app.ico`.
- `.github/workflows/release-validation.yml`: documentation checks on pushes/PRs and downloadable-release checksum validation.
- `.github/ISSUE_TEMPLATE/`: bug report, feature request and security/installation contact routing.
- `screenshots/ADD-REAL-SCREENSHOTS.txt`: capture checklist. No real UI screenshots were present in the supplied source archive, so this pack does not invent them.
- `APPLY-REPOSITORY-POLISH.ps1`: authenticated GitHub CLI script to apply metadata, remove redundant root binaries, publish corrected release docs/checksums, mark v6.5.18 as a prerelease, and protect `main`.

## Apply

1. Download and install GitHub CLI: https://cli.github.com/.
2. Clone `https://github.com/ldbtrades/account-manager-pro.git` and make sure the working tree is clean and checked out on `main`.
3. Extract this ZIP to a separate folder (for example, `C:\Temp\amp-github-polish`). Do not extract the helper files into the repository itself.
4. Open PowerShell, change directory to your local repository clone, and run:

   `gh auth login`

   Sign in with an account that has **Admin** access to the repository.
5. Run the script using its full path, for example:

   `powershell -ExecutionPolicy Bypass -File C:\Temp\amp-github-polish\APPLY-REPOSITORY-POLISH.ps1`

The script commits and pushes the documentation/workflow changes to `main`, uploads the corrected README, installation guide and checksum manifest to the existing v6.5.18 GitHub Release, marks that release as a prerelease, enables Issues and attempts to enable private vulnerability reporting. It then applies branch protection requiring pull requests, linear history and resolved conversations while blocking force pushes and deletion. It does not configure a required CI status check until the workflow has run successfully.

## Important notes

- The script removes only the duplicate installer, portable ZIP pointer and public certificate from the repository root. The release downloads remain on the GitHub Releases page.
- Deleting root copies does **not** remove old blobs from Git history or shrink already-cloned repositories. A history rewrite would be a separate, disruptive operation and is not included.
- The source repository remains separate. This pack does not add application source code to the public distribution repository.
- The code-signing certificate is public. Do not add PFX files, private signing keys, passwords, user data or browser profiles.
- The `main` protection uses zero required approvals so a solo maintainer can merge their own PRs, but direct pushes are blocked for admins as well. If you prefer direct pushes, adjust the rule before applying.
- Genuine application screenshots still need to be captured from the Windows build using demo data. Do not publish real account information.
- Review the GitHub release page after applying the script and confirm that all assets are present and that the prerelease label appears.

## Checks performed while preparing this pack

- Confirmed the repository is public and the default branch is `main`.
- Confirmed GitHub Releases contains the installer, portable ZIP, public certificate and documentation assets.
- Confirmed the source archive includes `app.ico` but no application screenshots.
- Corrected the manifest filenames to match the release asset names that use dots (`Account.Manager.Pro...`).
- Verified the binary and unchanged-document hashes against the current release assets; regenerated the README and installation-guide hashes after editing.
