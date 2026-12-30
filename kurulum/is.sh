#!/bin/bash
# Kurulum penceresinin arkasındaki işler: durum | kur | kaldir | kapat
D=$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)
[ -f "$D/ortam" ] && . "$D/ortam"        # pencere için değiştirilen ortamı geri al
. "$D/ortak.sh"
case $1 in
durum) touch "$D/acildi"; echo "$(plasma_surumu) $([ -f "$EV/kuruldu" ] && echo kurulu || echo yok)" ;;
kur|kaldir)
    if [ "$1" = kur ]; then b="$D/install.sh"; else b="$EV/kaldir.sh"; fi
    touch "$D/calisiyor"
    # pencere kapatılsa da iş yarım kalmasın
    setsid bash -c 'bash "$1" > "$2/kayit" 2>&1 < /dev/null; echo $? > "$2/sonuc"; rm -f "$2/calisiyor"' _ "$b" "$D" &
    while [ -f "$D/calisiyor" ]; do sleep .2; done
    tail -n 1 "$D/kayit"; exit "$(cat "$D/sonuc")" ;;
kapat) kill "$(cat "$D/pencere")" ;;
esac
