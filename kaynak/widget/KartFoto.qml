import QtQuick 2.15
import org.kde.kirigami 2.19 as Kirigami
Item {
    id: k
    property var pano
    property var renk
    property string kimlik
    property var secenekler: []
    readonly property var komut: pano.komut
    implicitHeight: resim ? 180 : 44
    property var l: []
    property int i: 0
    readonly property string resim: l.length ? l[i % l.length] : ""
    Component.onCompleted: komut.calistir("D=$(xdg-user-dir PICTURES 2>/dev/null); [ -d \"$D\" ] && [ \"$D\" != \"$HOME\" ] && find \"$D\" -maxdepth 3 -type f -size -30M \\( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \\) 2>/dev/null | shuf -n 24; # " + kimlik, function (c) { k.l = c.split("\n").filter(function (x) { return x }) })
    Timer { running: k.pano.acik && k.l.length > 1; repeat: true; interval: 12000; onTriggered: k.i++ }
    Yazi { visible: !k.resim; width: parent.width; wrapMode: Text.WordWrap; font.pixelSize: 12; color: k.renk.soluk; text: k.renk.c("Resimler klasöründe fotoğraf yok", "No photos in your Pictures folder") }
    Rectangle { visible: !!k.resim; anchors.fill: parent; radius: 6; clip: true; color: k.renk.cizgi
        Image { id: im; anchors.fill: parent; fillMode: Image.PreserveAspectCrop; asynchronous: true; autoTransform: true; sourceSize.width: 640; source: k.resim ? "file://" + k.resim.split("/").map(encodeURIComponent).join("/") : ""; opacity: status === Image.Ready ? 1 : 0; Behavior on opacity { NumberAnimation { duration: 250 } } }
        MouseArea { id: rf; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { Qt.openUrlExternally(im.source); k.pano.kapat() } }
        Tus { visible: (rf.containsMouse || uzerinde) && k.l.length > 1; anchors.right: parent.right; anchors.rightMargin: 6; anchors.verticalCenter: parent.verticalCenter; width: 30; height: 30; radius: 15; renk: k.renk; color: k.renk.menu; ad: k.renk.c("Sonraki", "Next"); onTikla: k.i++; Kirigami.Icon { anchors.centerIn: parent; width: 10; height: 10; source: Qt.resolvedUrl("../resimler/ok-sag.svg"); isMask: true; color: k.renk.yazi } } }
}
