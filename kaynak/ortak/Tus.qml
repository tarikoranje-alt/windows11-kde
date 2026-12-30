import QtQuick 2.15

// Üzerine gelince hafifçe parlayan, köşeleri yuvarlak düğme
Rectangle {
    id: d
    property var renk
    property bool cubukta: false
    property bool secili: false
    property alias uzerinde: fare.containsMouse
    property alias basildi: fare.pressed
    property alias fare: fare
    property string ad
    signal tikla()
    signal sagTikla(real x, real y)
    radius: 4
    color: fare.pressed ? (cubukta ? Qt.darker(renk.cubukUzeri, 1.06) : renk.basili) : fare.containsMouse || secili ? (cubukta ? renk.cubukUzeri : renk.uzeri) : "transparent"
    border.width: cubukta && (fare.containsMouse || secili) ? 1 : 0
    border.color: renk.koyu ? Qt.rgba(1, 1, 1, 0.05) : Qt.rgba(0, 0, 0, 0.05)
    Behavior on color { ColorAnimation { duration: 90 } }
    Accessible.role: Accessible.Button
    Accessible.name: ad
    Accessible.onPressAction: tikla()
    MouseArea {
        id: fare
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: function (olay) { if (olay.button === Qt.RightButton) d.sagTikla(olay.x, olay.y); else d.tikla() }
    }
}
