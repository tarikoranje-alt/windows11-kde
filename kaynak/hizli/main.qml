import QtQuick 2.15
import QtQuick.Layouts 1.15
import org.kde.plasma.plasmoid 2.0
import org.kde.plasma.core 2.0 as PlasmaCore //5
import org.kde.plasma.core as PlasmaCore //6
import org.kde.kirigami 2.19 as Kirigami

Item { //5
PlasmoidItem { //6
    id: kok
    Plasmoid.preferredRepresentation: Plasmoid.fullRepresentation //5
    preferredRepresentation: fullRepresentation //6
    readonly property rect ekran: Plasmoid.screenGeometry //5
    readonly property rect ekran: Plasmoid.containment.screenGeometry //6
    property Item cubukOge: null

    Renk { id: r }
    Komut { id: komut }
    Istek { deger: Plasmoid.configuration.istek; onGeldi: pencere.degistir() } //6
    Istek { deger: plasmoid.configuration.istek; onGeldi: pencere.degistir() } //5

    // Her parça ayrı yüklenir: bir sürümde bir modül yoksa yalnız o parça gizlenir
    Loader { id: agL; source: "Ag.qml" }
    Loader { id: sesL; source: "Ses.qml" }
    Loader { id: pilL; source: "Pil.qml" }
    Loader { id: btL; source: "Mavi.qml" }
    Loader { id: susL; source: "Sus.qml" }
    readonly property var ag: agL.item
    readonly property var ses: sesL.item && sesL.item.var_ ? sesL.item : null
    readonly property var pil: pilL.item && pilL.item.var_ ? pilL.item : null
    readonly property var bt: btL.item
    readonly property var sus: susL.item
    Connections { target: Plasmoid; function onActivated() { pencere.degistir() } } //6
    Connections { target: plasmoid; function onActivated() { pencere.degistir() } } //5

    readonly property string sesSimge: !ses || ses.sessiz || ses.oran < 0.005 ? "ses0" : ses.oran < 0.34 ? "ses1" : ses.oran < 0.67 ? "ses2" : "ses3"
    readonly property string agSimge: ag ? ag.simge : "ag-yok"

    Pencere {
        id: pencere
        ekran: kok.ekran
        cubuk: cubukOge && cubukOge.height > 0 ? cubukOge.height : 48
        sagda: true
        gen: 344
        yuk: panel.yukseklik
        onAcildi: panel.hazirla()
        icerik: HizliPanel { id: panel; anchors.fill: parent; renk: r; komut: komut; kok: kok; onKapat: pencere.kapat() }
    }

    Plasmoid.fullRepresentation: Item { //5
    fullRepresentation: Item { //6
        id: cubuk
        Component.onCompleted: kok.cubukOge = cubuk
        Binding { target: r; property: "zemin"; value: cubuk.Kirigami.Theme.backgroundColor }
        Layout.minimumWidth: tus.width
        Layout.preferredWidth: tus.width
        Layout.maximumWidth: tus.width
        Layout.fillHeight: true
        Tus {
            id: tus
            anchors.verticalCenter: parent.verticalCenter
            width: satir.implicitWidth + 18; height: Math.min(40, parent.height - 4)
            renk: r; cubukta: true; secili: pencere.visible; ad: r.c("Hızlı ayarlar", "Quick settings")
            onTikla: pencere.degistir()
            Row {
                id: satir
                anchors.centerIn: parent
                spacing: 8
                Kirigami.Icon { width: 16; height: 16; source: Qt.resolvedUrl("../resimler/" + kok.agSimge + ".svg"); isMask: true; color: r.yazi }
                Kirigami.Icon { width: 16; height: 16; source: Qt.resolvedUrl("../resimler/" + kok.sesSimge + ".svg"); isMask: true; color: r.yazi }
                Kirigami.Icon { width: 16; height: 16; visible: kok.pil !== null; source: Qt.resolvedUrl("../resimler/" + (kok.pil ? kok.pil.simge : "pil10") + ".svg"); isMask: true; color: r.yazi }
            }
            MouseArea { // teker: ses
                anchors.fill: parent; acceptedButtons: Qt.NoButton
                onWheel: function (o) { if (kok.ses) kok.ses.ayarla(Math.max(0, Math.min(1, kok.ses.oran + (o.angleDelta.y > 0 ? 0.02 : -0.02)))) }
            }
        }
    }
}
