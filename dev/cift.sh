export QT_QPA_PLATFORM=wayland XDG_CURRENT_DESKTOP=KDE WAYLAND_DISPLAY=wayland-0 DBUS_SESSION_BUS_ADDRESS=unix:path=/tmp/run/bus HOME=/tmp/ev KDE_SESSION_VERSION=$([ $V = 527 ] && echo 5 || echo 6) QT_FORCE_STDERR_LOGGING=1; I=/proje/dev/ic.sh
$I dur; find /tmp/ev -mindepth 1 -delete; mkdir -p /tmp/ev/Desktop /tmp/ev/.config /tmp/ev/Downloads; rm -rf /tmp/win11-kde.*; $I basla
cp /proje/dist/Windows11-KDE.AppImage /tmp/ev/Downloads/; chmod 644 /tmp/ev/Downloads/*
$I calis dolphin --new-window /tmp/ev/Downloads; sleep 2.5; $I kwinjs '(workspace.windowList?workspace.windowList():workspace.clientList()).forEach(function(w){if(w.normalWindow){w.frameGeometry={x:0,y:0,width:900,height:400}}})' 5 >/dev/null; sleep .8; $I foto $R/c1.png
$I cift ${X:-230} ${Y:-150}; sleep 2; $I foto $R/c2.png
oku() { local a=$(command -v kreadconfig6 || command -v kreadconfig5); "$a" "$@"; }
tasi() { $I kwinjs '(workspace.windowList?workspace.windowList():workspace.clientList()).forEach(function(w){if(w.normalWindow&&/kurulumu/.test(w.caption)){var g=w.frameGeometry;w.frameGeometry={x:900,y:100,width:g.width,height:g.height}}})' 5 >/dev/null; sleep .6; }
$I tik ${LX:-446} ${LY:-262}; sleep 1.5; $I foto $R/c2b.png; $I tik 816 545; sleep 3; tasi; $I foto $R/c3.png
$I tik 1151 579; sleep 1; $I foto $R/c4.png
for i in $(seq 40); do [ -f /tmp/ev/.local/share/windows11-kde/kuruldu ] && break; sleep .5; done; sleep 1.5; $I foto $R/c5.png
echo "kuruldu: $(oku --file plasmarc --group Theme --key name)"; $I tik 1151 579; sleep 1.5; echo "artık: $(ls -d /tmp/win11-kde.* 2>/dev/null) $(ls /tmp/ev/.config | grep plasmawindowed) pencere: $(pgrep -x plasmawindowed)"
$I calis bash /tmp/ev/Downloads/Windows11-KDE.AppImage; sleep 3.5; tasi; $I foto $R/c6.png; $I tik 1151 579; sleep .7
for i in $(seq 40); do [ -d /tmp/ev/.local/share/windows11-kde ] || break; sleep .5; done; sleep 1; $I foto $R/c7.png
echo "kaldırıldı: [$(oku --file plasmarc --group Theme --key name)] $(ls -d /tmp/ev/.local/share/windows11-kde 2>&1)"; $I tik 1151 579; sleep 1.2; echo "artık: $(ls -d /tmp/win11-kde.* 2>/dev/null) $(ls /tmp/ev/.config | grep plasmawindowed)"
