import QtQuick 2.15
import org.kde.kirigami 2.19 as Kirigami
import org.kde.plasma.private.kicker 0.1 as Kicker
Item {
    id: k
    property var pano
    property var renk
    property string kimlik
    property var secenekler: []
    readonly property var komut: pano.komut
    implicitHeight: Math.max(34, Math.min(6, m.count) * 44)
    Kicker.RecentUsageModel { id: m; shownItems: Kicker.RecentUsageModel.OnlyDocs }
    Yazi { visible: m.count === 0; font.pixelSize: 12; color: k.renk.soluk; text: k.renk.c("Son açılan dosya yok", "No recently opened files") }
    ListView { anchors.fill: parent; clip: true; interactive: false; model: m
        delegate: Tus { width: k.width; height: 42; renk: k.renk; ad: model.display || ""; onTikla: { m.trigger(index, "", null); k.pano.kapat() }
            Kirigami.Icon { x: 6; anchors.verticalCenter: parent.verticalCenter; width: 26; height: 26; source: model.decoration || "" }
            Yazi { x: 42; y: 5; width: parent.width - 48; text: parent.ad; color: k.renk.yazi } Yazi { x: 42; y: 22; width: parent.width - 48; font.pixelSize: 11; text: model.description || ""; color: k.renk.soluk } } }
}
