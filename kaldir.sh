#!/bin/bash
# Windows 11 görünümünü kaldırır, KDE'yi kurulumdan önceki düzenine döndürür.
. "$(dirname "$(readlink -f "$0")")/ortak.sh"
. "$EV/kisayol.sh"
. "$EV/uygulama.sh"
[ -f "$EV/kuruldu" ] || [ -f "$EV/yedek/tamam" ] || dur "Windows 11 görünümü kurulu değil." "The Windows 11 look is not installed."
A=$(cat "$EV/ana" 2>/dev/null); [ -n "$A" ] || { A=$(plasma_surumu); A=${A%%.*}; }
araclar "$A"
soyle "Kaldırılıyor…" "Removing…"
Y="$EV/yedek"
kwin_parca kaldir; kisayol_geri; uygulama_geri
kabuk_dur
for f in plasma-org.kde.plasma.desktop-appletsrc plasmashellrc; do [ -f "$Y/$f" ] && cat "$Y/$f" > "$AYAR/$f"; done
while IFS=$'\t' read -r f g k d; do
    gruplar "$g"
    if [ "$d" = __YOK__ ]; then anahtar_sil "$f" "$g" "$k"; else $YAZ --file "$f" "${G[@]}" --key "$k" "$d"; fi
done < "$Y/degerler"
# renk grupları: şu ankileri çıkar, kurulumdan öncekileri geri koy
K="$AYAR/kdeglobals"
if [ -f "$K" ] && [ -f "$Y/kdeglobals" ]; then
    yeni=$(awk '/^\[/ { at = ($0 ~ /^\[(Colors:|ColorEffects:|WM\])/) } !at' "$K"; echo; awk '/^\[/ { al = ($0 ~ /^\[(Colors:|ColorEffects:|WM\])/) } al' "$Y/kdeglobals")
    printf '%s\n' "$yeni" > "$K"
    for a in ColorScheme ColorSchemeHash; do
        s=$($OKU --file "$Y/kdeglobals" --group General --key $a)
        if [ -n "$s" ]; then $YAZ --file kdeglobals --group General --key $a "$s"; else anahtar_sil kdeglobals General $a; fi
    done
fi
i=$(awk -F'\t' '$1 == "kcminputrc" && $3 == "cursorTheme" { print $4 }' "$Y/degerler")
if [ -z "$i" ] || [ "$i" = __YOK__ ]; then plasma-apply-cursortheme breeze_cursors >/dev/null 2>&1; anahtar_sil kcminputrc Mouse cursorTheme
else plasma-apply-cursortheme "$i" >/dev/null 2>&1; fi
if [ -f "$EV/masaustu" ]; then m=$(cat "$EV/masaustu"); [ "${m##*/}" = windows11-geri-donusum.desktop ] && rm -f "${m:?}"; fi
for d in $PARCALAR; do parca_sil "$d"; done
command -v fc-cache >/dev/null && fc-cache "$VERI/fonts" >/dev/null 2>&1
haber_renk; haber_yazi; haber_simge; kwin_yenile
kabuk_ac
rm -rf "${VERI:?}/windows11-kde"
soyle "Kaldırıldı. KDE eski görünümüne döndü." "Removed. KDE is back to how it looked before."
