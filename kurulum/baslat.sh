#!/bin/bash
# Kurulum penceresini açar. paket.py bu dosyanın sonuna bütün kurulumu ekleyip tek dosya yapar:
# Windows11-KDE.AppImage. Gerçek bir AppImage değil; Dolphin bu uzantıyı çift tıklayınca çalıştırıyor,
# .sh dosyasını ise metin olarak açabiliyor.
K=$(readlink -f "$0")
soyle() { case ${LC_ALL:-${LC_MESSAGES:-${LANG:-}}} in tr*) S=$1 ;; *) S=$2 ;; esac; echo "$S"; }
goster() { soyle "$@"; if command -v kdialog >/dev/null; then kdialog --title "Windows 11" --msgbox "$S" 2>/dev/null; else notify-send "Windows 11" "$S" 2>/dev/null; fi; }
[ "$(id -u)" != 0 ] || { goster "Bunu yönetici olarak değil, kendi hesabınla aç." "Open this as your normal user, not as root."; exit 1; }
D=$(mktemp -d "${TMPDIR:-/tmp}/win11-kde.XXXXXX") || exit 1
trap 'rm -rf "${D:?}"' EXIT
N=$(grep -anm1 '^__YUK__$' "$K" | cut -d: -f1)
if [ -n "$N" ]; then
    tail -n +$((N + 1)) "$K" | tar -xz -C "$D" 2>/dev/null || { goster "Dosya eksik inmiş, yeniden indir." "The download is incomplete, please download it again."; exit 1; }
else
    B=$(dirname "$K")/..; cp -r "$B"/{paket,kurulum,duzen.js,gorunum.sh,install.sh,kaldir.sh,ortak.sh,kisayol.sh,uygulama.sh} "$D/"
fi
V=$(. "$D/ortak.sh"; plasma_surumu 2>/dev/null)
[ -n "$V" ] || { goster "KDE Plasma bulunamadı. Bu görünüm yalnız KDE masaüstünde çalışır." "KDE Plasma was not found. This look only works on the KDE desktop."; exit 1; }
A=${V%%.*}
if [ -d "$D/paket/kurucu$A" ] && command -v plasmawindowed >/dev/null; then
    mkdir -p "$D/veri/plasma/plasmoids"; mv "$D/paket/kurucu$A" "$D/veri/plasma/plasmoids/windows11.kurucu"
    if [ -n "${XDG_DATA_DIRS+x}" ]; then printf 'export XDG_DATA_DIRS=%q\n' "$XDG_DATA_DIRS"; else echo 'unset XDG_DATA_DIRS'; fi > "$D/ortam"
    C=${XDG_CONFIG_HOME:-$HOME/.config}; once=$(ls "$C"/plasmawindowed* 2>/dev/null)
    XDG_DATA_DIRS="$D/veri:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}" plasmawindowed windows11.kurucu >"$D/pencere.log" 2>&1 </dev/null &
    echo $! > "$D/pencere"; wait $! 2>/dev/null
    while [ -f "$D/calisiyor" ]; do sleep .3; done      # pencere erken kapatıldıysa kurulum bitsin
    [ -n "$once" ] || rm -f "$C"/plasmawindowed-appletsrc "$C"/plasmawindowedrc
    [ -f "$D/acildi" ] && exit 0
fi
# pencere açılamadıysa penceresiz kur, sonucu söyle
S=$(bash "$D/install.sh" 2>&1 </dev/null | tail -n 1); goster "$S" "$S"
