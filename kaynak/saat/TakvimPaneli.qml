import QtQuick 2.15
import org.kde.kirigami 2.19 as Kirigami

Item {
    id: t
    property var renk
    property var kok
    property var komut
    property int yil: 2026
    property int ay: 0
    property bool acik: true
    property date secili: new Date()
    readonly property var bugun: kok.simdi
    readonly property int ilkGun: Qt.locale().firstDayOfWeek % 7
    readonly property int takvimYuk: (acik ? 372 : 48) + 50
    signal kapat()
    focus: true
    Keys.onEscapePressed: kapat()

    function hazirla() { forceActiveFocus(); var d = new Date(); yil = d.getFullYear(); ay = d.getMonth(); secili = d; if (kok.bildirim) kok.bildirim.okundu() }
    function kaydir(n) { var d = new Date(yil, ay + n, 1); yil = d.getFullYear(); ay = d.getMonth() }

    // ——— bildirimler ———
    Item {
        width: parent.width; height: parent.height - t.takvimYuk - 1
        Yazi { x: 16; y: 12; height: 28; kalin: true; font.pixelSize: 14; text: t.renk.c("Bildirimler", "Notifications"); color: t.renk.yazi }
        Row {
            anchors.right: parent.right; anchors.rightMargin: 10; y: 11; spacing: 4
            Tus { width: 32; height: 30; renk: t.renk; ad: t.renk.c("Rahatsız etmeyin", "Do not disturb"); visible: !!t.kok.bildirim; onTikla: t.kok.bildirim.sus()
                Kirigami.Icon { anchors.centerIn: parent; width: 16; height: 16; source: Qt.resolvedUrl("../resimler/" + (t.kok.bildirim && t.kok.bildirim.sessiz ? "zil-sus" : "zil") + ".svg"); isMask: true; color: t.renk.yazi } }
            Tus { width: temY.implicitWidth + 22; height: 30; renk: t.renk; ad: temY.text; visible: !!t.kok.bildirim && t.kok.bildirim.sayi > 0; color: uzerinde ? t.renk.uzeri : t.renk.kart; border.width: 1; border.color: t.renk.cizgi; onTikla: t.kok.bildirim.temizle()
                Yazi { id: temY; anchors.centerIn: parent; font.pixelSize: 12; text: t.renk.c("Tümünü temizle", "Clear all"); color: t.renk.yazi } }
        }
        Yazi { anchors.horizontalCenter: parent.horizontalCenter; y: parent.height / 2; visible: !t.kok.bildirim || t.kok.bildirim.sayi === 0; text: t.renk.c("Yeni bildirim yok", "No new notifications"); color: t.renk.soluk }
        ListView {
            id: liste
            x: 8; y: 50; width: parent.width - 16; height: parent.height - 56
            clip: true; spacing: 6; boundsBehavior: Flickable.StopAtBounds
            model: t.kok.bildirim ? t.kok.bildirim.model : null
            delegate: Rectangle {
                width: liste.width; height: Math.max(74, govde.y + govde.height + 12); radius: 6
                color: bf.containsMouse ? t.renk.kartUst : t.renk.kart; border.width: 1; border.color: t.renk.cizgi
                MouseArea { id: bf; anchors.fill: parent; hoverEnabled: true; onClicked: { t.kok.bildirim.ac(index); t.kapat() } }
                Kirigami.Icon { x: 12; y: 10; width: 16; height: 16; source: model.applicationIconName || model.iconName || "dialog-information" }
                Yazi { x: 36; y: 9; width: parent.width - 120; height: 18; font.pixelSize: 12; text: model.applicationName || ""; color: t.renk.soluk }
                Yazi { anchors.right: parent.right; anchors.rightMargin: 34; y: 9; height: 18; font.pixelSize: 11; text: model.updated || model.created ? Qt.formatTime(model.updated && !isNaN(model.updated.getTime()) ? model.updated : model.created, "hh:mm") : ""; color: t.renk.soluk }
                Tus { anchors.right: parent.right; anchors.rightMargin: 6; y: 6; width: 24; height: 24; renk: t.renk; ad: t.renk.c("Kapat", "Close"); onTikla: t.kok.bildirim.kapat(index)
                    Kirigami.Icon { anchors.centerIn: parent; width: 12; height: 12; source: Qt.resolvedUrl("../resimler/kapat.svg"); isMask: true; color: t.renk.yazi } }
                Yazi { id: baslikY; x: 12; y: 32; width: parent.width - 24; height: 18; kalin: true; text: model.summary || ""; color: t.renk.yazi }
                Yazi { id: govde; x: 12; y: 51; width: parent.width - 24; wrapMode: Text.Wrap; maximumLineCount: 3; font.pixelSize: 12; textFormat: Text.StyledText; text: String(model.body || "").replace(/<img[^>]*>/gi, ""); color: t.renk.soluk; height: text ? implicitHeight : 0 }
            }
        }
    }

    // ——— takvim ———
    Item {
        y: parent.height - t.takvimYuk; width: parent.width; height: t.takvimYuk; clip: true
        Rectangle { x: -8; width: parent.width + 16; height: 1; color: t.renk.cizgi }
        Yazi { x: 16; y: 1; height: 47; text: { var s = t.bugun.toLocaleDateString(Qt.locale(), t.renk.tr ? "d MMMM dddd" : "dddd, MMMM d"); return s.charAt(0).toUpperCase() + s.slice(1) } color: t.renk.yazi }
        Tus { anchors.right: parent.right; anchors.rightMargin: 10; y: 10; width: 30; height: 28; renk: t.renk; color: uzerinde ? t.renk.uzeri : t.renk.kart; border.width: 1; border.color: t.renk.cizgi; ad: t.acik ? t.renk.c("Takvimi daralt", "Collapse") : t.renk.c("Takvimi genişlet", "Expand"); onTikla: t.acik = !t.acik
            Kirigami.Icon { anchors.centerIn: parent; width: 10; height: 10; rotation: t.acik ? 90 : -90; source: Qt.resolvedUrl("../resimler/ok-sag.svg"); isMask: true; color: t.renk.yazi } }
        // ——— odak oturumu ———
        Item {
            y: parent.height - 50; width: parent.width; height: 50
            readonly property bool suruyor: t.kok.odakBitis > 0
            Rectangle { x: -8; width: parent.width + 16; height: 1; color: t.renk.cizgi }
            Row { x: 10; y: 9; spacing: 2; visible: !parent.suruyor
                Tus { width: 32; height: 32; renk: t.renk; ad: t.renk.c("Azalt", "Less"); onTikla: t.kok.odakDk = Math.max(5, t.kok.odakDk - (t.kok.odakDk > 30 ? 15 : 5)); Rectangle { anchors.centerIn: parent; width: 11; height: 1.4; color: t.renk.yazi } }
                Yazi { width: 58; height: 32; horizontalAlignment: Text.AlignHCenter; text: t.kok.odakDk + t.renk.c(" dk", " min"); color: t.renk.yazi }
                Tus { width: 32; height: 32; renk: t.renk; ad: t.renk.c("Artır", "More"); onTikla: t.kok.odakDk = Math.min(240, t.kok.odakDk + (t.kok.odakDk >= 30 ? 15 : 5)); Kirigami.Icon { anchors.centerIn: parent; width: 13; height: 13; source: Qt.resolvedUrl("../resimler/arti.svg"); isMask: true; color: t.renk.yazi } } }
            Yazi { x: 20; y: 9; height: 32; visible: parent.suruyor; color: t.renk.yazi
                text: t.renk.c("Odaklanıyor", "Focusing") + "  " + Math.floor(t.kok.odakKalan / 60) + ":" + ("0" + t.kok.odakKalan % 60).slice(-2) }
            Tus { anchors.right: parent.right; anchors.rightMargin: 14; y: 9; width: odY.implicitWidth + 26; height: 32; renk: t.renk; color: uzerinde ? t.renk.uzeri : t.renk.kart; border.width: 1; border.color: t.renk.cizgi; ad: odY.text; onTikla: t.kok.odak(!parent.suruyor)
                Yazi { id: odY; anchors.centerIn: parent; text: t.kok.odakBitis > 0 ? t.renk.c("Bitir", "End") : t.renk.c("Odaklan", "Focus"); color: t.renk.yazi } }
        }
        Item {
            visible: t.acik; y: 48; width: parent.width; height: parent.height - 98
            Rectangle { x: -8; width: parent.width + 16; height: 1; color: t.renk.cizgi }
            Yazi { x: 20; y: 8; height: 34; kalin: true; text: { var s = new Date(t.yil, t.ay, 1).toLocaleDateString(Qt.locale(), "MMMM yyyy"); return s.charAt(0).toUpperCase() + s.slice(1) } color: t.renk.yazi }
            Row {
                anchors.right: parent.right; anchors.rightMargin: 14; y: 9; spacing: 2
                Tus { width: 32; height: 32; renk: t.renk; ad: t.renk.c("Önceki ay", "Previous month"); onTikla: t.kaydir(-1); Kirigami.Icon { anchors.centerIn: parent; width: 10; height: 10; source: Qt.resolvedUrl("../resimler/ucgen.svg"); isMask: true; color: t.renk.yazi } }
                Tus { width: 32; height: 32; renk: t.renk; ad: t.renk.c("Sonraki ay", "Next month"); onTikla: t.kaydir(1); Kirigami.Icon { anchors.centerIn: parent; width: 10; height: 10; rotation: 180; source: Qt.resolvedUrl("../resimler/ucgen.svg"); isMask: true; color: t.renk.yazi } }
            }
            Row { x: 13; y: 46; Repeater { model: 7; Yazi { width: 44; height: 30; kalin: true; font.pixelSize: 12; horizontalAlignment: Text.AlignHCenter; text: Qt.locale().dayName((index + t.ilkGun) % 7, Locale.ShortFormat).substring(0, 2); color: t.renk.yazi } } }
            Grid {
                x: 13; y: 78; columns: 7
                Repeater {
                    model: 42
                    Item {
                        width: 44; height: 40
                        readonly property date gun: { var i = new Date(t.yil, t.ay, 1).getDay(); return new Date(t.yil, t.ay, 1 - ((i - t.ilkGun + 7) % 7) + index) }
                        readonly property bool buAy: gun.getMonth() === t.ay
                        readonly property bool bu: gun.toDateString() === t.bugun.toDateString()
                        readonly property bool sec: gun.toDateString() === t.secili.toDateString()
                        Rectangle { anchors.centerIn: parent; width: 36; height: 36; radius: 18; color: parent.bu ? t.renk.vurgu : gf.containsMouse ? t.renk.uzeri : "transparent"; border.width: parent.sec && !parent.bu ? 1 : 0; border.color: t.renk.vurgu }
                        Yazi { anchors.centerIn: parent; font.pixelSize: 12; text: parent.gun.getDate(); color: parent.bu ? t.renk.vurguYazi : t.renk.yazi; opacity: parent.buAy || parent.bu ? 1 : 0.5 }
                        MouseArea { id: gf; anchors.fill: parent; hoverEnabled: true; onClicked: t.secili = parent.gun }
                    }
                }
            }
            MouseArea { anchors.fill: parent; acceptedButtons: Qt.NoButton; onWheel: function (o) { t.kaydir(o.angleDelta.y > 0 ? -1 : 1) } }
        }
    }
}
