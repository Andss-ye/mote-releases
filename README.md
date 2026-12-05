<div align="center">

<img src="assets/icon.png" width="128" alt="Mote app icon">

# Mote

**Downloads that clean themselves.**<br>
Set an expiration date on what you download. When time is up, Mote sends it to the Trash.

[![Download for macOS](https://img.shields.io/badge/Download-Mote.dmg-2ea043?style=for-the-badge&logo=apple&logoColor=white)](https://github.com/Andss-ye/mote-releases/releases/latest/download/Mote.dmg)
[![Download for Linux](https://img.shields.io/badge/Download-.tar.gz-2ea043?style=for-the-badge&logo=linux&logoColor=white)](https://github.com/Andss-ye/mote-releases/releases/download/linux-v0.1.0/mote-linux-x86_64-0.1.0.tar.gz)

[![Latest release](https://img.shields.io/github/v/release/Andss-ye/mote-releases?label=release&color=2ea043)](https://github.com/Andss-ye/mote-releases/releases/latest)
[![Downloads](https://img.shields.io/github/downloads/Andss-ye/mote-releases/total?color=2ea043)](https://github.com/Andss-ye/mote-releases/releases)
![macOS 26+](https://img.shields.io/badge/macOS-26%2B-blue)
![Apple Silicon](https://img.shields.io/badge/Apple%20Silicon-M1%2B-blue)
![Linux x86_64 · Wayland](https://img.shields.io/badge/Linux-x86__64%20%C2%B7%20Wayland-blue)
[![License: Freeware](https://img.shields.io/badge/license-freeware-lightgrey)](LICENSE)

<img src="assets/island.png" width="480" alt="Mote's island showing a new file with the 1h, 1d, 1w and Other actions">

</div>

> The interface is currently in Spanish. English is on the list.

## What it does

A file lands in `~/Downloads` and a small island appears at the top of your screen. Pick how long you want to keep it. When the time is up, the file goes to the Trash. Ignore the island and the file simply stays.

- **Native and tiny.** Pure AppKit, no Dock icon, no database, about 10 MB of memory and practically zero wake-ups when idle.
- **Safe by design.** It never deletes a file without an expiration you chose, never touches anything outside Downloads, and everything goes to the Trash, so you can still get it back.
- **No settings to manage.** Four shortcuts and you are done.

## Install

Paste this in Terminal:

```sh
curl -fsSL https://raw.githubusercontent.com/Andss-ye/mote-releases/main/install.sh | sh
```

On a Mac it downloads the latest `Mote.dmg`, copies Mote to **Applications** and opens it; on Linux the same command installs the Linux version (see [Linux](#linux)). Because `curl` does not mark the download as coming from a browser, macOS shows no warning. Read [`install.sh`](install.sh) first if you like: it is short.

Prefer the DMG? Its window shows these same steps.

1. [Download `Mote.dmg`](https://github.com/Andss-ye/mote-releases/releases/latest/download/Mote.dmg), open it and drag **Mote** to **Applications**.
2. Open Mote. macOS will block it the first time because the app is not notarized (see the [FAQ](#faq)). Click **Done**, not **Move to Trash**. Then go to **System Settings → Privacy & Security**, scroll down to the Mote message and click **Open Anyway**.
3. Allow access to the Downloads folder when macOS asks.

Requires macOS 26 or later on a Mac with Apple Silicon (M1 or newer).

## Linux

The same command works on Linux:

```sh
curl -fsSL https://raw.githubusercontent.com/Andss-ye/mote-releases/main/install.sh | sh
```

It downloads the newest `linux-v*` release, checks its SHA-256, installs Mote for your user (no root) in `~/.local/opt/mote`, runs `mote doctor` and, if your session passes, starts Mote and opens it at login. `MOTE_NO_START=1` only installs; `MOTE_VERSION=0.1.0` installs that version.

**Requirements**

- x86_64 with glibc 2.31 or newer (Debian 11, Ubuntu 20.04, Fedora 32 or later, current Arch).
- A Wayland session whose compositor supports `wlr-layer-shell`: Hyprland (tested live), Sway, KDE Plasma 6, COSMIC or niri. GNOME and X11 are not supported.
- A StatusNotifierItem tray for the icon (optional: `mote open` shows the same panel).

Run `mote doctor` to check your session. On Hyprland the `Ctrl Alt` shortcuts register themselves while the island is on screen; elsewhere, bind them to `mote key <id>` (see `mote --help`).

Prefer to install by hand? Download [`mote-linux-x86_64-0.1.0.tar.gz`](https://github.com/Andss-ye/mote-releases/releases/download/linux-v0.1.0/mote-linux-x86_64-0.1.0.tar.gz) and [`SHA256SUMS`](https://github.com/Andss-ye/mote-releases/releases/download/linux-v0.1.0/SHA256SUMS), then:

```sh
sha256sum -c SHA256SUMS
tar xzf mote-linux-x86_64-*.tar.gz && mote-*/install.sh
mote doctor && mote login on && systemctl --user start mote
```

To update, run the install command again. To uninstall, run `~/.local/opt/mote/uninstall.sh` (add `--purge` to also delete your preferences).

## Usage

| Shortcut | Action |
|---|---|
| `⌃⌥1` / `⌃⌥2` / `⌃⌥3` | Expire in 1 hour / 1 day / 1 week |
| `⌃⌥T` | Custom duration: `30m`, `2h`, `3d`, `1w`, `1mo` (minutes, hours, days, weeks, 30-day months) |
| `⌃⌥H` | Help: lists the shortcuts and pauses the countdown until you close it |
| no action (8 s) | The file is kept |

The menu bar icon offers **Open at login**, **Check for updates…** and **Quit**. Mote only deletes while it is running; when you reopen it, it sweeps whatever expired in the meantime, so a deadline is never lost, only delayed.

## Updates

Mote updates itself with [Sparkle](https://sparkle-project.org). It checks once a day and on demand from the menu bar icon. Every update is verified with an EdDSA signature before it is installed.

## Privacy

Everything happens on your Mac. The only network request is the update check, which downloads this project's `appcast.xml` from GitHub and sends nothing about you. On Linux Mote makes no network requests at all: it only talks to the D-Bus session bus, the Wayland socket and its own local socket.

## FAQ

**Does it work on Linux?**
Yes, on x86_64 with a Wayland compositor that supports `wlr-layer-shell` (Hyprland, Sway, KDE Plasma 6, COSMIC, niri). See [Linux](#linux). GNOME and X11 are not supported. On Linux the shortcuts are `Ctrl Alt` instead of `⌃⌥`, and updates come from running the install command again.

**Why does macOS warn me when I install from the DMG?**
Mote is not notarized by Apple, which requires a paid developer account. It is signed with its own certificate, and every update is verified with a separate cryptographic signature. The install command above avoids the warning; updates from inside Mote never show it. If you would rather not run it, that is a fair call.

**What exactly can Mote delete?**
Only files inside `~/Downloads` that you gave an expiration date, and only by moving them to the Trash. The date is stored as an extended attribute (`com.mote.expires`) on the file itself, so there is no database, and a file you modify after marking it stops expiring.

**Does it work on Intel Macs?**
No. Mote is built for Apple Silicon only.

**How do I uninstall it?**
Quit Mote from the menu bar and drag it from Applications to the Trash. Files keep a harmless `com.mote.expires` attribute that you can ignore.

## Feedback

Found a bug or have an idea? [Open an issue](https://github.com/Andss-ye/mote-releases/issues/new/choose).

## Made by Andrew

[LinkedIn](https://linkedin.com/in/andss-ye) · [Portfolio](https://andssye.vercel.app/) · [GitHub](https://github.com/Andss-ye)

## License

Mote is proprietary freeware: free for personal use. Copying, redistributing, modifying, reverse engineering and commercial use are not allowed. See [LICENSE](LICENSE) and [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).
