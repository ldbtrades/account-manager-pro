# Account Manager Pro on Linux

**Status:** Linux desktop preview for Account Manager Pro 6.5.18.

The Linux build uses the Python/Tk compatibility workspace from the same account
engine as the Windows application. It includes the account workspace, availability
and session state, managed Chromium-family browser profiles, Task Queue, Activity
history, backups and the Tools workspace. It is a real desktop application, not a
port of the WinUI 3 shell. Windows-only features (WinUI, Authenticode signing, the
Inno Setup installer, Proton VPN automation, Windows VPN settings shortcuts, DPAPI
and the Windows update/rollback path) are not available in this Linux build.

## Download

Get the Linux preview from the
[**v6.5.18-linux.1 GitHub prerelease**](https://github.com/ldbtrades/account-manager-pro/releases/tag/v6.5.18-linux.1).

| Asset | Use |
| --- | --- |
| **account-manager-pro-linux-x86_64-6.5.18.tar.gz** | Portable Linux bundle for x86_64 systems |
| **account-manager-pro-linux-x86_64-6.5.18.tar.gz.sha256** | SHA-256 checksum for the bundle |

Verify the download before running it:

```bash
sha256sum -c account-manager-pro-linux-x86_64-6.5.18.tar.gz.sha256
```

Then extract and start the application:

```bash
tar -xzf account-manager-pro-linux-x86_64-6.5.18.tar.gz
cd account-manager-pro-linux-x86_64-6.5.18
./account-manager-pro
```

The bundle is not code-signed. The `.sha256` file verifies the download against
the published release asset; it does not provide publisher identity.

## Install

From the extracted bundle, install for the current user:

```bash
./install-linux.sh
```

This installs the binary to `~/.local/bin/account-manager-pro`, the icon under
`~/.local/share/icons/hicolor/256x256/apps`, and a desktop entry under
`~/.local/share/applications`. Start Account Manager Pro from the applications
menu or with `~/.local/bin/account-manager-pro`.

## Requirements

- A 64-bit Linux desktop session (X11 or XWayland).
- A Chromium-family browser for managed profiles: Google Chrome, Chromium,
  Microsoft Edge or Brave. Set `AMP_BROWSER=/path/to/browser` to choose one
  explicitly.
- Internet access for public IP and connection checks.

The bundle includes its own Python and Tk runtime. Running from a source checkout
instead needs Python 3.12 or newer with Tk 8.6.

## Data directory

On Linux the application follows the XDG Base Directory specification:

```text
${XDG_DATA_HOME:-$HOME/.local/share}/AccountManagerPro
```

`AMP_DATA_DIR` overrides the location for isolated demo or test runs:

```bash
AMP_DATA_DIR=/tmp/account-manager-pro-demo ./account-manager-pro
```

The loopback browser bridge token is stored in `browser_bridge.json` in the data
directory with owner-only permissions (`0600`). Linux does not have Windows DPAPI,
so do not copy the data directory to another user or machine.

## Screenshots

These captures use demo data only (`example.com` addresses and RFC 5737
documentation IPs).

![Linux Accounts workspace with demo accounts](screenshots/linux-accounts.png)

![Linux Task Queue with saved demo prompts](screenshots/linux-task-queue.png)

## Known limitations

- The Linux interface is the compatibility workspace, not a pixel-for-pixel WinUI
  port. Some panel text is clipped at narrow window sizes.
- Proton VPN and Windows VPN settings integration are not available.
- Desktop-startup registration and the Windows update/rollback path are not
  implemented on Linux.
- Windows signing/installer and release metadata are not part of the Linux bundle.
- Browser profile isolation and Task Queue dispatch require a Chromium-family
  browser; Chrome's extension-page restrictions still apply on Linux.
