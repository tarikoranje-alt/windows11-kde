import QtQuick 2.15
import org.kde.kirigami 2.19 as Kirigami
import org.kde.plasma.private.volume 0.1 as Vol //5
import org.kde.plasma.private.volume as Vol //6

// Ses sayfası: çıkış aygıtı ve ses çalan her uygulamanın kendi sesi
Flickable {
    id: s
    property var renk
    clip: true; boundsBehavior: Flickable.StopAtBounds
    contentHeight: sutun.height + 8
    Vol.SinkModel { id: cikislar }
    Vol.SinkInputModel { id: girdiler }
    Column {
        id: sutun
        width: s.width; spacing: 2
        Yazi { x: 12; height: 30; kalin: true; text: s.renk.c("Çıkış aygıtı", "Output device"); color: s.renk.yazi }
        Repeater {
            model: cikislar
            Tus {
                readonly property var aygit: model.PulseObject
                readonly property bool sec: !!aygit && aygit["default"]
                width: sutun.width; height: 38; renk: s.renk; secili: sec; ad: aygit ? aygit.description : ""
                onTikla: if (aygit) aygit["default"] = true
                Rectangle { visible: parent.sec; x: 2; anchors.verticalCenter: parent.verticalCenter; width: 3; height: 16; radius: 1.5; color: s.renk.vurgu }
                Kirigami.Icon { x: 14; anchors.verticalCenter: parent.verticalCenter; width: 16; height: 16; source: Qt.resolvedUrl("../resimler/ses3.svg"); isMask: true; color: s.renk.yazi }
                Yazi { x: 44; width: parent.width - 54; anchors.verticalCenter: parent.verticalCenter; text: parent.ad; color: s.renk.yazi }
            }
        }
        Item { width: 1; height: 8 }
        Yazi { x: 12; height: 30; kalin: true; text: s.renk.c("Ses karıştırıcı", "Volume mixer"); color: s.renk.yazi }
        Yazi { x: 12; height: 34; visible: uygulamalar.count === 0; text: s.renk.c("Ses çalan uygulama yok", "No app is playing sound"); color: s.renk.soluk }
        Repeater {
            id: uygulamalar
            model: girdiler
            Item {
                id: u
                readonly property var ses: model.PulseObject
                readonly property string ad: ses ? (ses.client && ses.client.name ? ses.client.name : ses.name || "") : ""
                width: sutun.width; height: 60
                Yazi { x: 12; y: 2; width: parent.width - 24; height: 20; font.pixelSize: 12; text: u.ad; color: s.renk.yazi }
                Surgu { x: 0; y: 22; width: parent.width; renk: s.renk; simge: !u.ses || u.ses.muted ? "ses0" : "ses2"; deger: u.ses ? Math.min(1, u.ses.volume / 65536) : 0
                    onDegisti: function (d) { u.ses.volume = Math.round(d * 65536); u.ses.muted = d < 0.005 } onSimgeTikla: u.ses.muted = !u.ses.muted }
            }
        }
    }
}
