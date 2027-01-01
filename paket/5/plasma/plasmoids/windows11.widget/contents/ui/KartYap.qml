import QtQuick 2.15
import org.kde.kirigami 2.19 as Kirigami
Item {
    id: k
    property var pano
    property var renk
    property string kimlik
    property var secenekler: []
    readonly property var komut: pano.komut
    implicitHeight: s.height
    property var isler: []
    Component.onCompleted: isler = pano.veri(kimlik).isler || []
    function yaz(l) { isler = l; pano.koy(kimlik, "isler", l) }
    Column { id: s; width: parent.width; spacing: 4
        Giris { width: parent.width; renk: k.renk; ipucu: k.renk.c("Görev ekle", "Add a task"); onTamam: { var t = metin.trim(); if (!t) return; metin = ""; k.yaz(k.isler.concat([{ ad: t, bitti: false }])) } }
        Yazi { visible: k.isler.length === 0; height: 28; font.pixelSize: 12; text: k.renk.c("Liste boş", "Nothing here yet"); color: k.renk.soluk }
        Repeater { model: k.isler
            Tus { width: s.width; height: Math.max(34, iy.implicitHeight + 14); renk: k.renk; ad: modelData.ad
                onTikla: { var l = k.isler.slice(); l[index] = { ad: modelData.ad, bitti: !modelData.bitti }; k.yaz(l) }
                Rectangle { x: 8; anchors.verticalCenter: parent.verticalCenter; width: 18; height: 18; radius: 9; color: modelData.bitti ? k.renk.vurgu : "transparent"; border.width: 1.3; border.color: modelData.bitti ? k.renk.vurgu : k.renk.soluk
                    Kirigami.Icon { anchors.centerIn: parent; visible: modelData.bitti; width: 11; height: 11; source: Qt.resolvedUrl("../resimler/tik.svg"); isMask: true; color: k.renk.vurguYazi } }
                Yazi { id: iy; x: 36; width: parent.width - 70; anchors.verticalCenter: parent.verticalCenter; wrapMode: Text.Wrap; elide: Text.ElideNone; text: modelData.ad; font.strikeout: modelData.bitti; color: k.renk.yazi; opacity: modelData.bitti ? 0.55 : 1 }
                Tus { anchors.right: parent.right; anchors.rightMargin: 4; anchors.verticalCenter: parent.verticalCenter; width: 26; height: 26; visible: parent.uzerinde || uzerinde; renk: k.renk; ad: k.renk.c("Kaldır", "Remove"); onTikla: k.yaz(k.isler.filter(function (x, i) { return i !== index }))
                    Kirigami.Icon { anchors.centerIn: parent; width: 10; height: 10; source: Qt.resolvedUrl("../resimler/kapat.svg"); isMask: true; color: k.renk.yazi } } } }
    }
}
