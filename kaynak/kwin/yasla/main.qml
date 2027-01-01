import QtQuick 2.15
import QtQuick.Window 2.15
import org.kde.kwin 3.0 as W //5
import org.kde.kwin as KWin //6

// Yaslama düzenleri: Win + Z ya da pencereyi ekranın üst kenarına sürüklemek. Seçince kalan yerler için öteki pencereler önerilir.
QtObject {     // Item olmamalı: Item'in penceresi olmadığı için içindeki pencereler hiç görünmüyor
    id: kok        // 'y' olsa öğelerin kendi y'siyle karışır
    readonly property var ws: workspace //5
    readonly property var ws: KWin.Workspace //6
    readonly property var duzenler: [
        [[0, 0, .5, 1], [.5, 0, .5, 1]],
        [[0, 0, .66, 1], [.66, 0, .34, 1]],
        [[0, 0, .3333, 1], [.3333, 0, .3334, 1], [.6667, 0, .3333, 1]],
        [[0, 0, .25, 1], [.25, 0, .5, 1], [.75, 0, .25, 1]],
        [[0, 0, .5, 1], [.5, 0, .5, .5], [.5, .5, .5, .5]],
        [[0, 0, .5, .5], [.5, 0, .5, .5], [0, .5, .5, .5], [.5, .5, .5, .5]]
    ]
    property var pencere: null

    property int zd: -1         // üzerinde durulan düzen ve bölge
    property int zb: -1
    property var kalan: []      // önerilecek bölgeler
    property var yerlesen: []
    property var adaylar: []

    function etkin() {
        return ws.activeClient //5
        return ws.activeWindow //6
    }
    function hepsi() {
        return ws.clientList() //5
        return ws.stackingOrder //6
    }
    function alan(w) {
        return ws.clientArea(2, w) //5
        return ws.clientArea(2, w) //6
    }
    function burada(w, o) {
        return (w.desktop === ws.currentDesktop || w.onAllDesktops) && w.screen === o.screen //5
        return (w.onAllDesktops || w.desktops.indexOf(ws.currentDesktop) >= 0) && w.output === o.output //6
    }
    function one(w) {
        ws.activeClient = w //5
        ws.activeWindow = w //6
    }
    function olagan(w) { return !!w && w.normalWindow && !w.skipTaskbar && w.moveable }
    function bolge(a, b) {
        var x = Math.round(a.x + a.width * b[0]), u = Math.round(a.y + a.height * b[1])
        return Qt.rect(x, u, Math.round(a.x + a.width * (b[0] + b[2])) - x, Math.round(a.y + a.height * (b[1] + b[3])) - u)
    }
    function yerlestir(w, b) {
        if (w.minimized) w.minimized = false
        w.setMaximize(false, false)
        if (w.tile) w.tile = null //6
        w.frameGeometry = bolge(alan(w), b)
        one(w)
    }

    function ac(w) {
        if (!olagan(w)) return
        oner.visible = false
        var a = alan(w)
        pencere = w; zd = zb = -1
        panel.x = Math.round(a.x + (a.width - panel.width) / 2); panel.y = a.y + 12
        panel.visible = true
    }
    function sec(d, b) {
        var w = pencere, l = duzenler[d]
        panel.visible = false
        if (!w || !l || !l[b]) return
        yerlestir(w, l[b])
        kalan = l.filter(function (x, i) { return i !== b }); yerlesen = [w]
        onerT.restart()
    }
    property QtObject _t1: Timer { id: onerT; interval: 260; onTriggered: kok.onerAc() }
    function onerAc() {
        if (!kalan.length || !pencere) { oner.visible = false; return }
        var o = pencere, l = hepsi(), s = []
        for (var i = l.length - 1; i >= 0; i--) if (olagan(l[i]) && yerlesen.indexOf(l[i]) < 0 && burada(l[i], o)) s.push(l[i])
        if (!s.length) { oner.visible = false; return }
        adaylar = s.slice(0, 12)
        var r = bolge(alan(o), kalan[0])
        oner.x = r.x; oner.y = r.y; oner.width = r.width; oner.height = r.height
        oner.visible = true
    }
    function onerSec(w) {
        oner.visible = false
        yerlesen = yerlesen.concat([w]); yerlestir(w, kalan[0]); kalan = kalan.slice(1)
        if (kalan.length) onerT.restart()
    }

    // ——— Win + Z ———
    Component.onCompleted: { //5
        KWin.registerShortcut("Windows 11: Snap layouts", "Windows 11: Snap layouts", "Meta+Z", function () { kok.dugme() }) //5
        for (var i = 0, l = ws.clientList(); i < l.length; i++) bagla(l[i]) //5
        ws.clientAdded.connect(bagla) //5
    } //5
    property QtObject _k: KWin.ShortcutHandler { name: "Windows 11: Snap layouts"; text: "Windows 11: Snap layouts"; sequence: "Meta+Z"; onActivated: kok.dugme() } //6
    Component.onCompleted: { ws.stackingOrder.forEach(bagla); ws.windowAdded.connect(bagla) } //6
    function dugme() { if (panel.visible) panel.visible = false; else ac(etkin()) }

    // ——— pencereyi üst kenara sürüklemek ———
    property bool suruklenen: false
    function bagla(w) {
        if (!w || !w.normalWindow) return
        w.clientStepUserMovedResized.connect(function () { if (kok && w.move) kok.surukle(w) }) //5
        w.clientFinishUserMovedResized.connect(function () { if (kok) kok.birak(w) }) //5
        w.interactiveMoveResizeStepped.connect(function () { if (kok && w.move) kok.surukle(w) }) //6
        w.interactiveMoveResizeFinished.connect(function () { if (kok) kok.birak(w) }) //6
    }
    function surukle(w) {
        var c = ws.cursorPos, a = alan(w)
        if (!suruklenen) {
            // pencere üst kenara dayanınca KWin adım bildirmiyor: imleç kenara varmasa da yeter
            if (c.y > a.y + 6 && w.frameGeometry.y > a.y + 1 || Math.abs(c.x - a.x - a.width / 2) > panel.width) return
            ac(w); suruklenen = panel.visible
            return
        }
        if (c.y > panel.y + panel.height + 90) { panel.visible = false; suruklenen = false; return }
        var p = icerik.mapFromItem(null, c.x - panel.x, c.y - panel.y), b = bul(p.x, p.y)
        zd = b[0]; zb = b[1]
    }
    function birak(w) {
        if (!suruklenen) return
        suruklenen = false
        if (zd >= 0) { var d = zd, b = zb; birakT.is = function () { kok.sec(d, b) }; birakT.restart() } else panel.visible = false
    }
    property QtObject _t2: Timer { id: birakT; property var is: null; interval: 30; onTriggered: if (is) is() }      // sürükleme bitip KWin yerini yazdıktan sonra
    function bul(x, yy) {
        for (var i = 0; i < duzenler.length; i++) {
            var kx = x - i * 124, d = duzenler[i]
            if (kx < 0 || kx > 112 || yy < 0 || yy > 72) continue
            for (var j = 0; j < d.length; j++) if (kx >= d[j][0] * 112 && kx <= (d[j][0] + d[j][2]) * 112 && yy >= d[j][1] * 72 && yy <= (d[j][1] + d[j][3]) * 72) return [i, j]
        }
        return [-1, -1]
    }

    property QtObject _p: SystemPalette { id: palet }
    readonly property bool koyuMu: (palet.window.r * 0.3 + palet.window.g * 0.59 + palet.window.b * 0.11) < 0.5
    readonly property color vurgu: koyuMu ? "#4cc2ff" : "#005fb8"
    readonly property color zemin: koyuMu ? "#2c2c2c" : "#f9f9f9"
    readonly property color cizgi: koyuMu ? "#454545" : "#d6d6d6"

    property Window _panel: Window {
        id: panel
        flags: Qt.BypassWindowManagerHint | Qt.FramelessWindowHint
        color: "transparent"; visible: false
        width: 6 * 124 - 12 + 32; height: 104
        Timer { interval: 200; repeat: true; running: panel.visible && !kok.suruklenen; onTriggered: if (kok.etkin() !== kok.pencere) panel.visible = false }
        Timer { interval: 6000; running: panel.visible && !kok.suruklenen && !fare.containsMouse; onTriggered: panel.visible = false }
        Rectangle {
            anchors.fill: parent; radius: 8; color: kok.zemin; border.width: 1; border.color: kok.cizgi
            MouseArea { id: fare; anchors.fill: parent; hoverEnabled: true
                onPositionChanged: function (o) { if (kok.suruklenen) return; var b = kok.bul(o.x - 16, o.y - 16); kok.zd = b[0]; kok.zb = b[1] }
                onExited: if (!kok.suruklenen) kok.zd = kok.zb = -1
                onClicked: function (o) { var b = kok.bul(o.x - 16, o.y - 16); if (b[0] >= 0) kok.sec(b[0], b[1]) } }
            Row {
                id: icerik; x: 16; y: 16; spacing: 12
                Repeater {
                    model: kok.duzenler
                    Item {
                        id: dz
                        required property var modelData
                        required property int index
                        width: 112; height: 72
                        Repeater {
                            model: dz.modelData
                            Rectangle {
                                required property var modelData
                                required property int index
                                readonly property bool sec: kok.zd === dz.index && kok.zb === index
                                x: modelData[0] * 112 + 1; y: modelData[1] * 72 + 1; width: modelData[2] * 112 - 3; height: modelData[3] * 72 - 3; radius: 4
                                color: sec ? kok.vurgu : kok.koyuMu ? "#3d3d3d" : "#ededed"; border.width: 1; border.color: sec ? kok.vurgu : kok.koyuMu ? "#6a6a6a" : "#b8b8b8"
                            }
                        }
                    }
                }
            }
        }
    }

    // ——— kalan yer için öneriler ———
    property Window _oner: Window {
        id: oner
        flags: Qt.BypassWindowManagerHint | Qt.FramelessWindowHint
        color: "transparent"; visible: false
        readonly property int sutun: Math.max(1, Math.min(kok.adaylar.length, Math.floor((width - 40) / 250), Math.ceil(Math.sqrt(kok.adaylar.length))))
        readonly property int kartEn: Math.min(300, (width - 40 - (sutun - 1) * 14) / sutun)
        Timer { interval: 200; repeat: true; running: oner.visible; onTriggered: if (kok.yerlesen.indexOf(kok.etkin()) < 0) oner.visible = false }
        Rectangle {
            anchors.fill: parent; anchors.margins: 8; radius: 8; color: kok.zemin; opacity: 0.97; border.width: 1; border.color: kok.cizgi
            MouseArea { anchors.fill: parent; onClicked: { oner.visible = false; kok.kalan = [] } }
            Flickable {
                anchors.fill: parent; anchors.margins: 12; clip: true; contentHeight: Math.max(height, ag.height); boundsBehavior: Flickable.StopAtBounds
                Grid {
                    id: ag; columns: oner.sutun; spacing: 14; anchors.horizontalCenter: parent.horizontalCenter; y: Math.max(0, (parent.height - height) / 2)
                    Repeater {
                        model: oner.visible ? kok.adaylar : []
                        Rectangle {
                            id: kart
                            required property var modelData
                            width: oner.kartEn; height: width * 0.62 + 34; radius: 8
                            color: kf.containsMouse ? (kok.koyuMu ? "#3d3d3d" : "#ffffff") : "transparent"; border.width: kf.containsMouse ? 2 : 1; border.color: kf.containsMouse ? kok.vurgu : kok.cizgi
                            Text { x: 10; y: 6; width: parent.width - 20; height: 22; elide: Text.ElideRight; textFormat: Text.PlainText; text: kart.modelData.caption; font.family: "Selawik"; font.pixelSize: 12; color: kok.koyuMu ? "#ffffff" : "#1b1b1b" }
                            Item {
                                id: kap; x: 8; y: 32; width: parent.width - 16; height: parent.height - 40
                                readonly property real o: Math.min(width / Math.max(1, kart.modelData.width), height / Math.max(1, kart.modelData.height))
                                W.WindowThumbnailItem { anchors.centerIn: parent; width: kart.modelData.width * kap.o; height: kart.modelData.height * kap.o; wId: kart.modelData.internalId } //5
                                KWin.WindowThumbnail { anchors.centerIn: parent; width: kart.modelData.width * kap.o; height: kart.modelData.height * kap.o; wId: kart.modelData.internalId } //6
                            }
                            MouseArea { id: kf; anchors.fill: parent; hoverEnabled: true; onClicked: kok.onerSec(kart.modelData) }
                        }
                    }
                }
            }
        }
    }
}
