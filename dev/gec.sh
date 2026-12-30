#!/bin/bash
# Kutunun içinde: parlaklık bilgisi pencere açılırken geç gelse de panel doğru boyda mı? (6 kez yeni kabukla)
export SAHTE=1 QT_QPA_PLATFORM=wayland XDG_CURRENT_DESKTOP=KDE WAYLAND_DISPLAY=wayland-0 DBUS_SESSION_BUS_ADDRESS=unix:path=/tmp/run/bus HOME=/tmp/ev KDE_SESSION_VERSION=$([ $V = 527 ] && echo 5 || echo 6); I=/proje/dev/ic.sh
$I basla; bash /proje/install.sh >/dev/null; sleep 1.5; Q=$HOME/.local/share/plasma/plasmoids/windows11.hizli/contents/ui/HizliPanel.qml
[ "$1" = gec ] && sed -i 's/Component.onCompleted: oku()//' "$Q"      # önlemin birini kapat, ötekini sına
for i in 1 2 3 4; do $I kabuk; $I tik 1370 936; sleep 1.4; $I foto $R/gec$i.png; done
