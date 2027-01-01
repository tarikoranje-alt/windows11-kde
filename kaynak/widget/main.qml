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
    readonly property var ayar: plasmoid.configuration //5
    readonly property var ayar: Plasmoid.configuration //6
    property Item cubukOge: null

    Renk { id: r }
    Komut { id: komut }
    Hava { id: hava; yer: kok.ayar.yer; renk: r }
    Istek { deger: kok.ayar.istek; onGeldi: pencere.degistir() }
    Connections { target: Plasmoid; function onActivated() { pencere.degistir() } } //6
    Connections { target: plasmoid; function onActivated() { pencere.degistir() } } //5

    Pencere {
        id: pencere
        ekran: kok.ekran
        cubuk: cubukOge && cubukOge.height > 0 ? cubukOge.height : 48
        solda: true
        gen: Math.min(676, kok.ekran.width - 40)
        yuk: kok.ekran.height - 90
        onAcildi: pano.hazirla()
        icerik: Pano { id: pano; anchors.fill: parent; renk: r; komut: komut; hava: hava; ayar: kok.ayar; acik: pencere.visible; onKapat: pencere.kapat() }
    }

    Plasmoid.fullRepresentation: Item { //5
    fullRepresentation: Item { //6
        id: cubuk
        Component.onCompleted: kok.cubukOge = cubuk
        Binding { target: r; property: "zemin"; value: cubuk.Kirigami.Theme.backgroundColor }
        Layout.minimumWidth: tus.width + 8
        Layout.preferredWidth: tus.width + 8
        Layout.maximumWidth: tus.width + 8
        Layout.fillHeight: true
        Tus {
            id: tus
            x: 6; anchors.verticalCenter: parent.verticalCenter
            width: hava.var_ && kok.ekran.width >= 1280 ? Math.min(170, Math.max(dY.implicitWidth, hY.implicitWidth) + 54) : 44; height: Math.min(40, parent.height - 4)
            renk: r; cubukta: true; secili: pencere.visible; ad: r.c("Widget'lar", "Widgets")
            onTikla: pencere.degistir()
            Kirigami.Icon { x: 9; anchors.verticalCenter: parent.verticalCenter; width: 26; height: 26; visible: hava.var_; source: hava.simge }
            Item { visible: !hava.var_; anchors.centerIn: parent; width: 20; height: 20   // Windows'un iki renkli widget simgesi
                Rectangle { x: 0; y: 0; width: 9; height: 20; radius: 2.5; color: "#2f8fe8" }
                Rectangle { x: 11; y: 0; width: 9; height: 9; radius: 2.5; color: "#7cc6fb" }
                Rectangle { x: 11; y: 11; width: 9; height: 9; radius: 2.5; color: "#1b66b8" } }
            Yazi { id: dY; visible: hava.var_ && kok.ekran.width >= 1280; x: 44; y: parent.height / 2 - 17; height: 17; font.pixelSize: 12; text: hava.derece; color: r.yazi }
            Yazi { id: hY; visible: dY.visible; x: 44; y: parent.height / 2; height: 17; width: Math.min(implicitWidth, 116); font.pixelSize: 12; text: hava.durum; color: r.soluk }
        }
    }
}
