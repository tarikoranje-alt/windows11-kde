import QtQuick 2.15
import org.kde.kirigami 2.19 as Kirigami

Item {
    id: s
    property var renk
    property string simge
    property real deger: 0
    signal degisti(real d)
    signal simgeTikla()
    height: 36
    Tus { x: 0; y: 1; width: 34; height: 34; renk: s.renk; onTikla: s.simgeTikla()
        Kirigami.Icon { anchors.centerIn: parent; width: 18; height: 18; source: Qt.resolvedUrl("../resimler/" + s.simge + ".svg"); isMask: true; color: s.renk.yazi } }
    Item {
        id: yol
        x: 46; width: parent.width - 58; height: parent.height
        Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: 4; radius: 2; color: s.renk.koyu ? "#9a9a9a" : "#868686" }
        Rectangle { anchors.verticalCenter: parent.verticalCenter; width: Math.max(4, s.deger * parent.width); height: 4; radius: 2; color: s.renk.vurgu }
        Rectangle {
            width: 20; height: 20; radius: 10; anchors.verticalCenter: parent.verticalCenter; x: s.deger * (yol.width - 20)
            color: s.renk.koyu ? "#454545" : "#ffffff"; border.width: 1; border.color: Qt.rgba(0, 0, 0, 0.16)
            Rectangle { anchors.centerIn: parent; width: f.pressed ? 9 : f.containsMouse ? 14 : 11; height: width; radius: width / 2; color: s.renk.vurgu; Behavior on width { NumberAnimation { duration: 100 } } }
        }
        MouseArea {
            id: f
            anchors.fill: parent; anchors.margins: -6; hoverEnabled: true; preventStealing: true
            function koy(x) { s.degisti(Math.max(0, Math.min(1, (x - 6 - 10) / (yol.width - 20)))) }
            onPressed: function (o) { koy(o.x) }
            onPositionChanged: function (o) { if (pressed) koy(o.x) }
            onWheel: function (o) { s.degisti(Math.max(0, Math.min(1, s.deger + (o.angleDelta.y > 0 ? 0.02 : -0.02)))) }
        }
    }
}
