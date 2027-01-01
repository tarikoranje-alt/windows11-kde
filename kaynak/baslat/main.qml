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
    readonly property string gorevKimligi: "org.kde.plasma.icontasks"

    function ac(aramada) { menu.aramaAcik = aramada === true; pencere.degistir() }

    Connections {
        target: plasmoid //5
        target: Plasmoid //6
        function onActivated() { kok.ac(false) }
    }

    Renk { id: r }
    Komut { id: komut }
    Istek {
        deger: Plasmoid.configuration.istek //6
        deger: plasmoid.configuration.istek //5
        onGeldi: function (is) {
            if (is === "ara") kok.ac(true)
            else if (is === "x") kok.xAc()
            else if (is === "gorev") komut.calistir("plasma-systemmonitor || ksysguard")
            else if (kok.sayfalar[is]) kok.ayarAc(kok.sayfalar[is])
        }
    }
    readonly property var sayfalar: ({ erisim: "kcm_access", ekran: "kcm_kscreen", hakkinda: "kcm_about-distro", ses: "kcm_pulseaudio" })
    function ayarAc(s) { komut.calistir(s ? "systemsettings " + s + " || systemsettings5 " + s : "systemsettings || systemsettings5") }
    function xAc() { if (cubukSatiri) xMenu.bagliX = Math.max(0, cubukSatiri.mapToGlobal(0, 0).x - ekran.x - 60); xMenu.degistir() }

    // Win+X ya da Başlat'a sağ tık
    Pencere {
        id: xMenu
        ekran: kok.ekran
        cubuk: pencere.cubuk
        gen: 268
        yuk: hizliBag.implicitHeight
        onAcildi: hizliBag.hazirla()
        icerik: HizliBag { id: hizliBag; anchors.fill: parent; renk: r; komut: komut; kok: kok; onKapat: xMenu.kapat(); onAraAc: kok.ac(true) }
    }

    Pencere {
        id: pencere
        ekran: kok.ekran
        cubuk: cubukSatiri && cubukSatiri.height > 0 ? cubukSatiri.height : 48
        gen: 648
        yuk: 716
        onAcildi: menu.hazirla()
        icerik: BaslatMenu { id: menu; anchors.fill: parent; renk: r; komut: komut; uygulama: kok.uygulamaNesnesi; arayuz: kok.arayuzNesnesi; onKapat: pencere.kapat() }
    }
    property Item cubukSatiri: null
    property var uygulamaNesnesi: plasmoid //5
    property var uygulamaNesnesi: Plasmoid //6
    property var arayuzNesnesi: plasmoid //5
    property var arayuzNesnesi: kok //6

    Plasmoid.fullRepresentation: Item { //5
    fullRepresentation: Item { //6
        id: cubuk
        Component.onCompleted: kok.cubukSatiri = cubuk
        Binding { target: r; property: "zemin"; value: cubuk.Kirigami.Theme.backgroundColor }
        readonly property bool genis: kok.ekran.width >= 1280
        Layout.minimumWidth: satir.implicitWidth
        Layout.preferredWidth: satir.implicitWidth
        Layout.maximumWidth: satir.implicitWidth
        Layout.fillHeight: true
        RowLayout {
            id: satir
            anchors.verticalCenter: parent.verticalCenter
            height: Math.min(40, parent.height - 4)
            spacing: 4
            Tus {
                Layout.preferredWidth: 44; Layout.fillHeight: true
                renk: r; cubukta: true; ad: r.c("Başlat", "Start"); secili: pencere.visible && !menu.aramaAcik
                onTikla: kok.ac(false)
                onSagTikla: kok.xAc()
                Image { anchors.centerIn: parent; width: 24; height: 24; sourceSize: Qt.size(72, 72); source: "../resimler/basla.svg"; scale: parent.basildi ? 0.82 : 1; Behavior on scale { NumberAnimation { duration: 120 } } }
            }
            Rectangle {
                id: kutu
                visible: cubuk.genis
                Layout.preferredWidth: 198; Layout.preferredHeight: 32; Layout.alignment: Qt.AlignVCenter
                Layout.leftMargin: 2; Layout.rightMargin: 2
                radius: 16
                color: r.koyu ? Qt.rgba(1, 1, 1, araFare.containsMouse ? 0.11 : 0.07) : Qt.rgba(1, 1, 1, araFare.containsMouse ? 1 : 0.75)
                border.width: 1; border.color: r.cizgi
                Kirigami.Icon { x: 11; anchors.verticalCenter: parent.verticalCenter; width: 16; height: 16; source: Qt.resolvedUrl("../resimler/ara.svg"); isMask: true; color: r.yazi }
                Yazi { x: 36; width: parent.width - 44; anchors.verticalCenter: parent.verticalCenter; text: r.c("Ara", "Search"); color: r.soluk; font.pixelSize: 14 }
                MouseArea { id: araFare; anchors.fill: parent; hoverEnabled: true; onClicked: kok.ac(true) }
            }
            Tus {
                visible: !cubuk.genis
                Layout.preferredWidth: 44; Layout.fillHeight: true
                renk: r; cubukta: true; ad: r.c("Ara", "Search")
                onTikla: kok.ac(true)
                Kirigami.Icon { anchors.centerIn: parent; width: 20; height: 20; source: Qt.resolvedUrl("../resimler/ara.svg"); isMask: true; color: r.yazi }
            }
            Tus {
                Layout.preferredWidth: 44; Layout.fillHeight: true
                renk: r; cubukta: true; ad: r.c("Görev Görünümü", "Task View")
                onTikla: komut.kwinKisayol("Overview") //5
                onTikla: komut.kwinKisayol("Windows 11: Task View") //6
                Image { anchors.centerIn: parent; width: 24; height: 24; sourceSize: Qt.size(72, 72); source: "../resimler/gorev-gorunumu.svg" }
            }
        }
    }
}
