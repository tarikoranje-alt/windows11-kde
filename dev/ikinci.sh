#!/bin/bash
# Kutunun içinde: iki ekran + Almanca arayüz; ikinci ekranda çubuk var mı, kaldırınca gidiyor mu
export EKRAN=2 SAHTE=1 QT_QPA_PLATFORM=wayland XDG_CURRENT_DESKTOP=KDE WAYLAND_DISPLAY=wayland-0 DBUS_SESSION_BUS_ADDRESS=unix:path=/tmp/run/bus HOME=/tmp/ev KDE_SESSION_VERSION=$([ $V = 527 ] && echo 5 || echo 6) QT_FORCE_STDERR_LOGGING=1 PULSE_SERVER=unix:/tmp/run/pulse/native
I=/proje/dev/ic.sh; G=0; K=0; bak() { if [ "$2" = "$3" ]; then echo "  geçti  $1"; G=$((G+1)); else echo "  KALDI  $1 (beklenen: $3, çıkan: $2)"; K=$((K+1)); fi; }
P='print(panels().map(function(p){return p.screen+":"+p.widgets().length}).sort().join(" "))'
export LANG=de_DE.UTF-8; $I dur; find /tmp/ev -mindepth 1 -delete; export SHELL=/bin/bash; mkdir -p /tmp/ev/Desktop /tmp/ev/.config; $I basla; o=$($I js "$P")
bash /proje/install.sh | tail -1; sleep 2; echo "  çubuklar: $o → $($I js "$P")"
bak "Her ekranda bir çubuk" "$($I js 'print(panels().map(function(p){return p.screen}).sort().join(" "))')" "$([ $V = 527 ] && echo 0 || echo "0 1")"
$I tik 1370 936; sleep 1.2; $I foto $R/iki1.png; $I tik 1486 826; sleep .9; $I foto $R/iki2.png; $I tus esc; sleep .4; $I tus super; sleep 1; $I foto $R/iki3.png; $I tus esc
bash $HOME/.local/share/windows11-kde/kaldir.sh | tail -1; sleep 2; bak "Kaldırınca eski çubuklar" "$($I js "$P")" "$o"
echo "SONUÇ $V: $G geçti, $K kaldı"
grep -hiE 'windows11|w11' /tmp/plasma.log /tmp/kwin.log | grep -iE 'error|cannot|undefined|unable' | sort | uniq -c | head
