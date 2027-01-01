#!/bin/bash
# Kutunun içinde: widget'ları gerçekten kullanır (hava, yapılacaklar, ekle, hesap, sürükle, kaldır), sonra 1.0'dan güncellemeyi dener
export LC_COLLATE=C QT_QPA_PLATFORM=wayland XDG_CURRENT_DESKTOP=KDE WAYLAND_DISPLAY=wayland-0 DBUS_SESSION_BUS_ADDRESS=unix:path=/tmp/run/bus HOME=/tmp/ev KDE_SESSION_VERSION=$([ $V = 527 ] && echo 5 || echo 6) W11_KAYIT=/tmp/plasma.log QT_FORCE_STDERR_LOGGING=1
I=/proje/dev/ic.sh; G=0; K=0; bak() { if [ "$2" = "$3" ]; then echo "  geçti  $1"; G=$((G+1)); else echo "  KALDI  $1 (beklenen: $3, çıkan: $2)"; K=$((K+1)); fi; }
ayar() { for i in 1 2 3 4 5 6 7 8 9 10 11 12; do x=$(grep "^$1=" /tmp/ev/.config/plasma-org.kde.plasma.desktop-appletsrc | sed 's/\\\\//g; s/\\//g'); [[ "$x" == *"$2"* ]] && break; sleep .5; done; echo "$x"; }
turler() { ayar kartlar "$1" | LC_ALL=C grep -o '"t":"[a-z]*"' | cut -d'"' -f4 | xargs; }
$I dur; find /tmp/ev -mindepth 1 -delete; mkdir -p /tmp/ev/Desktop /tmp/ev/.config /tmp/ev/Pictures; $I basla
if [ -d $S/v1 ]; then bash $S/v1/install.sh | tail -1; fi
bash /proje/install.sh | tail -1; sleep 1.5
bak "1.0'dan güncellenince widget düğmesi en solda" "$(f=/tmp/ev/.config/plasma-org.kde.plasma.desktop-appletsrc; o=$(grep -m1 '^AppletOrder=' $f | cut -d= -f2 | cut -d';' -f1); grep -A4 "\[Applets\]\[$o\]$" $f | grep -m1 plugin=)" "plugin=windows11.widget"
$I tus super+w; sleep 1.5
$I tik 194 180; sleep .3; $I tus b e r l i n enter; sleep 3; $I foto $R/w1.png
$I tik 150 226; sleep 2.5; bak "Hava: şehir seçilir" "$(ayar yer Berlin | LC_ALL=C grep -o '"ad":"[^"]*"')" '"ad":"Berlin"'; $I foto $R/w2.png
$I tik 624 54; sleep .8; $I foto $R/w3.png; $I tik 580 368; sleep 1; bak "Hesap makinesi eklenir" "$(turler hesap)" "hava takvim sistem yap medya dunya hesap"; $I foto $R/w4.png
$I tik 520 376; sleep .3; $I tus e k m e k enter; sleep .8; bak "Yapılacak eklenir" "$(ayar kartlar ekmek | LC_ALL=C grep -o '"ad":"[^"]*","bitti":[a-z]*')" '"ad":"ekmek","bitti":false'
$I tik 440 418; sleep .5; bak "Yapılacak işaretlenir" "$(ayar kartlar 'bitti":true' | LC_ALL=C grep -o '"bitti":[a-z]*')" '"bitti":true'
$I surukle 100 228 420 326; sleep .8; sleep .5; bak "Sürükleyince yer değişir" "$(turler '"yap"')" "hava takvim yap sistem medya dunya hesap"; $I foto $R/w5.png
ekr() { :; }; $I tik 498 748; for x in 7 8 9 ; do :; done; $I tus 1 2 shift+8 1 2 enter; sleep .4; $I foto $R/w7.png
$I tus esc; sleep .6; $I kabuk; $I tus super+w; sleep 2; $I foto $R/w6.png; bak "Yeniden açılınca durur" "$(turler)" "hava takvim yap sistem medya dunya hesap"
echo "SONUÇ $V: $G geçti, $K kaldı"; grep -E 'windows11' /tmp/plasma.log | grep -v libkwin | sort | uniq -c | sort -rn | head -12
