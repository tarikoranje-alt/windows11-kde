# Windows kısayolları: KDE'nin kendi kısayollarına Windows'taki tuşları verir (ortak.sh'tan sonra okunur).
# Eski tuşlar $EV/yedek/kisayollar içinde durur. Kullanıcının kendi seçtiği tuşa dokunulmaz.
KG="org.kde.kglobalaccel /kglobalaccel org.kde.KGlobalAccel"
KY="$EV/yedek/kisayollar"
bc() { busctl --user --timeout=5 "$@" 2>/dev/null; }
kisayol_var() { command -v busctl >/dev/null && [ -n "$(bc call $KG allMainComponents)" ]; }

tus_kod() { # Meta+Shift+S → Qt tuş sayısı
    local t=0 p IFS=+
    for p in $1; do case $p in
        Meta) t=$((t + 0x10000000)) ;; Ctrl) t=$((t + 0x04000000)) ;; Shift) t=$((t + 0x02000000)) ;; Alt) t=$((t + 0x08000000)) ;;
        Esc) t=$((t + 0x01000000)) ;; Tab) t=$((t + 0x01000001)) ;; Enter) t=$((t + 0x01000004)) ;; Pause) t=$((t + 0x01000008)) ;; Print) t=$((t + 0x01000009)) ;;
        Home) t=$((t + 0x01000010)) ;; Left) t=$((t + 0x01000012)) ;; Up) t=$((t + 0x01000013)) ;; Right) t=$((t + 0x01000014)) ;; Down) t=$((t + 0x01000015)) ;;
        F4) t=$((t + 0x01000033)) ;; Space) t=$((t + 32)) ;; Virgul) t=$((t + 44)) ;; *) t=$((t + $(printf '%d' "'$p"))) ;;
    esac; done; echo $t
}
sayilar() { sed -n 's/^ai [0-9]* *//p'; }                       # "ai 2 5 6" → "5 6"
ks_al() { bc call $KG shortcut as 4 "$1" "$2" "" "" | sayilar; }        # parça eylem → tuşları
ks_ver() { local a=$1 b=$2; shift 2; bc call $KG setForeignShortcut asai 4 "$a" "$b" "" "" $# "$@" >/dev/null; }
ks_sakla() { grep -qF "$1	$2	" "$KY" 2>/dev/null || printf '%s\t%s\t%s\n' "$1" "$2" "$(ks_al "$1" "$2" | xargs)" >> "$KY"; }

# Tuş kimdeyse ondan alır; ama o tuş KDE'nin varsayılanı değilse (kullanıcı seçmişse) bırakır → 1
tus_bosalt() { # tuş [parça eylem: bunda ise sorun yok]
    local k=$1 y ad par ey simdi bas kal x
    y=$(bc call $KG getGlobalShortcutsByKey i "$k"); [ -n "$y" ] || return 0
    [ "$y" = 'a(ssssssaiai) 0' ] && return 0
    # yanıt: a(ssssssaiai) 1 "eylem" "adı" "parça" "adı" "bağlam" "adı" N tuşlar… M varsayılanlar…
    IFS=$'\t' read -r ey par x < <(printf '%s' "$y" | sed -E 's/^a\(s+aiai\) [0-9]+ "(([^"\\]|\\.)*)" "(([^"\\]|\\.)*)" "(([^"\\]|\\.)*)" "([^"\\]|\\.)*" "([^"\\]|\\.)*" "([^"\\]|\\.)*" (.*)$/\1\t\5\t\9/')
    [ -n "$par" ] && [ -n "$ey" ] || return 1
    [ "$par" = "$2" ] && [ "$ey" = "$3" ] && return 0
    case $ey in 'Windows 11: '*) return 0 ;; esac
    simdi=$(ks_al "$par" "$ey"); bas=$(bc call $KG defaultShortcut as 4 "$par" "$ey" "" "" | sayilar)
    # varsayılanı boş olup KDE'nin yine de bağladığı etkinlik tuşları ayrıca tanınır
    [[ " $bas " == *" $k "* ]] || case $ey in 'next activity'|'previous activity') ;; *) return 1 ;; esac
    ks_sakla "$par" "$ey"
    kal=(); for x in $simdi; do [ "$x" = "$k" ] || kal+=("$x"); done
    ks_ver "$par" "$ey" "${kal[@]}"
}
tus_ekle() { # parça eylem tuş: eylemin tuşlarına ekler
    local k; k=$(tus_kod "$3")
    [ -n "$(bc call $KG action i "$k" | grep -F "\"$2\"")" ] && return
    tus_bosalt "$k" "$1" "$2" || return
    local s; s=$(ks_al "$1" "$2" | tr -s ' ' '\n' | grep -vx 0 | xargs)
    ks_sakla "$1" "$2"
    ks_ver "$1" "$2" $s "$k"
}
kisayol_kur() { # $1: 5 ya da 6
    kisayol_var || return 0
    touch "$KY"
    local t
    # KWin betiğimizin ve Görev Görünümü'nün kullanacağı tuşlar boşaltılır
    for t in S Q X A N W U K Pause Up Down Shift+Up Shift+Down M Shift+M Home Ctrl+D Ctrl+F4 Ctrl+V Tab; do tus_bosalt "$(tus_kod "Meta+$t")"; done
    tus_bosalt "$(tus_kod Ctrl+Shift+Esc)"
    [ "$1" = 6 ] || tus_ekle kwin Overview Meta+Tab
    tus_ekle kwin "Window Quick Tile Top" Meta+Alt+Up
    tus_ekle kwin "Window Quick Tile Bottom" Meta+Alt+Down
    tus_ekle kwin "Window Fullscreen" Meta+Shift+Enter
    tus_ekle kwin "Show Desktop" Meta+Virgul
    tus_ekle "KDE Keyboard Layout Switcher" "Switch to Next Keyboard Layout" Meta+Space
    tus_ekle kmix mic_mute Meta+Alt+K
    tus_ekle org.kde.krunner.desktop _launch Meta+R
    tus_ekle systemsettings.desktop _launch Meta+I
    tus_ekle org.kde.dolphin.desktop _launch Meta+E
    tus_ekle org.kde.plasma.emojier.desktop _launch Meta+.
    tus_ekle org.kde.spectacle.desktop RectangularRegionScreenShot Meta+Shift+S
    tus_ekle org.kde.spectacle.desktop RecordRegion Meta+Shift+R
    tus_ekle org.kde.spectacle.desktop FullScreenScreenShot Meta+Print
}
kwin_parca() { # yükle|kaldir
    local a=windows11_kisayol y=windows11_yasla g=windows11_gorev i
    $QDBUS org.kde.KWin /Scripting org.kde.kwin.Scripting.unloadScript $a >/dev/null 2>&1
    $QDBUS org.kde.KWin /Scripting org.kde.kwin.Scripting.unloadScript $y >/dev/null 2>&1
    $QDBUS org.kde.KWin /Effects org.kde.kwin.Effects.unloadEffect $g >/dev/null 2>&1
    [ "$1" = yukle ] || return 0
    $QDBUS org.kde.KWin /Scripting org.kde.kwin.Scripting.loadScript "$VERI/kwin/scripts/$a/contents/code/main.js" $a >/dev/null 2>&1
    $QDBUS org.kde.KWin /Scripting org.kde.kwin.Scripting.loadDeclarativeScript "$VERI/kwin/scripts/$y/contents/ui/main.qml" $y >/dev/null 2>&1
    $QDBUS org.kde.KWin /Scripting org.kde.kwin.Scripting.start >/dev/null 2>&1
    [ -d "$VERI/kwin/effects/$g" ] || return 0
    # KWin efekt listesini 15-20 saniye bellekte tutuyor: yeni gelen görünene dek arkada denenir, kurulum beklemez
    (
        for i in $(seq 40); do
            [ -d "$VERI/kwin/effects/$g" ] || exit
            $QDBUS org.kde.KWin /Effects org.kde.kwin.Effects.loadEffect $g
            [ "$($QDBUS org.kde.KWin /Effects org.kde.kwin.Effects.isEffectLoaded $g)" = true ] && exit
            sleep 1.5
        done
    ) >/dev/null 2>&1 </dev/null &
}
kisayol_geri() {
    kisayol_var || return 0
    local a e t
    bc call org.kde.kglobalaccel /component/kwin org.kde.kglobalaccel.Component shortcutNames | grep -oE '"Windows 11: [^"]*"' | tr -d '"' | while read -r e; do bc call $KG unregister ss kwin "$e" >/dev/null; done
    [ -f "$KY" ] || return 0
    # önce hepsi boşaltılır, sonra eskiler verilir: tuşlar birbirinin yerine geçmiş olabilir
    while IFS=$'\t' read -r a e t; do ks_ver "$a" "$e"; done < "$KY"
    while IFS=$'\t' read -r a e t; do ks_ver "$a" "$e" $t; done < "$KY"
}
