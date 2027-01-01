#!/bin/bash
# kutunun içinde: ic.sh basla|dur|foto AD|tik X Y [düğme]|git X Y|tus KOD...|js 'KOD'|calis KOMUT
export XDG_CURRENT_DESKTOP=KDE XDG_SESSION_TYPE=wayland KDE_FULL_SESSION=true XDG_SESSION_DESKTOP=KDE DESKTOP_SESSION=plasma
export KDE_SESSION_VERSION=$([ "$V" = 527 ] && echo 5 || echo 6) WAYLAND_DISPLAY=wayland-0 DBUS_SESSION_BUS_ADDRESS=unix:path=/tmp/run/bus DISPLAY=:0
export KWIN_SCREENSHOT_NO_PERMISSION_CHECKS=1 KWIN_WAYLAND_NO_PERMISSION_CHECKS=1 QT_LOGGING_RULES="${KURAL:-kwin_*.debug=false}" XDG_MENU_PREFIX=plasma-
export PULSE_SERVER=unix:/tmp/run/pulse/native QT_FORCE_STDERR_LOGGING=1 QT_QPA_PLATFORM=wayland KDE_DEBUG=1 PATH=/proje/dev/yol:$PATH
Q=$(command -v qdbus-qt6 || command -v qdbus6 || command -v qdbus)
case $1 in
basla)
  "$0" dur; rm -f /tmp/run/wayland-* /tmp/run/bus; find /tmp/run -name 'p*' -maxdepth 1 -exec rm -r {} + 2>/dev/null
  dbus-daemon --session --address="$DBUS_SESSION_BUS_ADDRESS" --fork
  setsid kwin_wayland --virtual ${EKRAN:+--output-count $EKRAN} --width ${2:-1536} --height ${3:-960} $([ "$V" = 527 ] || echo --xwayland) --no-lockscreen --socket wayland-0 > /tmp/kwin.log 2>&1 < /dev/null &
  for i in $(seq 40); do [ -S /tmp/run/wayland-0 ] && break; sleep .2; done
  dbus-update-activation-environment --all 2>/dev/null
  [ -x /usr/bin/kbuildsycoca6 ] && kbuildsycoca6 >/dev/null 2>&1 || kbuildsycoca5 >/dev/null 2>&1
  if [ -n "$SAHTE" ]; then python3 /proje/dev/sahte.py > /tmp/sahte.log 2>&1; "$0" ses; fi
  "$0" kabuk ;;
ses) # sessiz, sahte bir hoparlör
  pkill -x pulseaudio; pkill -x wireplumber; pkill -x pipewire-pulse; pkill -x pipewire
  if command -v wireplumber >/dev/null; then for p in pipewire wireplumber pipewire-pulse; do setsid $p >/tmp/$p.log 2>&1 </dev/null & sleep .5; done
  else setsid pulseaudio -n --exit-idle-time=-1 -L module-native-protocol-unix >/tmp/pulseaudio.log 2>&1 </dev/null & sleep .8; fi
  export PULSE_SERVER=unix:/tmp/run/pulse/native
  for i in $(seq 40); do pactl info >/dev/null 2>&1 && break; sleep .1; done
  pactl load-module module-null-sink sink_name=hoparlor sink_properties=device.description=Hoparlor >/dev/null; pactl set-default-sink hoparlor; pactl set-sink-volume hoparlor 55% ;;
kabuk)
  pkill -x plasmashell; for i in $(seq 40); do pgrep -x plasmashell >/dev/null || break; sleep .1; done; setsid plasmashell > /tmp/plasma.log 2>&1 < /dev/null &
  for i in $(seq 60); do $Q org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript 'print(panels().length)' 2>/dev/null | grep -q '[1-9]' && break; sleep .25; done; sleep 1.5 ;;
dur) pkill -f dbusmock; pkill -x pipewire; pkill -x wireplumber; pkill -x pipewire-pulse; pkill -x pulseaudio; pkill -x plasmashell; pkill -9 kwin_wayland; pkill -f "address=unix:path=/tmp/run/bus"; pkill -x Xwayland; sleep .4 ;;
foto) rm -f "$2"; timeout 15 python3 /proje/dev/foto.py "$2" 2>&1 | tail -2 ;;
js) $Q org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$2" ;;
kwinjs) f=$(mktemp /tmp/kwXXXX.js); echo "$2" > $f; id=$($Q org.kde.KWin /Scripting org.kde.kwin.Scripting.loadScript $f); $Q org.kde.KWin /Scripting/Script$id org.kde.kwin.Script.run 2>/dev/null || $Q org.kde.KWin /$id org.kde.kwin.Script.run; sleep .3; tail -n ${3:-3} /tmp/kwin.log ;;
calis) shift; setsid "$@" > /tmp/calis.log 2>&1 < /dev/null & ;;
calistir) shift; "$@" ;;
*) python3 /proje/dev/girdi.py "$@" ;;
esac
