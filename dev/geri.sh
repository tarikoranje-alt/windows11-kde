#!/bin/bash
# Kutunun içinde: kullanıcının kendi ayarları varken kur → güncelle → kaldır; ayarlar ve paneller eskisiyle aynı mı?
export QT_QPA_PLATFORM=wayland XDG_CURRENT_DESKTOP=KDE WAYLAND_DISPLAY=wayland-0 DBUS_SESSION_BUS_ADDRESS=unix:path=/tmp/run/bus HOME=/tmp/ev KDE_SESSION_VERSION=$([ $V = 527 ] && echo 5 || echo 6)
I=/proje/dev/ic.sh; G=0; K=0; bak() { if [ "$2" = "$3" ]; then echo "  geçti  $1"; G=$((G+1)); else echo "  KALDI  $1"; diff <(echo "$3") <(echo "$2") | head -12; K=$((K+1)); fi; }
$I dur; find /tmp/ev -mindepth 1 -delete; mkdir -p /tmp/ev/Desktop /tmp/ev/.config; $I basla; sleep 2; $I kabuk   # Plasma 6.8 birkaç kısayolu ancak kabuk ikinci kez açılınca yazıyor
W=$(command -v kwriteconfig6 || command -v kwriteconfig5); O=$(command -v kreadconfig6 || command -v kreadconfig5)
# kullanıcının kendi zevki: koyu renk, başka yazı tipi, üstte ikinci panel
plasma-apply-colorscheme BreezeDark >/dev/null; $W --file kdeglobals --group General --key font "Noto Sans,13,-1,5,50,0,0,0,0,0"; $W --file kwinrc --group org.kde.kdecoration2 --key ButtonsOnRight AX
$I js 'var p=new Panel; p.location="top"; p.height=30; p.addWidget("org.kde.plasma.digitalclock"); var g=panels()[0].widgets("org.kde.plasma.icontasks")[0]; g.currentConfigGroup=["General"]; g.writeConfig("launchers",["applications:org.kde.kcalc.desktop","applications:org.kde.konsole.desktop"])'; sleep 6
ozet() { $I js 'var o=[]; panels().forEach(function(p){o.push(p.location+" "+p.height+" "+p.widgets().map(function(w){return w.type}).join(","))}); desktops().forEach(function(d){d.currentConfigGroup=["Wallpaper","org.kde.image","General"]; o.push(d.wallpaperPlugin+" "+d.readConfig("Image"))}); print(o.join("\n"))' | sort; for a in "kdeglobals General font" "kdeglobals General ColorScheme" "kdeglobals Icons Theme" "kdeglobals KDE LookAndFeelPackage" "kdeglobals KDE SingleClick" "kwinrc org.kde.kdecoration2 ButtonsOnRight" "kwinrc org.kde.kdecoration2 theme" "plasmarc Theme name" "kcminputrc Mouse cursorTheme" "ksplashrc KSplash Theme" "kdeglobals Colors:Window BackgroundNormal"; do set -- $a; echo "$a=$($O --file $1 --group $2 --key $3 --default YOK)"; done; }
tuslar() { busctl --user call org.kde.kglobalaccel /kglobalaccel org.kde.KGlobalAccel allMainComponents >/dev/null; for c in kwin plasmashell org_kde_dolphin_desktop org_kde_krunner_desktop org_kde_spectacle_desktop systemsettings_desktop org_kde_plasma_systemmonitor_desktop kmix KDE_Keyboard_Layout_Switcher; do busctl --user --json=short call org.kde.kglobalaccel /component/$c org.kde.kglobalaccel.Component allShortcutInfos 2>/dev/null | python3 -c 'import json,sys
for x in sorted(json.load(sys.stdin)["data"][0]): print(x[2], x[0], sorted(k for k in x[6] if k)) if "widget" not in x[0] and "launcher" not in x[0] else 0' 2>/dev/null; done; }
A=$(ozet); T=$(tuslar); $I foto $R/g1.png
bash /proje/install.sh | tail -1; sleep 2; $I foto $R/g2.png
bak "Sabitlenmiş uygulamalar korundu" "$($I js 'panels().forEach(function(p){p.widgets("org.kde.plasma.icontasks").forEach(function(w){w.currentConfigGroup=["General"];print(w.readConfig("launchers"))})})')" "applications:org.kde.kcalc.desktop,applications:org.kde.konsole.desktop"
bak "Tek görev çubuğu" "$($I js 'print(panels().length)')" 1
N=$($I js 'print(panels()[0].id)'); bash /proje/install.sh | tail -1; bak "Güncelleme düzene dokunmadı" "$($I js 'print(panels()[0].id+" "+panels().length)')" "$N 1"
bash $HOME/.local/share/windows11-kde/kaldir.sh | tail -1; sleep 2.5; $I foto $R/g3.png
bak "Kaldırınca her şey eskisi gibi" "$(ozet | grep -v "=$")" "$(echo "$A" | grep -v "=$")"
bak "Kısayollar eskisi gibi" "$(tuslar)" "$T"; echo "    ($(echo "$T" | wc -l) kısayol karşılaştırıldı)"
bak "Dosya kalmadı" "$(find /tmp/ev/.local /tmp/ev/Desktop -iname '*windows11*' -o -iname 'selawik'; grep -rli 'windows11' /tmp/ev/.config | grep -v 'activitymanagerd\|kglobalshortcuts')" ""
echo "SONUÇ $V: $G geçti, $K kaldı"
