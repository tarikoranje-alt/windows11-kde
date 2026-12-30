#!/bin/bash
# kutu.sh SÜRÜM (68|63|527): o Plasma sürümünün deneme kutusu. Proje salt okunur; ekran, ses ve oturum veri yolu dışarıya kapalı.
# (--userns=keep-id kullanılmaz: her kutu için imajın tam kopyasını çıkarıp diski dolduruyor)
V=$1; S=${KUTU_CIKTI:?geçici klasör}; mkdir -p "$S/r$V"; chmod 755 "$S"; chmod 777 "$S/r$V"
bos=$(df --output=avail -BG "$HOME" | tail -1 | tr -dc 0-9); [ "$bos" -ge 6 ] || { echo "diskte yer az ($bos GB), kutu açılmadı"; exit 1; }
# btrfs'te df boş yer gösterirken metadata dolabiliyor (30.12.2026'da oldu, ev klasörü birkaç dakika yazılamadı)
if command -v btrfs >/dev/null && m=$(btrfs filesystem df -b "$HOME" 2>/dev/null | sed -n 's/^Metadata.*total=\([0-9]*\), used=\([0-9]*\).*/\1 \2/p') && [ -n "$m" ]; then
  set -- $m; [ $(($1 - $2)) -ge 335544320 ] || { echo "btrfs metadata alanı az kaldı, kutu açılmadı"; exit 1; }
fi
podman rm -f -t 0 k$V >/dev/null 2>&1
podman run -d --init --name k$V --hostname plasma --user 0 --security-opt label=disable --shm-size=512m --device /dev/dri/renderD128 \
  -v "$HOME/Windows11KDE:/proje:ro" -v "$S:$S" -e S="$S" -e R="$S/r$V" -e V="$V" -e HOME=/tmp/ev \
  -e LANG=tr_TR.UTF-8 -e XDG_RUNTIME_DIR=/tmp/run kde$V sleep infinity >/dev/null
podman exec -u 0 k$V sh -c 'cp /usr/bin/kwin_wayland /tmp/kw && cat /tmp/kw > /tmp/kw2 && chmod 755 /tmp/kw2 && mv -f /tmp/kw2 /usr/bin/kwin_wayland; rm /tmp/kw   # dosya yetkisi (cap_sys_nice) kutuda çalışmayı engelliyor
  id 1000 >/dev/null 2>&1 && usermod -c Deniz $(id -nu 1000) || useradd -u 1000 -c Deniz deniz
  find /tmp/ev /tmp/run -mindepth 1 -delete 2>/dev/null
  mkdir -p /tmp/.X11-unix /run/dbus /tmp/ev /tmp/run; chmod 1777 /tmp/.X11-unix; chmod 777 /run/dbus; chown 1000 /tmp/ev /tmp/run; chmod 700 /tmp/run
  dbus-daemon --config-file=/proje/dev/sahte.conf --fork'
