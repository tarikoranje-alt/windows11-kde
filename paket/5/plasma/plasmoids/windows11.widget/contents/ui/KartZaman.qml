import QtQuick 2.15
import org.kde.kirigami 2.19 as Kirigami
Item {
    id: k
    property var pano
    property var renk
    property string kimlik
    property var secenekler: []
    readonly property var komut: pano.komut
    implicitHeight: 112
    property int sure: 300
    property int kalan: 300
    property double bitis: 0
    readonly property bool isliyor: bitis > 0
    Component.onCompleted: { sure = pano.veri(kimlik).sure || 300; kalan = sure }
    // panel kapalıyken de sayar
    Timer { running: k.isliyor; repeat: true; interval: 500; onTriggered: { k.kalan = Math.max(0, Math.ceil((k.bitis - Date.now()) / 1000)); if (k.kalan <= 0) { k.bitis = 0; k.kalan = k.sure
        var m = k.renk.c("Süre doldu", "Time is up"); k.komut.calistir("notify-send -a 'Windows 11' -i chronometer '" + m + "' || kdialog --title 'Windows 11' --passivepopup '" + m + "' 10") } } }
    function ayarla(n) { sure = Math.max(60, Math.min(86340, n)); kalan = sure; pano.koy(kimlik, "sure", sure) }
    function iki(n) { return (n < 10 ? "0" : "") + n }
    Row { anchors.horizontalCenter: parent.horizontalCenter; spacing: 10
        Tus { width: 34; height: 34; anchors.verticalCenter: parent.verticalCenter; visible: !k.isliyor; renk: k.renk; ad: k.renk.c("Azalt", "Less"); onTikla: k.ayarla(k.sure - (k.sure > 600 ? 300 : 60)); Rectangle { anchors.centerIn: parent; width: 12; height: 1.5; color: k.renk.yazi } }
        Yazi { font.pixelSize: 38; color: k.renk.yazi; text: (k.kalan >= 3600 ? Math.floor(k.kalan / 3600) + ":" : "") + k.iki(Math.floor(k.kalan / 60) % 60) + ":" + k.iki(k.kalan % 60) }
        Tus { width: 34; height: 34; anchors.verticalCenter: parent.verticalCenter; visible: !k.isliyor; renk: k.renk; ad: k.renk.c("Artır", "More"); onTikla: k.ayarla(k.sure + (k.sure >= 600 ? 300 : 60)); Kirigami.Icon { anchors.centerIn: parent; width: 14; height: 14; source: Qt.resolvedUrl("../resimler/arti.svg"); isMask: true; color: k.renk.yazi } } }
    Row { anchors.horizontalCenter: parent.horizontalCenter; y: 66; spacing: 8
        Tus { width: 104; height: 32; renk: k.renk; color: k.renk.vurgu; ad: k.isliyor ? k.renk.c("Duraklat", "Pause") : k.renk.c("Başlat", "Start"); onTikla: { if (k.isliyor) k.bitis = 0; else k.bitis = Date.now() + k.kalan * 1000 } Yazi { anchors.centerIn: parent; text: parent.ad; color: k.renk.vurguYazi } }
        Tus { width: 80; height: 32; visible: k.kalan !== k.sure; renk: k.renk; color: uzerinde ? k.renk.uzeri : k.renk.kart; border.width: 1; border.color: k.renk.cizgi; ad: k.renk.c("Sıfırla", "Reset"); onTikla: { k.bitis = 0; k.kalan = k.sure } Yazi { anchors.centerIn: parent; text: parent.ad; color: k.renk.yazi } } }
}
