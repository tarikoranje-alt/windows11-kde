# Uygulamaları Windows düzenine getirir (ortak.sh'tan sonra okunur): Dolphin → Dosya Gezgini, Konsole → Terminal.
# Yalnız kullanıcının kendi dosyası olmayan yere yazılır; yazdıklarımız $EV/uyg-dosya içinde sayılır.
UD="$EV/uyg-dosya"
uyg_yaz() { # yol; içerik girdiden. Kullanıcının dosyası varsa dokunma
    if [ -e "$1" ] && ! grep -qxF "$1" "$UD" 2>/dev/null; then cat >/dev/null; return 1; fi
    mkdir -p "$(dirname "$1")"; cat > "$1"; grep -qxF "$1" "$UD" 2>/dev/null || echo "$1" >> "$UD"
}
uygulama_kur() { # $1: 5 ya da 6
    # Dolphin: üstte gezinme satırı, altında komut çubuğu. Sürüm numarası küçük: KDE menüleri kendi dosyasından, çubukları bizden alır
    uyg_yaz "$VERI/kxmlgui5/dolphin/dolphinui.rc" <<'X'
<?xml version="1.0"?>
<!DOCTYPE gui SYSTEM "kpartgui.dtd">
<gui name="dolphin" version="1">
 <ToolBar name="mainToolBar" noMerge="1" iconText="icononly" iconSize="16">
  <text>Main Toolbar</text>
  <Action name="go_back"/>
  <Action name="go_forward"/>
  <Action name="go_up"/>
  <Action name="view_redisplay"/>
  <Action name="url_navigators"/>
  <Action name="toggle_search"/>
 </ToolBar>
 <ToolBar name="komutCubugu" noMerge="1" newline="true" iconText="icontextright" iconSize="16">
  <text>Command Bar</text>
  <Action name="new_menu"/>
  <Separator/>
  <Action name="edit_cut"/>
  <Action name="edit_copy"/>
  <Action name="edit_paste"/>
  <Action name="renamefile"/>
  <Action name="movetotrash"/>
  <Separator/>
  <Action name="sort"/>
  <Action name="view_mode"/>
  <Action name="hamburger_menu"/>
 </ToolBar>
</gui>
X
    yaz dolphinrc General EditableUrl false
    yaz dolphinrc General ShowFullPath false
    yaz dolphinrc General BrowseThroughArchives true
    yaz dolphinrc DetailsMode HighlightEntireRow true
    yaz dolphinrc MainWindow MenuBar Disabled
    # Konsole: Windows Terminal renkleri, sekmeler hep üstte, çubuksuz
    uyg_yaz "$VERI/konsole/Windows11.colorscheme" <<'X'
[Background]
Color=12,12,12

[BackgroundFaint]
Color=12,12,12

[BackgroundIntense]
Color=12,12,12

[Color0]
Color=12,12,12

[Color0Intense]
Color=118,118,118

[Color1]
Color=197,15,31

[Color1Intense]
Color=231,72,86

[Color2]
Color=19,161,14

[Color2Intense]
Color=22,198,12

[Color3]
Color=193,156,0

[Color3Intense]
Color=249,241,165

[Color4]
Color=0,55,218

[Color4Intense]
Color=59,120,255

[Color5]
Color=136,23,152

[Color5Intense]
Color=180,0,158

[Color6]
Color=58,150,221

[Color6Intense]
Color=97,214,214

[Color7]
Color=204,204,204

[Color7Intense]
Color=242,242,242

[Foreground]
Color=204,204,204

[ForegroundFaint]
Color=150,150,150

[ForegroundIntense]
Color=242,242,242

[General]
Blur=false
Description=Windows 11
Opacity=1
X
    if uyg_yaz "$VERI/konsole/Windows11.profile" <<'X'
[Appearance]
ColorScheme=Windows11

[Cursor Options]
CursorShape=1

[General]
Name=Windows 11
Parent=FALLBACK/
TerminalMargin=8

[Scrolling]
HistoryMode=1
HistorySize=9001
X
    then
        yaz konsolerc 'Desktop Entry' DefaultProfile Windows11.profile
        yaz konsolerc TabBar TabBarVisibility AlwaysShowTabBar
        yaz konsolerc TabBar TabBarPosition Top
        yaz konsolerc TabBar NewTabButton true
        yaz konsolerc MainWindow MenuBar Disabled
    fi
    # araç çubukları gizli (Ctrl+Shift+M ile gelen menüden açılabilir)
    uyg_yaz "$VERI/kxmlgui5/konsole/konsoleui.rc" <<'X'
<?xml version="1.0"?>
<!DOCTYPE gui SYSTEM "kpartgui.dtd">
<gui name="konsole" version="1">
 <ToolBar name="mainToolBar" hidden="true" iconText="icontextright">
  <text>Main Toolbar</text>
  <Action name="new-tab"/>
  <Action name="split-view"/>
 </ToolBar>
</gui>
X
    uyg_yaz "$VERI/kxmlgui5/konsole/sessionui.rc" <<'X'
<?xml version="1.0"?>
<!DOCTYPE gui SYSTEM "kpartgui.dtd">
<gui name="session" version="1">
 <ToolBar name="sessionToolbar" hidden="true" iconText="icontextright">
  <text>Session Toolbar</text>
  <Action name="edit_copy"/>
  <Action name="edit_paste"/>
  <Action name="edit_find"/>
 </ToolBar>
</gui>
X
    # Ayarlar: Windows'taki gibi solda liste, sağda sayfa
    yaz systemsettingsrc Main ActiveView systemsettings_sidebar_mode
}
uygulama_geri() {
    [ -f "$UD" ] || return 0
    local f
    while IFS= read -r f; do case $f in "$VERI"/kxmlgui5/dolphin/dolphinui.rc|"$VERI"/kxmlgui5/konsole/*ui.rc|"$VERI"/konsole/Windows11.*) rm -f "${f:?}"; rmdir "$(dirname "$f")" "$VERI/kxmlgui5" 2>/dev/null ;; esac; done < "$UD"
}
