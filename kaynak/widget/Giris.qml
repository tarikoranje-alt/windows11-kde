import QtQuick 2.15

// Windows 11 yazı kutusu
Rectangle {
    id: g
    property var renk
    property string ipucu
    property alias metin: t.text
    signal tamam()
    height: 32; radius: 4; clip: true
    color: renk.koyu ? Qt.rgba(1, 1, 1, t.activeFocus ? 0.03 : 0.06) : "#ffffff"; border.width: 1; border.color: renk.cizgi
    Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: t.activeFocus ? 2 : 1; color: t.activeFocus ? g.renk.vurgu : g.renk.soluk; opacity: t.activeFocus ? 1 : 0.5 }
    Yazi { x: 10; anchors.verticalCenter: parent.verticalCenter; visible: !t.text; text: g.ipucu; color: g.renk.soluk }
    TextInput { id: t; x: 10; width: parent.width - 20; anchors.verticalCenter: parent.verticalCenter; clip: true; selectByMouse: true; color: g.renk.yazi; selectionColor: g.renk.vurgu; selectedTextColor: g.renk.vurguYazi; font.family: "Selawik"; font.pixelSize: 13; onAccepted: g.tamam() }
}
