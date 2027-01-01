import QtQuick 2.15
import org.kde.kirigami 2.19 as Kirigami

// Widget paneli: iki sütun kart. Kartlar ayarda JSON olarak durur: [{"t": tür, "k": kimlik, …kartın kendi verisi}]
Item {
    id: p
    property var renk
    property var komut
    property var hava
    property var ayar
    property bool acik: false
    property var liste: []
    property int suren: -1          // sürüklenen kartın sırası
    signal kapat()
    signal saniye()
    focus: true
    Keys.onEscapePressed: if (ekle.visible) ekle.visible = false; else kapat()
    readonly property int sutun: width > 560 ? 2 : 1
    readonly property int kartEn: (width - 40 - (sutun - 1) * 12) / sutun

    readonly property var turler: [
        { t: "hava", ad: renk.c("Hava durumu", "Weather"), s: "weather-few-clouds" }, { t: "takvim", ad: renk.c("Takvim", "Calendar"), s: "office-calendar" },
        { t: "sistem", ad: renk.c("Sistem", "System"), s: "utilities-system-monitor" }, { t: "yap", ad: renk.c("Yapılacaklar", "To do"), s: "view-task" },
        { t: "not", ad: renk.c("Not", "Note"), s: "accessories-text-editor" }, { t: "medya", ad: renk.c("Çalan parça", "Now playing"), s: "audio-x-generic" },
        { t: "dunya", ad: renk.c("Dünya saati", "World clock"), s: "preferences-system-time" }, { t: "zaman", ad: renk.c("Zamanlayıcı", "Timer"), s: "chronometer" },
        { t: "hesap", ad: renk.c("Hesap makinesi", "Calculator"), s: "accessories-calculator" }, { t: "foto", ad: renk.c("Fotoğraflar", "Photos"), s: "folder-pictures" },
        { t: "dosya", ad: renk.c("Son dosyalar", "Recent files"), s: "document-open-recent" }]
    function tur(t) { for (var i = 0; i < turler.length; i++) if (turler[i].t === t) return turler[i]; return null }

    Component.onCompleted: {
        var l = []
        try { l = JSON.parse(ayar.kartlar) } catch (e) {}
        liste = (Array.isArray(l) ? l : []).filter(function (o) { return o && tur(o.t) })
        for (var i = 0; i < liste.length; i++) kartlar.append({ tip: liste[i].t, kimlik: String(liste[i].k) })
    }
    function kaydet() { ayar.kartlar = JSON.stringify(liste) }
    function veri(k) { for (var i = 0; i < liste.length; i++) if (String(liste[i].k) === k) return liste[i]; return {} }
    function koy(k, ad, deger) { veri(k)[ad] = deger; kaydet() }
    function ekleKart(t) { var k = String(Date.now()); liste.push({ t: t, k: k }); kartlar.append({ tip: t, kimlik: k }); kaydet(); ekle.visible = false; sonaT.restart() }
    function sil(i) { liste.splice(i, 1); kartlar.remove(i); kaydet() }
    function tasi(i, j) { if (i === j || j < 0 || j >= liste.length) return; liste.splice(j, 0, liste.splice(i, 1)[0]); kartlar.move(i, j, 1); kaydet() }
    function hazirla() { ekle.visible = false; forceActiveFocus(); saniye(); if (hava.konum && !hava.var_) hava.yenile() }
    function diz() {        // sıradaki kart kısa kalan sütuna
        var y = [0, 0]
        for (var i = 0; i < kartlar.count; i++) { var o = tekrar.itemAt(i); if (!o) continue; var s = sutun === 2 && y[1] < y[0] ? 1 : 0; o.yx = s * (kartEn + 12); o.yy = y[s]; y[s] += o.height + 12 }
        alan.contentHeight = Math.max(y[0], y[1]) + 8
    }
    onKartEnChanged: dizT.restart()
    Timer { id: dizT; interval: 1; onTriggered: p.diz() }
    Timer { id: sonaT; interval: 260; onTriggered: alan.contentY = Math.max(0, alan.contentHeight - alan.height) }
    Timer { running: p.acik; repeat: true; interval: 1000; onTriggered: p.saniye() }
    ListModel { id: kartlar }

    Yazi { id: saatY; x: 22; y: 14; height: 36; font.pixelSize: 24; kalin: true; color: p.renk.yazi; property date d: new Date(); text: Qt.formatTime(d, Qt.locale().timeFormat(Locale.ShortFormat)); Connections { target: p; function onSaniye() { saatY.d = new Date() } } }
    Yazi { x: saatY.x + saatY.implicitWidth + 14; y: 20; height: 30; color: p.renk.soluk; text: saatY.d.toLocaleDateString(Qt.locale(), p.renk.tr ? "d MMMM dddd" : "dddd, MMMM d") }
    Tus {
        anchors.right: parent.right; anchors.rightMargin: 20; y: 16; width: ekY.implicitWidth + 42; height: 32; renk: p.renk; ad: ekY.text; color: uzerinde ? p.renk.uzeri : p.renk.kart; border.width: 1; border.color: p.renk.cizgi
        onTikla: ekle.visible = !ekle.visible
        Kirigami.Icon { x: 11; anchors.verticalCenter: parent.verticalCenter; width: 14; height: 14; source: Qt.resolvedUrl("../resimler/arti.svg"); isMask: true; color: p.renk.yazi }
        Yazi { id: ekY; x: 31; anchors.verticalCenter: parent.verticalCenter; text: p.renk.c("Widget ekle", "Add widget"); color: p.renk.yazi }
    }

    Flickable {
        id: alan
        x: 20; y: 64; width: parent.width - 40; height: parent.height - 72; clip: true; boundsBehavior: Flickable.StopAtBounds; interactive: p.suren < 0
        Repeater {
            id: tekrar
            model: kartlar
            Rectangle {
                id: k
                property real yx: 0
                property real yy: 0
                readonly property bool suruyor: p.suren === index
                x: yx; y: yy; z: suruyor || menu.visible ? 5 : 0
                width: p.kartEn; height: govde.y + (govde.item ? govde.item.implicitHeight : 40) + 14
                radius: 8; color: p.renk.koyu ? Qt.rgba(1, 1, 1, suruyor ? 0.16 : 0.055) : Qt.rgba(1, 1, 1, suruyor ? 0.95 : 0.75); border.width: 1; border.color: p.renk.cizgi
                onHeightChanged: dizT.restart()
                Component.onCompleted: dizT.restart()
                Component.onDestruction: dizT.restart()
                Behavior on x { enabled: p.acik && !k.suruyor; NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                Behavior on y { enabled: p.acik && !k.suruyor; NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                transform: Translate { id: kay }
                MouseArea {     // başlığından tutup sürükle
                    width: parent.width - 40; height: 38; cursorShape: pressed ? Qt.ClosedHandCursor : Qt.ArrowCursor; preventStealing: true
                    property point bas
                    onPressed: function (o) { var q = mapToItem(alan.contentItem, o.x, o.y); bas = Qt.point(q.x, q.y) }
                    onPositionChanged: function (o) { var q = mapToItem(alan.contentItem, o.x, o.y); if (p.suren < 0 && Math.abs(q.x - bas.x) + Math.abs(q.y - bas.y) < 8) return; p.suren = index; kay.x = q.x - bas.x; kay.y = q.y - bas.y }
                    onCanceled: { p.suren = -1; kay.x = 0; kay.y = 0 }
                    onReleased: function (o) {
                        if (p.suren < 0) return
                        var q = mapToItem(alan.contentItem, o.x, o.y), en = index, u = 1e9, ben = index
                        for (var i = 0; i < kartlar.count; i++) { var t = tekrar.itemAt(i), m = Math.abs(t.yx + t.width / 2 - q.x) + Math.abs(t.yy + 19 - q.y); if (m < u) { u = m; en = i } }
                        p.suren = -1; kay.x = 0; kay.y = 0
                        p.tasi(ben, en); dizT.restart()
                    }
                }
                Kirigami.Icon { x: 14; y: 11; width: 16; height: 16; source: p.tur(tip) ? p.tur(tip).s : "" }
                Yazi { x: 38; y: 9; height: 20; width: parent.width - 80; font.pixelSize: 12; text: p.tur(tip) ? p.tur(tip).ad : ""; color: p.renk.soluk }
                Tus { anchors.right: parent.right; anchors.rightMargin: 6; y: 5; width: 28; height: 28; renk: p.renk; ad: p.renk.c("Diğer seçenekler", "More options"); onTikla: menu.visible = !menu.visible
                    Row { anchors.centerIn: parent; spacing: 3; Repeater { model: 3; Rectangle { width: 3; height: 3; radius: 1.5; color: p.renk.yazi } } } }
                Loader {
                    id: govde
                    x: 14; y: 40; width: parent.width - 28
                    function kur() { setSource("Kart" + tip.charAt(0).toUpperCase() + tip.slice(1) + ".qml", { pano: p, renk: p.renk, kimlik: kimlik, width: Qt.binding(function () { return govde.width }) }) }
                    Component.onCompleted: kur()
                }
                AcilirMenu {
                    id: menu
                    renk: p.renk; x: parent.width - width - 6; y: 34
                    ogeler: (govde.item && govde.item.secenekler ? govde.item.secenekler : []).concat([
                        { ad: p.renk.c("Öne al", "Move up"), simge: "yukari", acik: index > 0, is: function () { p.tasi(index, index - 1); dizT.restart() } },
                        { ad: p.renk.c("Arkaya al", "Move down"), simge: "asagi", acik: index < kartlar.count - 1, is: function () { p.tasi(index, index + 1); dizT.restart() } },
                        { ad: p.renk.c("Kaldır", "Remove"), simge: "cop", is: function () { p.sil(index) } }])
                }
            }
        }
    }
    Yazi { anchors.centerIn: parent; visible: kartlar.count === 0; text: p.renk.c("Henüz widget yok. Sağ üstten ekleyebilirsin.", "No widgets yet. Add some from the top right."); color: p.renk.soluk }

    MouseArea { anchors.fill: parent; visible: ekle.visible; onPressed: ekle.visible = false }
    AcilirMenu {
        id: ekle
        renk: p.renk; x: p.width - width - 20; y: 52
        ogeler: p.turler.map(function (o) { return { ad: o.ad, simge: "arti", kal: true, is: function () { p.ekleKart(o.t) } } })
    }
}
