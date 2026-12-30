#!/bin/bash
# Hızlı ayarlardaki düğmelerin yaptığı işler: gorunum.sh durum | acik | koyu | gece-ac | gece-kapat
. "$(dirname "$(readlink -f "$0")")/ortak.sh"
araclar "$(cat "$EV/ana" 2>/dev/null || echo "${KDE_SESSION_VERSION:-6}")"
ESKI=
gece() {
    $YAZ --file kwinrc --group NightColor --key Active "$1"
    [ "$1" = true ] && $YAZ --file kwinrc --group NightColor --key Mode Constant
    # KWin'e yalnız bu ayarın değiştiğini bildir
    busctl --user emit /kwinrc org.kde.kconfig.notify ConfigChanged 'a{saay}' 1 NightColor 2 6 65 99 116 105 118 101 4 77 111 100 101 2>/dev/null
    kwin_yenile
}
case $1 in
    durum) [ "$($OKU --file kwinrc --group NightColor --key Active)" = true ] && echo gece=1 || echo gece=0 ;;
    acik|koyu) gorunum_uygula "$1" ;;
    gece-ac) gece true ;;
    gece-kapat) gece false ;;
esac
