import QtQuick 2.15
import org.kde.kirigami 2.19 as Kirigami

Item {
    id: p
    property var renk
    property var komut
    property var kok
    property bool agSayfasi: false
    property bool sesSayfasi: false
    property bool gece: false
    property real parlak: -1
    property int parlakEn: 0
    readonly property int yukseklik: agSayfasi || sesSayfasi ? 470 : 268 + (parlak >= 0 ? 44 : 0)
    signal kapat()
    focus: true
    Keys.onEscapePressed: kapat()

    readonly property string gorunum: "\"$HOME/.local/share/windows11-kde/gorunum.sh\" "
    readonly property string pmYol: komut.qdbus + "org.kde.Solid.PowerManagement /org/kde/Solid/PowerManagement/Actions/BrightnessControl org.kde.Solid.PowerManagement.Actions.BrightnessControl."

    function hazirla() { forceActiveFocus(); agSayfasi = sesSayfasi = false; oku() }
    Component.onCompleted: oku()       // parlaklık satırı ilk açılışta da baştan yerinde olsun
    function oku() {
        komut.calistir(gorunum + "durum", function (c) { p.gece = c.indexOf("gece=1") >= 0 })
        komut.calistir(pmYol + "brightnessMax", function (c) {
            var en = parseInt(c)
            if (!(en > 0)) { p.parlak = -1; return }
            p.parlakEn = en
            komut.calistir(pmYol + "brightness", function (d) { p.parlak = Math.max(0, Math.min(1, parseInt(d) / en)) })
        })
    }
    property real parlakHedef: 0
    Timer { id: parlakT; interval: 60; onTriggered: komut.calistir(p.pmYol + "setBrightnessSilent " + Math.max(1, Math.round(p.parlakHedef * p.parlakEn))) }

    readonly property var ag: kok.ag
    readonly property var kutular: [
        { simge: "wifi4", ad: ag && ag.bagliAd ? ag.bagliAd : ag && ag.simge === "kablo" ? renk.c("Ethernet", "Ethernet") : "Wi-Fi", var_: !!ag && (ag.kablosuzVar || !ag.simge || true), acik: !!ag && ag.kablosuzVar && ag.acik, kapali: !ag || !ag.kablosuzVar, ok: true, is: function () { ag.wifi(!ag.acik) } },
        { simge: "bluetooth", ad: kok.bt && kok.bt.ad ? kok.bt.ad : "Bluetooth", acik: !!kok.bt && kok.bt.acik, kapali: !kok.bt || !kok.bt.var_, is: function () { kok.bt.degistir() } },
        { simge: "ucak", ad: renk.c("Uçak modu", "Airplane mode"), acik: !!ag && ag.ucak, kapali: !ag, is: function () { ag.ucakKipi() } },
        { simge: "gece", ad: renk.c("Gece ışığı", "Night light"), acik: p.gece, is: function () { p.gece = !p.gece; komut.calistir(p.gorunum + (p.gece ? "gece-ac" : "gece-kapat")) } },
        { simge: "karanlik", ad: renk.c("Koyu tema", "Dark mode"), acik: renk.koyu, is: function () { var k = renk.koyu; p.kapat(); komut.calistir(p.gorunum + (k ? "acik" : "koyu")) } },
        { simge: "rahatsiz", ad: renk.c("Rahatsız etmeyin", "Do not disturb"), acik: !!kok.sus && kok.sus.acik, kapali: !kok.sus, is: function () { kok.sus.degistir() } }
    ]

    // ——— ana sayfa ———
    Item {
        anchors.fill: parent
        visible: !p.agSayfasi && !p.sesSayfasi
        Grid {
            x: 16; y: 16; columns: 3; columnSpacing: 12; rowSpacing: 8
            Repeater {
                model: p.kutular
                Item {
                    width: 96; height: 78
                    opacity: modelData.kapali ? 0.45 : 1
                    Rectangle {
                        id: kutu
                        width: 96; height: 48; radius: 5
                        color: modelData.acik ? (sol.containsMouse ? Qt.lighter(p.renk.vurgu, p.renk.koyu ? 1.06 : 1.15) : p.renk.vurgu) : sol.containsMouse ? p.renk.kartUst : p.renk.kart
                        border.width: modelData.acik ? 0 : 1; border.color: p.renk.cizgi
                        Behavior on color { ColorAnimation { duration: 100 } }
                        Kirigami.Icon { x: modelData.ok ? 16 : 39; anchors.verticalCenter: parent.verticalCenter; width: 18; height: 18; source: Qt.resolvedUrl("../resimler/" + modelData.simge + ".svg"); isMask: true; color: modelData.acik ? p.renk.vurguYazi : p.renk.yazi }
                        MouseArea { id: sol; width: modelData.ok ? 48 : 96; height: 48; hoverEnabled: true; enabled: !modelData.kapali; onClicked: p.kutular[index].is(); Accessible.role: Accessible.CheckBox; Accessible.name: modelData.ad; Accessible.checked: modelData.acik }
                        Rectangle { visible: !!modelData.ok; x: 48; width: 1; height: 48; color: modelData.acik ? Qt.rgba(0, 0, 0, 0.18) : p.renk.cizgi }
                        Kirigami.Icon { visible: !!modelData.ok; x: 66; anchors.verticalCenter: parent.verticalCenter; width: 12; height: 12; source: Qt.resolvedUrl("../resimler/ok-sag.svg"); isMask: true; color: modelData.acik ? p.renk.vurguYazi : p.renk.yazi }
                        MouseArea { visible: !!modelData.ok; x: 48; width: 48; height: 48; onClicked: { p.agSayfasi = true; if (p.ag) p.ag.tara() } }
                    }
                    Yazi { y: 52; width: 96; height: 18; font.pixelSize: 12; horizontalAlignment: Text.AlignHCenter; text: modelData.ad; color: p.renk.yazi }
                }
            }
        }
        Surgu { id: parlakS; visible: p.parlak >= 0; x: 16; y: 184; width: parent.width - 32; renk: p.renk; simge: "parlaklik"; deger: Math.max(0, p.parlak); onDegisti: function (d) { p.parlak = d; p.parlakHedef = d; parlakT.start() } }
        Surgu { x: 16; y: p.parlak >= 0 ? 228 : 184; width: parent.width - 32 - 34; renk: p.renk; simge: p.kok.sesSimge; opacity: p.kok.ses ? 1 : 0.45; enabled: !!p.kok.ses
            deger: p.kok.ses ? Math.min(1, p.kok.ses.oran) : 0; onDegisti: function (d) { p.kok.ses.ayarla(d) } onSimgeTikla: if (p.kok.ses) p.kok.ses.sus() }
        Tus { anchors.right: parent.right; anchors.rightMargin: 12; y: p.parlak >= 0 ? 229 : 185; width: 34; height: 34; renk: p.renk; ad: p.renk.c("Ses karıştırıcı", "Volume mixer"); visible: !!p.kok.ses; onTikla: p.sesSayfasi = true
            Kirigami.Icon { anchors.centerIn: parent; width: 12; height: 12; source: Qt.resolvedUrl("../resimler/ok-sag.svg"); isMask: true; color: p.renk.yazi } }
        Item {
            width: parent.width; height: 46; y: parent.height - height
            Rectangle { x: -8; width: parent.width + 16; height: 1; color: p.renk.cizgi }
            Tus { x: 10; y: 6; visible: p.kok.pil !== null; width: pilY.implicitWidth + 44; height: 36; renk: p.renk; ad: pilY.text; onTikla: { p.komut.calistir("systemsettings kcm_powerdevilprofilesconfig || systemsettings5 powerdevilprofilesconfig"); p.kapat() }
                Kirigami.Icon { x: 10; anchors.verticalCenter: parent.verticalCenter; width: 18; height: 18; source: Qt.resolvedUrl("../resimler/" + (p.kok.pil ? p.kok.pil.simge : "pil10") + ".svg"); isMask: true; color: p.renk.yazi }
                Yazi { id: pilY; x: 34; anchors.verticalCenter: parent.verticalCenter; text: p.kok.pil ? (p.renk.tr ? "%" + p.kok.pil.yuzde : p.kok.pil.yuzde + "%") : ""; color: p.renk.yazi } }
            Tus { anchors.right: parent.right; anchors.rightMargin: 10; y: 6; width: 36; height: 36; renk: p.renk; ad: p.renk.c("Tüm ayarlar", "All settings"); onTikla: { p.komut.calistir("systemsettings || systemsettings5"); p.kapat() }
                Kirigami.Icon { anchors.centerIn: parent; width: 18; height: 18; source: Qt.resolvedUrl("../resimler/ayar.svg"); isMask: true; color: p.renk.yazi } }
        }
    }

    // ——— ses sayfası ———
    Item {
        anchors.fill: parent
        visible: p.sesSayfasi
        Tus { x: 10; y: 10; width: 34; height: 34; renk: p.renk; ad: p.renk.c("Geri", "Back"); onTikla: p.sesSayfasi = false
            Kirigami.Icon { anchors.centerIn: parent; width: 14; height: 14; rotation: 180; source: Qt.resolvedUrl("../resimler/ok-sag.svg"); isMask: true; color: p.renk.yazi } }
        Yazi { x: 54; y: 10; height: 34; kalin: true; font.pixelSize: 14; text: p.renk.c("Ses", "Sound"); color: p.renk.yazi }
        Loader { x: 10; y: 54; width: parent.width - 20; height: parent.height - 64; active: p.sesSayfasi; source: "Karistirici.qml"; onLoaded: item.renk = p.renk }
    }

    // ——— Wi-Fi sayfası ———
    Item {
        anchors.fill: parent
        visible: p.agSayfasi
        Tus { x: 10; y: 10; width: 34; height: 34; renk: p.renk; ad: p.renk.c("Geri", "Back"); onTikla: p.agSayfasi = false
            Kirigami.Icon { anchors.centerIn: parent; width: 14; height: 14; rotation: 180; source: Qt.resolvedUrl("../resimler/ok-sag.svg"); isMask: true; color: p.renk.yazi } }
        Yazi { x: 54; y: 10; height: 34; kalin: true; font.pixelSize: 14; text: "Wi-Fi"; color: p.renk.yazi }
        Rectangle { // anahtar
            id: anahtar
            readonly property bool acik: !!p.ag && p.ag.acik
            anchors.right: parent.right; anchors.rightMargin: 18; y: 17; width: 40; height: 20; radius: 10
            color: acik ? p.renk.vurgu : "transparent"; border.width: acik ? 0 : 1; border.color: p.renk.soluk
            Rectangle { width: 12; height: 12; radius: 6; y: 4; x: anahtar.acik ? 24 : 4; color: anahtar.acik ? p.renk.vurguYazi : p.renk.soluk; Behavior on x { NumberAnimation { duration: 120 } } }
            MouseArea { anchors.fill: parent; onClicked: if (p.ag) p.ag.wifi(!p.ag.acik) }
        }
        ListView {
            id: agListe
            property string secili: ""
            x: 10; y: 54; width: parent.width - 20; height: parent.height - 54 - 50
            clip: true; spacing: 2; boundsBehavior: Flickable.StopAtBounds
            model: p.ag ? p.ag.liste : null
            delegate: Rectangle {
                id: satir
                readonly property string kimlik: model.ItemUniqueName || ""
                readonly property bool bagli: model.ConnectionState === 2
                readonly property bool baglaniyor: model.ConnectionState === 1
                readonly property bool genis: agListe.secili === kimlik
                readonly property bool yeni: !model.Uuid
                readonly property bool sifreli: model.SecurityType !== undefined && model.SecurityType > 0
                width: agListe.width; height: genis ? (yeni && sifreli && !bagli ? 132 : 94) : 48; radius: 5; clip: true
                color: genis ? p.renk.kart : satirFare.containsMouse ? p.renk.uzeri : "transparent"
                Behavior on height { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                MouseArea { id: satirFare; width: parent.width; height: 48; hoverEnabled: true; onClicked: { agListe.secili = satir.genis ? "" : satir.kimlik; sifre.text = "" } }
                Kirigami.Icon { x: 12; y: 15; width: 18; height: 18; isMask: true; color: p.renk.yazi
                    source: Qt.resolvedUrl("../resimler/" + (model.Type === 14 || model.Signal > 0 ? p.ag.guc(model.Signal) : "kablo") + ".svg") }
                Yazi { x: 44; y: satir.bagli || satir.baglaniyor ? 6 : 15; width: parent.width - 60; height: 18; text: satir.kimlik; color: p.renk.yazi }
                Yazi { x: 44; y: 25; height: 16; visible: satir.bagli || satir.baglaniyor; font.pixelSize: 12; color: p.renk.soluk; text: satir.bagli ? p.renk.c("Bağlı", "Connected") : p.renk.c("Bağlanıyor…", "Connecting…") }
                Rectangle {
                    visible: satir.genis && satir.yeni && satir.sifreli && !satir.bagli
                    x: 44; y: 52; width: parent.width - 56; height: 32; radius: 4; color: p.renk.koyu ? Qt.rgba(0, 0, 0, .2) : "#ffffff"; border.width: 1; border.color: sifre.activeFocus ? p.renk.vurgu : p.renk.cizgi
                    Yazi { x: 10; anchors.verticalCenter: parent.verticalCenter; visible: !sifre.text; text: p.renk.c("Ağ güvenlik anahtarı", "Network security key"); color: p.renk.soluk }
                    TextInput { id: sifre; anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10; verticalAlignment: TextInput.AlignVCenter; echoMode: TextInput.Password; clip: true; color: p.renk.yazi; font.pixelSize: 13; onAccepted: dugme.is(); onVisibleChanged: if (visible) forceActiveFocus() }
                }
                Rectangle {
                    id: dugme
                    visible: satir.genis; anchors.right: parent.right; anchors.rightMargin: 12; y: parent.height - 40; width: 118; height: 30; radius: 4
                    color: satir.bagli ? p.renk.kartUst : p.renk.vurgu; border.width: satir.bagli ? 1 : 0; border.color: p.renk.cizgi
                    function is() {
                        if (satir.bagli || satir.baglaniyor) p.ag.ayril(model.ConnectionPath, model.DevicePath)
                        else if (satir.yeni) p.ag.yeniBaglan(model.DevicePath, model.SpecificPath, sifre.text)
                        else p.ag.baglan(model.ConnectionPath, model.DevicePath, model.SpecificPath)
                    }
                    Yazi { anchors.centerIn: parent; text: satir.bagli ? p.renk.c("Bağlantıyı kes", "Disconnect") : satir.baglaniyor ? p.renk.c("İptal", "Cancel") : p.renk.c("Bağlan", "Connect"); color: satir.bagli ? p.renk.yazi : p.renk.vurguYazi }
                    MouseArea { anchors.fill: parent; onClicked: dugme.is() }
                }
            }
        }
        Item {
            width: parent.width; height: 46; y: parent.height - height
            Rectangle { x: -8; width: parent.width + 16; height: 1; color: p.renk.cizgi }
            Tus { x: 10; y: 6; width: dahaY.implicitWidth + 24; height: 34; renk: p.renk; ad: dahaY.text; onTikla: { p.komut.calistir("systemsettings kcm_networkmanagement || systemsettings5 kcm_networkmanagement"); p.kapat() }
                Yazi { id: dahaY; anchors.centerIn: parent; text: p.renk.c("Daha fazla Wi-Fi ayarı", "More Wi-Fi settings"); color: p.renk.yazi } }
        }
    }
}
