#!/bin/bash
# Kutunun içinde: yaslama düzenleri ve önerisi, ses karıştırıcı, odak sayacı, dil (DIL2=de), ikinci ekran çubuğu
export SAHTE=1 QT_QPA_PLATFORM=wayland XDG_CURRENT_DESKTOP=KDE WAYLAND_DISPLAY=wayland-0 DBUS_SESSION_BUS_ADDRESS=unix:path=/tmp/run/bus HOME=/tmp/ev KDE_SESSION_VERSION=$([ $V = 527 ] && echo 5 || echo 6) QT_FORCE_STDERR_LOGGING=1 PULSE_SERVER=unix:/tmp/run/pulse/native
I=/proje/dev/ic.sh; G=0; K=0; bak() { if [ "$2" = "$3" ]; then echo "  geçti  $1"; G=$((G+1)); else echo "  KALDI  $1 (beklenen: $3, çıkan: $2)"; K=$((K+1)); fi; }
$I dur; find /tmp/ev -mindepth 1 -delete; export SHELL=/bin/bash; mkdir -p /tmp/ev/Desktop /tmp/ev/.config; $I basla; bash /proje/install.sh | tail -1; sleep 1.5
yer() { $I kwinjs 'var o=[];(workspace.windowList?workspace.windowList():workspace.clientList()).forEach(function(w){if(w.normalWindow){var g=w.frameGeometry;o.push(w.resourceClass+" "+[g.x,g.y,g.width,g.height].map(Math.round).join(","))}});console.info("DURUM "+o.sort().join(" | "))' 60 | grep -o "DURUM .*" | tail -1 | grep -oE "$1 [0-9,]+" | cut -d' ' -f2; }
pkill -x kate; pkill -x konsole; $I calis kate; sleep 2; $I calis konsole; sleep 2.5
$I tus super+z; sleep .8; $I foto $R/s1.png
# ekran 1536: panel 764 geniş, sol üst köşesi 386,12; ilk düzenin sol yarısı
$I tik 430 60; sleep 1.2; bak "Win+Z sol yarı" "$(yer konsole)" "0,0,768,912"; $I foto $R/s2.png
$I tik 1152 456; sleep 1; bak "Öneriden seç" "$(yer kate)" "768,0,768,912"; $I foto $R/s3.png
$I tus super+z; sleep .6; $I tus super+z; sleep .4; $I foto $R/s4.png
# üst kenara sürükle, açılan menüde üçüncü düzenin orta bölgesine bırak
$I surukle 1100 14 768 3 768 40 700 60; sleep 1; bak "Üst kenara sürükle" "$(yer kate | sed s,552,512,)" "512,0,512,912"; $I foto $R/s4b.png; $I tik 1290 500; sleep .5
pacat --device=hoparlor /dev/zero >/dev/null 2>&1 & sleep .5
$I tik 1370 936; sleep 1.2; $I foto $R/s5.png; $I tik 1486 826; sleep 1; $I foto $R/s6.png; $I tus esc; sleep .6; kill %1 2>/dev/null
$I tik 1460 936; sleep 1.2; $I foto $R/s7.png; $I tik 1465 882; sleep 1.2; $I foto $R/s8.png
bak "Odak susturur" "$(a=$(command -v kreadconfig6 || command -v kreadconfig5); y=$($a --file plasmanotifyrc --group DoNotDisturb --key Until); echo ${y:0:4})" "$(($(date +%Y)+1))"
$I tik 1465 882; sleep .8; $I foto $R/s9.png; $I tus esc
echo "SONUÇ $V: $G geçti, $K kaldı"
grep -hiE 'windows11|w11|yasla|main.qml' /tmp/plasma.log /tmp/kwin.log | grep -iE 'error|warn|not |cannot|undefined|unable' | grep -v DURUM | sort | uniq -c | sort -rn | head -20
