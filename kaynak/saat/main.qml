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
    property date simdi: new Date()

    Timer { // tam dakika başında yenilenir
        id: dakika
        running: true; repeat: true; interval: 1000
        onTriggered: { var d = new Date(); kok.simdi = d; interval = Math.max(500, 60050 - (d.getSeconds() * 1000 + d.getMilliseconds())) }
    }
    Renk { id: r }
    Komut { id: komut }
    Loader { id: bL; source: "Bildirim.qml" }
    readonly property var bildirim: bL.item
    Connections { target: Plasmoid; function onActivated() { pencere.degistir() } } //6
    Connections { target: plasmoid; function onActivated() { pencere.degistir() } } //5

    Pencere {
        id: pencere
        ekran: kok.ekran
        cubuk: cubukOge && cubukOge.height > 0 ? cubukOge.height : 48
        sagda: true
        gen: 334
        yuk: Math.min(kok.ekran.height - 90, 800)
        onAcildi: takvim.hazirla()
        icerik: TakvimPaneli { id: takvim; anchors.fill: parent; renk: r; kok: kok; komut: komut; onKapat: pencere.kapat() }
    }

    Plasmoid.fullRepresentation: Item { //5
    fullRepresentation: Item { //6
        id: cubuk
        Component.onCompleted: kok.cubukOge = cubuk
        Binding { target: r; property: "zemin"; value: cubuk.Kirigami.Theme.backgroundColor }
        Layout.minimumWidth: tus.width + 14
        Layout.preferredWidth: tus.width + 14
        Layout.maximumWidth: tus.width + 14
        Layout.fillHeight: true
        Tus {
            id: tus
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(saatY.implicitWidth, tarihY.implicitWidth) + zil.width + 24; height: Math.min(40, parent.height - 4)
            renk: r; cubukta: true; secili: pencere.visible; ad: Qt.formatDateTime(kok.simdi, Qt.locale().dateTimeFormat(Locale.LongFormat))
            onTikla: pencere.degistir()
            Yazi { id: saatY; anchors.right: zil.left; anchors.rightMargin: 8; y: parent.height / 2 - 17; height: 17; font.pixelSize: 12; text: Qt.formatTime(kok.simdi, Qt.locale().timeFormat(Locale.ShortFormat)); color: r.yazi }
            Yazi { id: tarihY; anchors.right: zil.left; anchors.rightMargin: 8; y: parent.height / 2; height: 17; font.pixelSize: 12; text: Qt.formatDate(kok.simdi, r.tr ? "dd.MM.yyyy" : Qt.locale().dateFormat(Locale.ShortFormat)); color: r.yazi }
            Item {
                id: zil
                anchors.right: parent.right; anchors.rightMargin: 6; anchors.verticalCenter: parent.verticalCenter; width: 18; height: 18
                Kirigami.Icon { anchors.centerIn: parent; width: 16; height: 16; source: Qt.resolvedUrl("../resimler/" + (kok.bildirim && kok.bildirim.sessiz ? "zil-sus" : "zil") + ".svg"); isMask: true; color: kok.bildirim && kok.bildirim.okunmamis > 0 ? r.vurgu : r.yazi }
            }
        }
        // en sağda: masaüstünü göster
        Item {
            anchors.right: parent.right; width: 12; height: parent.height
            Rectangle { x: 5; anchors.verticalCenter: parent.verticalCenter; width: 1; height: 16; color: r.soluk; opacity: masa.containsMouse ? 0.8 : 0 }
            MouseArea { id: masa; anchors.fill: parent; hoverEnabled: true; onClicked: komut.kwinKisayol("Show Desktop") }
        }
    }
}
