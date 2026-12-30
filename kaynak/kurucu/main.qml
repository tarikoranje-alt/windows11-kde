import QtQuick 2.15
import QtQuick.Layouts 1.15
import org.kde.plasma.plasmoid 2.0
import org.kde.plasma.core as PlasmaCore //6

// Kurulum penceresi. plasmawindowed ile açılır: o her KDE'de hazır geldiği için başka bir şey gerekmez.
Item { //5
PlasmoidItem { //6
    id: kok
    Plasmoid.preferredRepresentation: Plasmoid.fullRepresentation //5
    preferredRepresentation: fullRepresentation //6
    Plasmoid.title: r.c("Windows 11 kurulumu", "Windows 11 setup") //5
    Plasmoid.title: r.c("Windows 11 kurulumu", "Windows 11 setup") //6
    Renk { id: r; zemin: sis.window }
    SystemPalette { id: sis }
    Plasmoid.fullRepresentation: Component { Rectangle { //5
    fullRepresentation: Component { Rectangle { //6
        id: p
        Layout.minimumWidth: 480; Layout.minimumHeight: 470
        Layout.preferredWidth: 480; Layout.preferredHeight: 470
        implicitWidth: 480; implicitHeight: 470
        color: r.koyu ? "#202020" : "#f3f3f3"
        property string asama: "bak"      // bak | hazir | calisiyor | bitti | hata
        property string is: ""            // kur | kaldir
        property string surum: ""
        property string ileti: ""
        property bool kurulu: false
        // …/veri/plasma/plasmoids/windows11.kurucu/contents/ui → kurulum klasörü
        readonly property string klasor: decodeURIComponent(Qt.resolvedUrl("../../../../../../").toString().replace("file://", ""))
        function betik(ne, geri) { komut.calistir("bash '" + klasor + "kurulum/is.sh' " + ne, geri) }
        function bak() {
            betik("durum", function (c) {
                var s = c.trim().split(" ")
                p.surum = s[0]; p.kurulu = s[1] === "kurulu"; p.asama = "hazir"
            })
        }
        function yap(ne) {
            is = ne; asama = "calisiyor"
            betik(ne, function (c, kod) { p.ileti = c.trim(); p.asama = kod === 0 ? "bitti" : "hata"; if (kod === 0) p.kurulu = ne === "kur" })
        }
        Komut { id: komut }
        FontLoader { source: Qt.resolvedUrl("../../../../../../paket/ortak/fonts/Selawik/selawk.ttf") }
        FontLoader { source: Qt.resolvedUrl("../../../../../../paket/ortak/fonts/Selawik/selawksb.ttf") }
        Component.onCompleted: bak()

        component Dugme: Rectangle {
            property string yazi
            property bool ana: false
            signal tikla()
            Layout.fillWidth: true; Layout.preferredHeight: 36
            radius: 4
            opacity: f.pressed ? 0.8 : f.containsMouse ? 0.9 : 1
            color: ana ? r.vurgu : r.koyu ? "#2d2d2d" : "#fbfbfb"
            border.width: ana ? 0 : 1; border.color: r.koyu ? "#3a3a3a" : "#d9d9d9"
            activeFocusOnTab: true
            Keys.onReturnPressed: tikla()
            Keys.onSpacePressed: tikla()
            Accessible.role: Accessible.Button; Accessible.name: yazi; Accessible.onPressAction: tikla()
            Yazi { anchors.centerIn: parent; text: parent.yazi; color: parent.ana ? r.vurguYazi : r.yazi; font.pixelSize: 14 }
            MouseArea { id: f; anchors.fill: parent; hoverEnabled: true; onClicked: parent.tikla() }
        }

        ColumnLayout {
            anchors.fill: parent; anchors.margins: 32; spacing: 0
            Image { source: "../resimler/basla.svg"; sourceSize: Qt.size(64, 64); Layout.alignment: Qt.AlignHCenter; Layout.topMargin: 4 }
            Yazi {
                Layout.fillWidth: true; Layout.topMargin: 18; horizontalAlignment: Text.AlignHCenter; kalin: true; font.pixelSize: 24; color: r.yazi
                text: p.asama === "calisiyor" ? (p.is === "kur" ? r.c("Kuruluyor…", "Installing…") : r.c("Kaldırılıyor…", "Removing…"))
                    : p.asama === "bitti" ? (p.is === "kur" ? r.c("Hazır", "All set") : r.c("Kaldırıldı", "Removed"))
                    : p.asama === "hata" ? r.c("Olmadı", "Something went wrong") : r.c("KDE için Windows 11", "Windows 11 for KDE")
            }
            Yazi {
                Layout.fillWidth: true; Layout.topMargin: 8; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap; font.pixelSize: 14; color: r.soluk
                text: p.asama === "calisiyor" ? r.c("Birkaç saniye sürer. Görev çubuğu bir an kaybolup geri gelir.", "This takes a few seconds. The taskbar will disappear for a moment.")
                    : p.asama === "bitti" ? (p.is === "kur" ? r.c("Masaüstün artık Windows 11 gibi. Oturumu kapatman gerekmiyor.", "Your desktop now looks like Windows 11. No need to log out.") : r.c("KDE eski görünümüne döndü.", "KDE is back to how it looked before."))
                    : p.asama === "hata" ? p.ileti
                    : p.asama === "bak" ? " " : r.c("KDE Plasma " + p.surum + " bulundu, buna uygun olanı kurulacak.", "Found KDE Plasma " + p.surum + ", the matching version will be installed.")
            }
            Item { Layout.fillHeight: true }
            ColumnLayout {
                visible: p.asama === "hazir" || p.asama === "bak"; spacing: 10; Layout.fillWidth: true
                Repeater {
                    model: [r.c("Başlat menüsü, görev çubuğu, hızlı ayarlar ve takvim", "Start menu, taskbar, quick settings and calendar"),
                            r.c("Pencereler, simgeler, yazı tipi, imleç ve duvar kağıdı", "Windows, icons, font, cursor and wallpaper"),
                            r.c("Parola istemez; kaldırınca eski masaüstün geri gelir", "No password needed; removing it brings your old desktop back")]
                    delegate: RowLayout {
                        spacing: 12; Layout.fillWidth: true
                        Rectangle { implicitWidth: 6; implicitHeight: 6; radius: 3; color: r.vurgu }
                        Yazi { Layout.fillWidth: true; text: modelData; color: r.yazi; wrapMode: Text.Wrap }
                    }
                }
            }
            Rectangle {      // ilerleme çizgisi
                visible: p.asama === "calisiyor"; Layout.fillWidth: true; Layout.preferredHeight: 4; radius: 2; clip: true
                color: r.koyu ? "#3a3a3a" : "#dcdcdc"
                Rectangle {
                    width: parent.width * 0.35; height: 4; radius: 2; color: r.vurgu
                    NumberAnimation on x { from: -150; to: 420; duration: 1500; loops: Animation.Infinite; running: p.asama === "calisiyor" }
                }
            }
            Item { Layout.fillHeight: true }
            ColumnLayout {
                visible: p.asama !== "calisiyor" && p.asama !== "bak"; spacing: 8; Layout.fillWidth: true
                Dugme { visible: p.asama === "hazir"; ana: true; yazi: p.kurulu ? r.c("Güncelle", "Update") : r.c("Şimdi kur", "Install now"); onTikla: p.yap("kur") }
                Dugme { visible: p.asama === "hata"; ana: true; yazi: r.c("Yeniden dene", "Try again"); onTikla: p.yap(p.is) }
                Dugme { visible: p.asama === "bitti"; ana: true; yazi: r.c("Kapat", "Close"); onTikla: p.betik("kapat") }
                Dugme { visible: p.kurulu && p.asama === "hazir"; yazi: r.c("Kaldır", "Remove"); onTikla: p.yap("kaldir") }
            }
        }
    } }
}
