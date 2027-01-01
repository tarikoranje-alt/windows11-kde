import QtQuick 2.15
import org.kde.kirigami 2.19 as Kirigami
Item {
    id: k
    property var pano
    property var renk
    property string kimlik
    property var secenekler: []
    readonly property var komut: pano.komut
    implicitHeight: Math.max(96, t.implicitHeight + 20)
    property bool hazir: false
    Component.onCompleted: { t.text = pano.veri(kimlik).yazi || ""; hazir = true }
    Component.onDestruction: if (bekle.running) pano.koy(kimlik, "yazi", t.text)
    Timer { id: bekle; interval: 600; onTriggered: k.pano.koy(k.kimlik, "yazi", t.text) }
    Rectangle { anchors.fill: parent; radius: 6; color: k.renk.koyu ? "#4a4326" : "#fff7d1" }
    Yazi { x: 10; y: 9; visible: !t.text; text: k.renk.c("Buraya yaz", "Write here"); color: k.renk.soluk }
    TextEdit { id: t; x: 10; y: 9; width: parent.width - 20; height: parent.height - 18; wrapMode: TextEdit.Wrap; selectByMouse: true; textFormat: TextEdit.PlainText; font.family: "Selawik"; font.pixelSize: 13; color: k.renk.yazi; selectionColor: k.renk.vurgu; selectedTextColor: k.renk.vurguYazi; onTextChanged: if (k.hazir) bekle.restart() }
}
