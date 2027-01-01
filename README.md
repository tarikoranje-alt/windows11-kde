# Windows 11 look for KDE Plasma

*[Türkçe](README.tr.md)*

Makes the KDE Plasma desktop look and behave like Windows 11. One file for every supported version: the installer finds out which Plasma you have and installs the matching parts.

![Start menu](ekran/baslat.jpg)

This is an unofficial fan project. It is not affiliated with, endorsed by or connected to Microsoft. The wallpaper, icons and cursors were drawn for this project; nothing is copied from Windows. The font is Selawik, which Microsoft released under an open licence.

## What changes

- **Taskbar**: centred apps, search box, task view, tray icons behind an arrow, show desktop at the far right. A second display gets its own taskbar (Plasma 6)
- **Start menu**: search, pinned apps, all apps, recent files, power button, right-click menu
- **Widgets panel** with eleven widgets: weather, calendar, system, to do, notes, now playing, world clock, timer, calculator, photos and recent files. Add, remove and drag them
- **Task View**: `Win + Tab`, a three-finger swipe or the taskbar button; drag a window to another desktop (Plasma 6)
- **Snap layouts**: `Win + Z`, or drag a window to the top edge. After you pick a place, the other windows are offered for the remaining space
- **Windows shortcuts** and the `Win + X` menu
- **File Explorer and Terminal**: a Windows-style command bar in Dolphin, Windows Terminal colours and tabs in Konsole
- **Quick settings**: Wi-Fi with network list, Bluetooth, airplane mode, night light, dark mode, do not disturb, brightness, volume, and a mixer with a slider for each app
- **Notifications and calendar** in one panel, with a focus timer that silences notifications
- **Every screen has a taskbar** with its own apps
- **Seven languages**: English, Turkish, German, Dutch, French, Spanish, Portuguese
- **Windows, icons, cursor, font, wallpaper, lock screen background and splash screen**, in light and dark

| | |
|---|---|
| ![Quick Settings](ekran/hizli.jpg) | ![Dark mode](ekran/koyu.jpg) |
| ![Widgets panel](ekran/widget.jpg) | ![Task View](ekran/gorev.jpg) |

## Install

**[Download Windows11-KDE.AppImage](https://github.com/tarikoranje-alt/windows11-kde/releases/latest/download/Windows11-KDE.AppImage)**

1. Double-click the downloaded file. KDE asks whether to run it, because it came from the internet: choose **Execute** (or **Launch**), then **Continue**.
2. Choose **Install now**.

It takes a few seconds and needs no password and no logging out.

Or paste this line into a terminal, it opens the same window:

```
curl -fsSL https://raw.githubusercontent.com/tarikoranje-alt/windows11-kde/main/kur.sh | bash
```

To update, download and open the newer file and choose **Update**.

## Keyboard shortcuts

Win is the Meta (Super) key.

| Keys | |
|---|---|
| Win | Start |
| Win + S, Q | Search |
| Win + A, N, W | Quick settings, notifications, widgets |
| Win + X | Start's right-click menu |
| Win + R | Run |
| Win + E, I, U, K | Files, Settings, Accessibility, Displays |
| Win + Pause | About this computer |
| Win + 1 … 9 | That app on the taskbar |
| Win + arrow keys | Maximize, minimize, snap to sides and corners |
| Win + Z | Snap layouts |
| Win + Alt + ↑ ↓ | Snap to the top or bottom half |
| Win + Shift + ↑ ↓ | Stretch to full height, restore |
| Win + Shift + ← → | Move to the other screen |
| Win + Shift + Enter | Full screen |
| Win + D, M, Shift + M | Show desktop, minimize all, restore |
| Win + Home | Minimize all but the active window |
| Win + Tab | Task View |
| Win + Ctrl + D, F4, ← → | Add, close, switch desktops |
| Win + V, Win + . | Clipboard history, emoji |
| Win + Shift + S, Win + PrtSc | Snip, whole screen |
| Win + Shift + R | Screen recording |
| Win + Space | Next keyboard layout |
| Win + Ctrl + V, Win + Alt + K | Sound output, mute the microphone |
| Win + P, L | Choose displays, lock |
| Ctrl + Shift + Esc | Task Manager |

If you changed a KDE shortcut yourself, yours is kept. When an app is not installed (Spectacle, for example), its key does nothing.

## Good to know

- After the first install, Task View takes up to half a minute to appear, because KWin does not notice new parts right away.
- Weather only works once you choose a city; its location is then sent to open-meteo.com. Without a city nothing goes online.
- On Plasma 5.27, `Win + Tab` opens KDE's own overview.
- If you already customised the toolbars of Dolphin or Konsole, they are left alone.

## Remove

Open the same file and choose **Remove**, or run `~/.local/share/windows11-kde/kaldir.sh`. Your panels, wallpaper, colours, icons, fonts and shortcuts go back to what they were before the installation. Changes you made to the panels in the meantime are lost.

## Supported versions

KDE Plasma 5.27 and 6.x. Version 1.1 was tested on 5.27.12 (Ubuntu 24.04), 6.3.4 (Fedora 42) and 6.8.4 (Fedora 44), version 1.0 also on 6.7.6 (Fedora 43), on Wayland in virtual sessions with simulated Wi-Fi, Bluetooth and battery. X11 sessions have not been tested. On GNOME use [windows11-gnome](https://github.com/tarikoranje-alt/windows11-gnome).

## Build

`paket/` holds the generated files. To generate them again, clone windows11-gnome (the artwork lives there) and run `WIN11_CORE=../windows11-gnome/core python3 uret.py`; `python3 -I kurulum/paket.py` puts them into one installer in `dist/`. The scripts in `dev/` run the tests inside containers.
