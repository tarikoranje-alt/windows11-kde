import QtQuick 2.15
import org.kde.plasma.private.sessions 2.0 as Sessions

// Win+X menüsü
Item {
    id: h
    property var renk
    property var komut
    property var kok
    property int secili: -1
    signal kapat()
    signal araAc()
    implicitHeight: s.height + 12
    focus: true
    Sessions.SessionManagement { id: oturum }
    readonly property var ogeler: [
        { ad: renk.c("Yüklü uygulamalar", "Installed apps"), is: function () { komut.calistir("plasma-discover --mode installed") } },
        { ad: renk.c("Güç seçenekleri", "Power options"), is: function () { kok.ayarAc("kcm_powerdevilprofilesconfig") } },
        { ad: renk.c("Sistem", "System"), is: function () { kok.ayarAc("kcm_about-distro") } },
        { ad: renk.c("Aygıt bilgileri", "Device information"), is: function () { komut.calistir("kinfocenter") } },
        { ad: renk.c("Ağ bağlantıları", "Network connections"), is: function () { kok.ayarAc("kcm_networkmanagement") } },
        { ad: renk.c("Disk yönetimi", "Disk management"), is: function () { komut.calistir("partitionmanager || gnome-disks || kinfocenter") } },
        { ad: renk.c("Terminal", "Terminal"), is: function () { komut.calistir("konsole --workdir \"$HOME\" || x-terminal-emulator") } },
        null,
        { ad: renk.c("Görev Yöneticisi", "Task Manager"), is: function () { komut.calistir("plasma-systemmonitor || ksysguard") } },
        { ad: renk.c("Ayarlar", "Settings"), is: function () { kok.ayarAc("") } },
        { ad: renk.c("Dosya Gezgini", "File Explorer"), is: function () { komut.calistir("dolphin --new-window || xdg-open \"$HOME\"") } },
        { ad: renk.c("Ara", "Search"), is: function () { h.araAc() } },
        { ad: renk.c("Çalıştır", "Run"), is: function () { komut.calistir("krunner") } },
        null,
        { ad: renk.c("Oturumu kapat", "Sign out"), is: function () { oturum.requestLogout() } },
        { ad: renk.c("Kapat", "Shut down"), is: function () { oturum.requestShutdown() } },
        { ad: renk.c("Yeniden başlat", "Restart"), is: function () { oturum.requestReboot() } },
        { ad: renk.c("Masaüstü", "Desktop"), is: function () { komut.kwinKisayol("Show Desktop") } }]
    function hazirla() { secili = -1; forceActiveFocus() }
    function yap(i) { var o = ogeler[i]; if (!o) return; h.kapat(); o.is() }
    function git(n) { var i = secili; do { i = (i + n + ogeler.length) % ogeler.length } while (!ogeler[i]); secili = i }
    Keys.onPressed: function (e) {
        e.accepted = true
        if (e.key === Qt.Key_Escape) kapat(); else if (e.key === Qt.Key_Down) git(1); else if (e.key === Qt.Key_Up) git(secili < 0 ? 0 : -1); else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) yap(secili); else e.accepted = false
    }
    Column {
        id: s
        x: 6; y: 6; width: parent.width - 12
        Repeater {
            model: h.ogeler.length
            Item {
                readonly property var o: h.ogeler[index]
                width: s.width; height: o ? 31 : 9
                Rectangle { visible: !parent.o; y: 4; x: -6; width: parent.width + 12; height: 1; color: h.renk.cizgi }
                Tus { visible: !!parent.o; anchors.fill: parent; renk: h.renk; ad: parent.o ? parent.o.ad : ""; secili: h.secili === index; onTikla: h.yap(index)
                    Yazi { x: 14; anchors.verticalCenter: parent.verticalCenter; text: parent.ad; color: h.renk.yazi } }
            }
        }
    }
}
