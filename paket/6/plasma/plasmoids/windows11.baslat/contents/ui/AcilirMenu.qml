import QtQuick 2.15
import org.kde.kirigami 2.19 as Kirigami

// Pencerenin içindeki küçük Windows 11 menüsü. ogeler: [{ad, simge, acik, is, kal}]
Rectangle {
    id: a
    property var renk
    property var ogeler: []
    signal secildi()
    visible: false
    z: 50
    width: Math.max(180, sutun.childrenRect.width) + 8
    height: sutun.height + 8
    radius: 8
    color: renk.menu
    border.width: 1; border.color: renk.koyu ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.14)
    Rectangle { z: -1; anchors.fill: parent; anchors.margins: -5; anchors.topMargin: -2; anchors.bottomMargin: -9; radius: 13; color: Qt.rgba(0, 0, 0, 0.07) }
    Column {
        id: sutun
        property real enGenis: 0
        x: 4; y: 4
        Repeater {
            model: a.ogeler
            Tus {
                visible: modelData.acik !== false
                width: Math.max(172, sutun.enGenis); height: 34
                renk: a.renk; ad: modelData.ad
                onTikla: { var o = a.ogeler[index]; a.visible = false; o.is(); if (!o.kal) a.secildi() }
                Kirigami.Icon { x: 12; anchors.verticalCenter: parent.verticalCenter; width: 16; height: 16; source: Qt.resolvedUrl("../resimler/" + modelData.simge + ".svg"); isMask: true; color: a.renk.yazi }
                Yazi { id: yaziOge; onImplicitWidthChanged: sutun.enGenis = Math.max(sutun.enGenis, implicitWidth + 60); Component.onCompleted: sutun.enGenis = Math.max(sutun.enGenis, implicitWidth + 60); x: 40; anchors.verticalCenter: parent.verticalCenter; text: parent.ad; color: a.renk.yazi }
            }
        }
    }
}
