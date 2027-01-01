import QtQuick 2.15
import org.kde.kirigami 2.19 as Kirigami
Item {
    id: k
    property var pano
    property var renk
    property string kimlik
    property var secenekler: []
    readonly property var komut: pano.komut
    implicitHeight: 246
    property int kay: 0
    property date bugun: new Date()
    readonly property int ilk: Qt.locale().firstDayOfWeek % 7
    readonly property date ay: new Date(bugun.getFullYear(), bugun.getMonth() + kay, 1)
    Connections { target: k.pano; function onSaniye() { var d = new Date(); if (d.toDateString() !== k.bugun.toDateString()) k.bugun = d } }
    Yazi { x: 4; height: 28; kalin: true; color: k.renk.yazi; text: { var s = k.ay.toLocaleDateString(Qt.locale(), "MMMM yyyy"); return s.charAt(0).toUpperCase() + s.slice(1) } }
    Row { anchors.right: parent.right
        Tus { width: 28; height: 28; visible: k.kay !== 0; renk: k.renk; ad: k.renk.c("Bugün", "Today"); onTikla: k.kay = 0; Rectangle { anchors.centerIn: parent; width: 7; height: 7; radius: 3.5; color: k.renk.vurgu } }
        Tus { width: 28; height: 28; renk: k.renk; ad: k.renk.c("Önceki ay", "Previous month"); onTikla: k.kay--; Kirigami.Icon { anchors.centerIn: parent; width: 10; height: 10; source: Qt.resolvedUrl("../resimler/ucgen.svg"); isMask: true; color: k.renk.yazi } }
        Tus { width: 28; height: 28; renk: k.renk; ad: k.renk.c("Sonraki ay", "Next month"); onTikla: k.kay++; Kirigami.Icon { anchors.centerIn: parent; width: 10; height: 10; rotation: 180; source: Qt.resolvedUrl("../resimler/ucgen.svg"); isMask: true; color: k.renk.yazi } } }
    Grid { y: 34; columns: 7
        Repeater { model: 49
            Item { width: k.width / 7; height: 30
                readonly property date gun: new Date(k.ay.getFullYear(), k.ay.getMonth(), 1 - ((k.ay.getDay() - k.ilk + 7) % 7) + index - 7)
                readonly property bool bu: index > 6 && gun.toDateString() === k.bugun.toDateString()
                Rectangle { anchors.centerIn: parent; width: 28; height: 28; radius: 14; visible: parent.bu; color: k.renk.vurgu }
                Yazi { anchors.centerIn: parent; font.pixelSize: 12; kalin: index < 7; color: parent.bu ? k.renk.vurguYazi : k.renk.yazi; opacity: index < 7 || parent.gun.getMonth() === k.ay.getMonth() ? 1 : 0.4
                    text: index < 7 ? Qt.locale().dayName((index + k.ilk) % 7, Locale.ShortFormat).substring(0, 2) : parent.gun.getDate() } } } }
}
