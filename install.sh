#!/bin/bash
# KDE Plasma için Windows 11 görünümü: kurar ya da günceller. Parola istemez, yalnız ev klasörüne yazar.
B=$(cd "$(dirname "$(readlink -f "$0")")" && pwd)
. "$B/ortak.sh"
. "$B/kisayol.sh"
. "$B/uygulama.sh"
[ "$(id -u)" != 0 ] || dur "Bunu yönetici olarak değil, kendi hesabınızla çalıştırın." "Run this as your normal user, not as root."
SURUM=$(plasma_surumu)
[ -n "$SURUM" ] || dur "KDE Plasma bulunamadı. Bu görünüm yalnız KDE masaüstünde çalışır." "KDE Plasma was not found. This look only works on the KDE desktop."
ANA=${SURUM%%.*}; ALT=${SURUM#*.}; ALT=${ALT%%.*}
[ "$ANA" = 6 ] || { [ "$ANA" = 5 ] && [ "$ALT" -ge 27 ]; } || dur "KDE Plasma $SURUM desteklenmiyor (5.27 ve sonrası gerekir)." "KDE Plasma $SURUM is not supported (5.27 or newer is needed)."
araclar "$ANA"
[ -n "$YAZ" ] && [ -n "$OKU" ] && [ -n "$QDBUS" ] || dur "KDE'nin ayar araçları bulunamadı (kwriteconfig, qdbus)." "KDE's settings tools were not found (kwriteconfig, qdbus)."
kabuk_var || dur "KDE masaüstü açık değil. KDE oturumundayken yeniden deneyin." "The KDE desktop is not running. Try again inside a KDE session."
soyle "KDE Plasma $SURUM bulundu, buna uygun parçalar kuruluyor…" "Found KDE Plasma $SURUM, installing the matching parts…"

YENI=1; [ -f "$EV/kuruldu" ] && YENI=
mkdir -p "$EV/yedek"
ESKI="$EV/yedek/degerler"
if [ ! -f "$EV/yedek/tamam" ]; then      # yarıda kalmış bir kurulumdan sonra asıl yedeğin üstüne yazılmaz
    : > "$ESKI"
    for f in plasma-org.kde.plasma.desktop-appletsrc plasmashellrc kdeglobals; do
        if [ -f "$AYAR/$f" ]; then cp "$AYAR/$f" "$EV/yedek/$f"; else : > "$EV/yedek/$f"; fi
    done
    touch "$EV/yedek/tamam"
fi

for d in $PARCALAR; do
    k="$B/paket/ortak/$d"; [ -e "$k" ] || k="$B/paket/$ANA/$d"
    [ "$ANA$d" = 5kwin/effects/windows11_gorev ] && continue      # Plasma 5'te KDE'nin genel bakışı kullanılır
    [ -e "$k" ] || dur "Kurulum dosyası eksik: $d" "Installer file missing: $d"
    parca_sil "$d"; mkdir -p "$(dirname "$VERI/$d")"
    cp -r "$k" "$VERI/$d" || dur "Dosyalar yazılamadı. Diskte yer var mı?" "Could not write the files. Is the disk full?"
done
cp "$B/ortak.sh" "$B/kisayol.sh" "$B/uygulama.sh" "$B/gorunum.sh" "$B/kaldir.sh" "$EV/"; cp "$B/paket/surum" "$EV/surum"
chmod +x "$EV/gorunum.sh" "$EV/kaldir.sh"
echo "$ANA" > "$EV/ana"
command -v fc-cache >/dev/null && fc-cache "$VERI/fonts" >/dev/null 2>&1

if [ "$ANA" = 6 ]; then Y() { echo "Selawik,$1,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"; }; else Y() { echo "Selawik,$1,-1,5,50,0,0,0,0,0"; }; fi
for a in font menuFont toolBarFont; do yaz kdeglobals General $a "$(Y 10)"; done
yaz kdeglobals General smallestReadableFont "$(Y 8)"
yaz kdeglobals WM activeFont "$(Y 9)"
yaz kdeglobals KDE SingleClick false
yaz kwinrc org.kde.kdecoration2 ButtonsOnLeft M
yaz kwinrc org.kde.kdecoration2 ButtonsOnRight IAX
yaz kwinrc org.kde.kdecoration2 BorderSizeAuto false
yaz kwinrc org.kde.kdecoration2 BorderSize Tiny
yaz kwinrc Effect-overview BorderActivate 9
yaz kwinrc Plugins windows11_kisayolEnabled true
yaz kwinrc Plugins windows11_yaslaEnabled true
[ "$ANA" = 6 ] && yaz kwinrc Plugins windows11_gorevEnabled true
uygulama_kur "$ANA"
G=acik; [ -z "$YENI" ] && [ -f "$EV/gorunum" ] && G=$(cat "$EV/gorunum")
yaz plasmarc Theme name windows11
yaz kcminputrc Mouse cursorTheme Windows11
plasma-apply-desktoptheme windows11 >/dev/null 2>&1
plasma-apply-cursortheme Windows11 >/dev/null 2>&1
gorunum_uygula "$G"
haber_yazi

kabuk_dur; kabuk_ac       # yeni yazı tipi ve dosyalar için masaüstü kabuğu yeniden açılır
if [ -n "$YENI" ]; then   # güncellemede kullanıcının görev çubuğu düzenine dokunulmaz
    kabuk_js "$(cat "$B/duzen.js")" > "$EV/duzen.log" 2>&1
    if read -r p w < <(sed -n 's/.*EKRAN //p' "$EV/duzen.log") && [ -n "$w" ]; then
        sleep .5; kabuk_dur
        $YAZ --file plasma-org.kde.plasma.desktop-appletsrc --group Containments --group "$p" --key lastScreen "$w"
        kabuk_ac
    fi
    kabuk_var || kabuk_ac
else                      # 1.0'dan gelene widget düğmesi (bir kez; kullanıcı sonra kaldırırsa geri gelmez)
    [ -f "$EV/widget" ] || kabuk_js 'var v = 0; panels().forEach(function (p) { v += p.widgets("windows11.widget").length }); if (!v) panels().some(function (p) { if (!p.widgets("windows11.baslat").length) return false; print("SIRA " + p.id + " " + p.addWidget("windows11.widget").id); return true })' 2>/dev/null | sed -n 's/^SIRA //p' > "$EV/sira"
    # düğme en sola: sıra, kabuk kapalıyken ayar dosyasına yazılır
    if [ -f "$EV/sira" ] && read -r p w < "$EV/sira" && [ -n "$w" ]; then
        sleep .5; kabuk_dur
        g=(--file plasma-org.kde.plasma.desktop-appletsrc --group Containments --group "$p" --group General --key AppletOrder)
        s=$($OKU "${g[@]}"); s=";$s;"; s=${s//;$w;/;}; s=${s#;}; s=${s%;}
        [ -n "$s" ] && $YAZ "${g[@]}" "$w;$s"
        kabuk_ac
    fi
    rm -f "$EV/sira"
fi
touch "$EV/widget"
kwin_parca kaldir; kisayol_kur "$ANA"; kwin_parca yukle      # kabuk açıldıktan sonra: açılırken kendi tuşlarını geri alıyor
# Windows'taki gibi masaüstünde geri dönüşüm kutusu (zaten varsa eklenmez)
M=$(xdg-user-dir DESKTOP 2>/dev/null); [ -n "$M" ] && [ "$M" != "$HOME" ] || M="$HOME/Desktop"
if [ -d "$M" ] && ! grep -qsF 'URL=trash:/' "$M"/*.desktop; then
    printf '[Desktop Entry]\nType=Link\nName=Recycle Bin\nName[tr]=Geri Dönüşüm Kutusu\nName[de]=Papierkorb\nName[nl]=Prullenbak\nName[fr]=Corbeille\nName[es]=Papelera de reciclaje\nName[pt]=Reciclagem\nName[pt_BR]=Lixeira\nIcon=user-trash-full\nEmptyIcon=user-trash\nURL=trash:/\n' > "$M/windows11-geri-donusum.desktop"
    printf '%s\n' "$M/windows11-geri-donusum.desktop" > "$EV/masaustu"
fi
touch "$EV/kuruldu"
kabuk_js 'var n = 0; panels().forEach(function (p) { p.widgets().forEach(function (w) { if (w.type.indexOf("windows11.") === 0) n++ }) }); print(n)' 2>/dev/null | grep -q '[1-9]' ||
    dur "Görev çubuğu oluşturulamadı. Eski hâline döndürmek için: $EV/kaldir.sh" "The taskbar could not be created. To go back: $EV/kaldir.sh"
soyle "Hazır. Windows 11 görünümü açık." "Done. The Windows 11 look is on."
