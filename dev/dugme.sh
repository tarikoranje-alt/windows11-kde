#!/bin/bash
# Kutunun içinde: hızlı ayarların ve takvimin her düğmesine basar, sahte donanımda gerçekten bir şey değişti mi bakar.
export SAHTE=1 QT_QPA_PLATFORM=wayland XDG_CURRENT_DESKTOP=KDE WAYLAND_DISPLAY=wayland-0 DBUS_SESSION_BUS_ADDRESS=unix:path=/tmp/run/bus HOME=/tmp/ev KDE_SESSION_VERSION=$([ $V = 527 ] && echo 5 || echo 6)
export W11_KAYIT=/tmp/plasma.log QT_FORCE_STDERR_LOGGING=1 PULSE_SERVER=unix:/tmp/run/pulse/native; I=/proje/dev/ic.sh
G=0; K=0; bak() { if [ "$2" = "$3" ]; then echo "  geçti  $1"; G=$((G+1)); else echo "  KALDI  $1 (beklenen: $3, çıkan: $2)"; K=$((K+1)); fi; }
nm() { busctl --system get-property org.freedesktop.NetworkManager /org/freedesktop/NetworkManager org.freedesktop.NetworkManager "$1" 2>/dev/null | cut -d' ' -f2; }
oku() { local a=$(command -v kreadconfig6 || command -v kreadconfig5); "$a" "$@"; }
tik() { $I tik "$@"; sleep ${B:-.7}; }
if [ "$1" = 1 ] || [ -z "$1" ]; then $I dur; find /tmp/ev -mindepth 1 -delete; mkdir -p /tmp/ev/Desktop /tmp/ev/.config; $I basla; bash /proje/install.sh >/dev/null || echo "KURULUM OLMADI"; sleep 2; fi
bolum1() {
$I tik 1370 936; sleep 1.3
tik 1212 620; bak "Wi-Fi kapat" "$(nm WirelessEnabled)" false
tik 1212 620; bak "Wi-Fi aç" "$(nm WirelessEnabled)" true
bt() { busctl --system get-property org.bluez /org/bluez/hci0 org.bluez.Adapter1 Powered 2>/dev/null | cut -d' ' -f2; }
e=$(bt); tik 1344 620; bak "Bluetooth değiştir" "$([ "$(bt)" != "$e" ] && echo oldu)" oldu
tik 1236 706; bak "Gece ışığı aç" "$(oku --file kwinrc --group NightColor --key Active)" true
tik 1236 706; bak "Gece ışığı kapat" "$(oku --file kwinrc --group NightColor --key Active)" false
tik 1452 706; y=$(oku --file plasmanotifyrc --group DoNotDisturb --key Until); bak "Rahatsız etmeyin aç" "${y:0:4}" "$(($(date +%Y)+1))"
tik 1452 706; y=$(oku --file plasmanotifyrc --group DoNotDisturb --key Until); bak "Rahatsız etmeyin kapat" "$([ "${y:0:4}" = "$(($(date +%Y)+1))" ] && echo acik || echo kapali)" kapali
ses() { pactl get-sink-volume @DEFAULT_SINK@ | grep -oE '[0-9]+%' | head -1 | tr -d %; }
tik 1361 826; s=$(ses); bak "Ses sürgüsü ortada" "$([ "$s" -ge 45 ] && [ "$s" -le 55 ] && echo oldu || echo $s)" oldu
$I surukle 1361 826 1440 826; sleep .4; s=$(ses); bak "Ses sürükle" "$([ "$s" -ge 74 ] && [ "$s" -le 90 ] && echo oldu || echo $s)" oldu
tik 1205 826; bak "Sessize al" "$(LC_ALL=C pactl get-sink-mute @DEFAULT_SINK@)" "Mute: yes"
tik 1205 826; bak "Sesi aç" "$(LC_ALL=C pactl get-sink-mute @DEFAULT_SINK@)" "Mute: no"
tik 1440 782; bak "Parlaklık sürgüsü" "$(grep -c setBrightnessSilent /tmp/sahte-parlak.log | sed 's/[1-9].*/oldu/')" oldu
$I foto $R/d1.png
tik 1260 620; sleep .6; $I foto $R/wifi1.png
tik 1300 551; $I foto $R/wifi2.png
tik 1443 596; sleep .4; bak "Açık ağa bağlan" "$(grep -cE 'AddAndActivateConnection' /tmp/sahte-networkmanager.log | sed 's/[1-9].*/oldu/')" oldu
$I foto $R/wifi3.png; $I tus esc; sleep .6; $I tik 1370 936; sleep 1.3
tik 1488 870; sleep 1.5; bak "Ayarlar açılır" "$(pgrep -f 'systemsettings' >/dev/null && echo oldu)" oldu; pkill -f systemsettings
}
bolum2() {
notify-send -a "Posta" -i mail-unread "Yeni ileti" "Toplantı saat 15.00'e alındı."; notify-send -a "Takvim" "Hatırlatma" "Doğum günü yarın"; sleep .8; $I foto $R/bildirim.png
sleep 5; $I tik 1460 936; sleep 1.3; $I foto $R/takvim1.png
tik 1450 593; $I foto $R/takvim2.png
tik 1450 118; $I foto $R/takvim3.png
$I tik 1460 936; sleep .6
$I calis kcalc; sleep 2; pencere() { $I kwinjs 'var n=0;(workspace.windowList?workspace.windowList():workspace.clientList()).forEach(function(w){if(w.normalWindow&&!w.minimized)n++});console.info("PENCERE "+n)' 40 | grep -o "PENCERE [0-9]*" | tail -1; }
$I tik 1531 936; sleep 1; $I foto $R/masaustu.png; $I tik 1531 936; sleep 1
$I tik 820 936; sleep 1.5; $I foto $R/gorev.png; $I tus esc; sleep .6; pkill -x kcalc
$I tus super; sleep 1; $I tus k c a l c; sleep 1.5; $I tus enter; sleep 2; bak "Ara, Enter ile aç" "$(pgrep -x kcalc >/dev/null && echo oldu)" oldu; pkill -x kcalc
$I tik 566 936; sleep 1; tik 492 335; for i in $(seq 20); do pgrep -x dolphin >/dev/null && break; sleep .2; done; bak "Sabitlenmiş uygulamayı aç" "$(pgrep -x dolphin >/dev/null && echo oldu)" oldu; pkill -x dolphin
dbus-monitor --session > /tmp/izle.log 2>&1 & DM=$!; sleep .3
pkill -f logout-greeter; $I tus super; sleep 1; tik 1007 865; $I foto $R/guc.png; tik 940 823; sleep 1; kill $DM
bak "Oturumu kapat isteği" "$(grep -ciE 'member=(promptLogout|logout|openLogoutPrompt|promptAll|logoutAndShutdown)' /tmp/izle.log | sed 's/[1-9].*/oldu/')" oldu
}
bolum3() {
pkill -f logout-greeter; sleep .5
bash $HOME/.local/share/windows11-kde/gorunum.sh koyu; sleep 1; bak "Koyu tema" "$(oku --file kdeglobals --group General --key ColorScheme)" Windows11Koyu
$I tik 1370 936; sleep 1.3; $I foto $R/d2.png; $I tik 1344 706; sleep 2.5; bak "Koyu tema düğmesi (açığa dön)" "$(oku --file kdeglobals --group General --key ColorScheme)" Windows11Acik
}
if [ -n "$1" ]; then bolum$1; else bolum1; bolum2; bolum3; fi
bak "Kabuk hiç çökmedi" "$(grep -c 'KCrash\|crashing' /tmp/plasma.log)" 0
H=$(grep -E "windows11\..*(Error|not a|Cannot|undefined|loop)" /tmp/plasma.log | sort | uniq -c); [ -z "$H" ] || { echo "$H"; K=$((K+1)); }
echo "SONUÇ $V: $G geçti, $K kaldı"
