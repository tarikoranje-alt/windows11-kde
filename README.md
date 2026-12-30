# Windows 11 look for KDE Plasma

*[Türkçe](README.tr.md)*

Makes the KDE Plasma desktop look and behave like Windows 11. One file for every supported version: the installer finds out which Plasma you have and installs the matching parts.

![Start menu](ekran/baslat.jpg)

This is an unofficial fan project. It is not affiliated with, endorsed by or connected to Microsoft. The wallpaper, icons and cursors were drawn for this project; nothing is copied from Windows. The font is Selawik, which Microsoft released under an open licence.

## What changes

- **Taskbar**: centred apps, search box, task view, tray icons behind an arrow, show desktop at the far right
- **Start menu**: search, pinned apps, all apps, recent files, power button, right-click menu
- **Quick Settings**: Wi-Fi with network list, Bluetooth, airplane mode, night light, dark mode, do not disturb, brightness and volume
- **Notifications and calendar** in one panel
- **Windows, icons, cursor, font, wallpaper, lock screen background and splash screen**, in light and dark

| | |
|---|---|
| ![Quick Settings](ekran/hizli.jpg) | ![Dark mode](ekran/koyu.jpg) |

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

## Remove

Open the same file and choose **Remove**, or run `~/.local/share/windows11-kde/kaldir.sh`. Your panels, wallpaper, colours, icons and fonts go back to what they were before the installation. Changes you made to the panels in the meantime are lost.

## Supported versions

KDE Plasma 5.27 and 6.x. Tested on 5.27.12 (Ubuntu 24.04), 6.3.4 (Fedora 42), 6.7.6 (Fedora 43) and 6.8.4 (Fedora 44), on Wayland in virtual sessions with simulated Wi-Fi, Bluetooth and battery. X11 sessions have not been tested. On GNOME use [windows11-gnome](https://github.com/tarikoranje-alt/windows11-gnome).

## Build

`paket/` holds the generated files. To generate them again, clone windows11-gnome (the artwork lives there) and run `WIN11_CORE=../windows11-gnome/core python3 uret.py`; `python3 -I kurulum/paket.py` puts them into one installer in `dist/`. The scripts in `dev/` run the tests inside containers.
