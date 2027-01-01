#!/bin/bash
# Kutunun içinde: kısayollar, widget paneli, Görev Görünümü, Win+X, uygulama düzenleri
export QT_QPA_PLATFORM=wayland XDG_CURRENT_DESKTOP=KDE WAYLAND_DISPLAY=wayland-0 DBUS_SESSION_BUS_ADDRESS=unix:path=/tmp/run/bus HOME=/tmp/ev KDE_SESSION_VERSION=$([ $V = 527 ] && echo 5 || echo 6) W11_KAYIT=/tmp/plasma.log QT_FORCE_STDERR_LOGGING=1
I=/proje/dev/ic.sh; G=0; K=0; bak() { if [ "$2" = "$3" ]; then echo "  geçti  $1"; G=$((G+1)); else echo "  KALDI  $1 (beklenen: $3, çıkan: $2)"; K=$((K+1)); fi; }
$I dur; find /tmp/ev -mindepth 1 -delete; export SHELL=/bin/bash; mkdir -p /tmp/ev/Desktop /tmp/ev/.config /tmp/ev/Belgeler; $I basla; bash /proje/install.sh | tail -1; sleep 1.5; $I foto $R/y0.png
ya() { [[ "$2" == $3 ]] && bak "$1" oldu oldu || bak "$1" "$2" "$3"; }
durum() { $I kwinjs 'var o=[];(workspace.windowList?workspace.windowList():workspace.clientList()).forEach(function(w){if(w.normalWindow){var g=w.frameGeometry;o.push(w.resourceClass+(w.minimized?" KUCUK":"")+" "+[g.x,g.y,g.width,g.height].map(Math.round).join(","))}});console.info("DURUM "+(workspace.desktops.length||workspace.desktops)+" | "+o.sort().join(" | "))' 60 | grep -o "DURUM .*" | tail -1 | cut -c7-; }
t() { $I tus "$1"; sleep ${B:-.8}; }
for k in "super+a hizli" "super+n saat" "super+w widget" "super+x x" "super+s ara"; do set -- $k; t $1; sleep .7; $I foto $R/y-$2.png; $I tus esc esc; sleep .6; done
[ $V = 527 ] || for i in $(seq 40); do $I calistir ${QD:-qdbus-qt6} org.kde.KWin /Effects org.kde.kwin.Effects.isEffectLoaded windows11_gorev | grep -q true && { echo "  Görev Görünümü hazır (+$SECONDS sn)"; break; }; sleep 1; done
$I calis dolphin --new-window /tmp/ev; sleep 2.5; $I foto $R/y-dolphin.png; $I calis kcalc; sleep .7; $I calis konsole; sleep 2.5; $I foto $R/y1.png
echo "  $(durum)"
t super+yukari; bak "Win+↑ büyütür" "$(durum | grep -oE 'konsole [0-9,]+')" "konsole 0,0,1536,912"
t super+asagi; t super+sol; bak "Win+← sola" "$(durum | grep -oE 'konsole [0-9,]+')" "konsole 0,0,768,912"
sleep 1; t super+yukari; ya "Win+↑ sol üst" "$(durum | grep -oE 'konsole [0-9,]+')" "konsole 0,0,768,4[58][06]"
sleep 1; t super+asagi; bak "Win+↓ yeniden sol" "$(durum | grep -oE 'konsole [0-9,]+')" "konsole 0,0,768,912"
sleep 1; t super+asagi; ya "Win+↓ sol alt" "$(durum | grep -oE 'konsole [0-9,]+')" "konsole 0,4*,768,4*"
sleep 1; t super+asagi; bak "Win+↓ küçültür" "$(durum | grep -c 'konsole KUCUK')" 1
t super+m; bak "Win+M" "$(durum | grep -o KUCUK | wc -l)" 3
t super+shift+m; bak "Win+Shift+M" "$(durum | grep -o KUCUK | wc -l)" 1
t super+home; bak "Win+Home" "$(durum | grep -o KUCUK | wc -l)" 2
t super+home; bak "Win+Home yeniden" "$(durum | grep -o KUCUK | wc -l)" 1
t super+ctrl+d; bak "Win+Ctrl+D" "$(durum | cut -d' ' -f1)" 2
t super+ctrl+f4; bak "Win+Ctrl+F4" "$(durum | cut -d' ' -f1)" 1
B=1.5 t super+tab; $I foto $R/y-gorev.png; t esc; $I foto $R/y-gorev-son.png
t ctrl+shift+esc; for i in $(seq 25); do pgrep -f plasma-systemmonitor >/dev/null && break; sleep .2; done; bak "Ctrl+Shift+Esc" "$(pgrep -f plasma-systemmonitor >/dev/null && echo oldu)" oldu; pkill -f plasma-systemmonitor
t super+i; for i in $(seq 25); do pgrep systemsettings >/dev/null && break; sleep .2; done; bak "Win+I" "$(pgrep systemsettings >/dev/null && echo oldu)" oldu; pkill systemsettings
t super+r; sleep .6; $I foto $R/y-calistir.png; t esc
[ $V = 527 ] || { e() { $I kwinjs "console.info(\"ETKIN \"+(workspace.activeWindow||{}).resourceClass)" 40 | grep -o "ETKIN .*" | tail -1; }; o=$(e); t super+tab; sleep .5; $I tus sag sag enter; sleep .8; x=$(e); t super+tab; sleep .5; $I tus sag enter; sleep .8; y=$(e); echo "  $o → $x → $y"
  bak "Görev Görünümü: ok ve Enter ile pencere seçilir" "$([ "$x" != "$y" ] && echo oldu)" oldu; $I tik 775 936; sleep 1.2; $I foto $R/y-gorev2.png; $I tik 866 820; sleep .6; bak "Yeni masaüstü düğmesi" "$(durum | cut -d" " -f1)" 2; $I foto $R/y-gorev3.png; $I tus esc; sleep .4; }
echo "SONUÇ $V: $G geçti, $K kaldı"
grep -iE 'windows11|w11' /tmp/plasma.log /tmp/kwin.log | grep -iE 'error|warn|not |cannot|undefined|unable' | grep -vE 'DURUM' | sort | uniq -c | sort -rn | head -25
bash $HOME/.local/share/windows11-kde/gorunum.sh koyu; sleep 1; $I tus super+w; sleep 1.5; $I foto $R/k1.png; $I tus esc; sleep .5; $I tus super+tab; sleep 1.2; $I foto $R/k2.png; $I tus esc
