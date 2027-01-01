# install.sh, kaldir.sh ve gorunum.sh'ın ortak parçaları (tek başına çalıştırılmaz)
: "${HOME:?}"
VERI=${XDG_DATA_HOME:-$HOME/.local/share}
AYAR=${XDG_CONFIG_HOME:-$HOME/.config}
EV="$VERI/windows11-kde"
case ${LC_ALL:-${LC_MESSAGES:-${LANG:-}}} in tr*) TR=1 ;; *) TR= ;; esac
soyle() { if [ -n "$TR" ]; then echo "$1"; else echo "$2"; fi; }
dur() { soyle "$1" "$2" >&2; exit 1; }
# kurulan her şey (hepsinin adı bize ait; başkasının dosyasına dokunulmaz)
PARCALAR="plasma/desktoptheme/windows11 plasma/look-and-feel/windows11.acik plasma/look-and-feel/windows11.koyu
plasma/plasmoids/windows11.baslat plasma/plasmoids/windows11.hizli plasma/plasmoids/windows11.saat plasma/plasmoids/windows11.widget
kwin/scripts/windows11_kisayol kwin/scripts/windows11_yasla kwin/effects/windows11_gorev
aurorae/themes/Windows11-Acik aurorae/themes/Windows11-Koyu icons/Windows11 icons/Windows11-Koyu
wallpapers/Windows11 wallpapers/Windows11-Koyu color-schemes/Windows11Acik.colors color-schemes/Windows11Koyu.colors fonts/Selawik"
parca_sil() { rm -rf "${VERI:?}/${1:?}"; }

plasma_surumu() { # 6.8.4 gibi. Biri olmazsa öteki: ekransız sorgu Plasma 6.7'de çöküyor
    local p v n='[0-9]+\.[0-9]+(\.[0-9]+)*'
    command -v plasmashell >/dev/null || return
    for p in "$QT_QPA_PLATFORM" offscreen; do
        v=$({ if [ -n "$p" ]; then export QT_QPA_PLATFORM=$p; fi; timeout 10 plasmashell --version; } 2>/dev/null | grep -oE "$n" | head -n1)
        [ -n "$v" ] && { echo "$v"; return; }
    done
    sed -n 's/^X-KDE-PluginInfo-Version=//p' /usr/share/{wayland-sessions,xsessions}/plasma*.desktop 2>/dev/null | grep -oE "$n" | head -n1
}
arac() { local a; for a; do command -v "$a" 2>/dev/null && return; done; return 1; }
araclar() { # $1: 5 ya da 6
    if [ "$1" = 6 ]; then YAZ=$(arac kwriteconfig6); OKU=$(arac kreadconfig6)
    else YAZ=$(arac kwriteconfig5); OKU=$(arac kreadconfig5); fi
    QDBUS=$(arac qdbus6 qdbus-qt6 qdbus-qt5 qdbus)
}

gruplar() { G=(); local IFS='|' g; for g in $1; do G+=(--group "$g"); done; }
yaz() { # dosya 'grup|altgrup' anahtar değer: eski değeri bir kez saklar, yenisini yazar
    gruplar "$2"
    if [ -n "$ESKI" ] && ! grep -qF "$1	$2	$3	" "$ESKI" 2>/dev/null; then
        printf '%s\t%s\t%s\t%s\n' "$1" "$2" "$3" "$($OKU --file "$1" "${G[@]}" --key "$3" --default __YOK__)" >> "$ESKI"
    fi
    $YAZ --file "$1" "${G[@]}" --key "$3" "$4"
}
anahtar_sil() { gruplar "$2"; $YAZ --file "$1" "${G[@]}" --key "$3" --delete ''; }

sinyal() { command -v dbus-send >/dev/null && dbus-send --session --type=signal "$@" 2>/dev/null; true; }
haber_simge() { local i; for i in 0 1 2 3 4 5; do sinyal /KIconLoader org.kde.KIconLoader.iconChanged int32:$i; done; }
haber_yazi() { sinyal /KGlobalSettings org.kde.KGlobalSettings.notifyChange int32:1 int32:0; sinyal /KDEPlatformTheme org.kde.KDEPlatformTheme.refreshFonts; }
haber_renk() { sinyal /KGlobalSettings org.kde.KGlobalSettings.notifyChange int32:0 int32:0; }
kwin_yenile() { sinyal /KWin org.kde.KWin.reloadConfig; }
kabuk_js() { $QDBUS org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$1"; }
kabuk_var() { kabuk_js 'print(1)' 2>/dev/null | grep -q 1; }
kabuk_bekle() { local i; for i in $(seq 60); do kabuk_js 'print(panels().length + desktops().length)' 2>/dev/null | grep -q '[1-9]' && return 0; sleep .25; done; return 1; }
kabuk_dur() {
    if systemctl --user is-active -q plasma-plasmashell.service 2>/dev/null; then BIRIM=1; systemctl --user stop plasma-plasmashell.service
    else
        BIRIM=
        "$(arac kquitapp6 kquitapp5 || echo false)" plasmashell >/dev/null 2>&1 || $QDBUS org.kde.plasmashell /MainApplication quit >/dev/null 2>&1
    fi
    local i; for i in $(seq 40); do pgrep -u "$(id -u)" -x plasmashell >/dev/null || break; sleep .2; done
}
kabuk_ac() {
    if [ -n "$BIRIM" ]; then systemctl --user start plasma-plasmashell.service
    else setsid plasmashell >"${W11_KAYIT:-/dev/null}" 2>&1 < /dev/null & fi
    kabuk_bekle
}

gorunum_uygula() { # acik | koyu
    local r s c d k
    if [ "$1" = koyu ]; then r=Windows11Koyu s=Windows11-Koyu c=Windows11-Koyu d=Windows11-Koyu k=windows11.koyu; else r=Windows11Acik s=Windows11 c=Windows11-Acik d=Windows11 k=windows11.acik; fi
    yaz kdeglobals Icons Theme $s
    yaz kdeglobals KDE LookAndFeelPackage $k
    yaz ksplashrc KSplash Theme $k
    yaz ksplashrc KSplash Engine KSplashQML
    yaz kwinrc org.kde.kdecoration2 library org.kde.kwin.aurorae
    yaz kwinrc org.kde.kdecoration2 theme "__aurorae__svg__$c"
    yaz kscreenlockerrc Greeter WallpaperPlugin org.kde.image
    yaz kscreenlockerrc 'Greeter|Wallpaper|org.kde.image|General' Image "$VERI/wallpapers/$d"
    yaz kscreenlockerrc 'Greeter|Wallpaper|org.kde.image|General' PreviewImage "$VERI/wallpapers/$d"
    plasma-apply-colorscheme $r >/dev/null 2>&1
    haber_simge
    kwin_yenile
    kabuk_js "var l = desktops(); for (var i = 0; i < l.length; i++) { l[i].wallpaperPlugin = 'org.kde.image'; l[i].currentConfigGroup = ['Wallpaper', 'org.kde.image', 'General']; l[i].writeConfig('Image', 'file://$VERI/wallpapers/$d'); l[i].writeConfig('FillMode', 2); l[i].reloadConfig(); }" >/dev/null 2>&1
    echo "$1" > "$EV/gorunum"
}
