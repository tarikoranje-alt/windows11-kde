import QtQuick
import org.kde.kwin as KWin
import org.kde.kirigami as Kirigami
import "Ceviri.js" as Ceviri

// Windows 11 Görev Görünümü: üstte açık pencereler, altta masaüstleri
KWin.SceneEffect {
    id: e
    property bool acik: false
    property bool kapaniyor: false
    function c(a, b) { return Ceviri.cevir(Qt.locale().name.substring(0, 2), a, b) }
    function ac() { if (visible) { kapat(); return } kapaniyor = false; visible = true; acik = true }
    function kapat() { if (!visible || kapaniyor) return; kapaniyor = true; acik = false; son.restart() }
    Timer { id: son; interval: 210; onTriggered: { e.visible = false; e.kapaniyor = false } }
    onVisibleChanged: if (!visible) { acik = false; kapaniyor = false }

    KWin.ShortcutHandler { name: "Windows 11: Task View"; text: "Windows 11: Task View"; sequence: "Meta+Tab"; onActivated: e.ac() }
    KWin.SwipeGestureHandler { direction: KWin.SwipeGestureHandler.Direction.Up; fingerCount: 3; onActivated: if (!e.visible) e.ac() }

    KWin.VirtualDesktopModel { id: masalar }
    KWin.WindowModel { id: pencereModeli }

    component Yazi: Text { font.family: "Selawik"; font.pixelSize: 13; elide: Text.ElideRight; textFormat: Text.PlainText; verticalAlignment: Text.AlignVCenter }
    component Carpi: Rectangle {
        property alias uzerinde: cf.containsMouse
        signal tikla()
        width: 30; height: 30; radius: 4; color: cf.containsMouse ? "#c42b1c" : "transparent"
        Rectangle { anchors.centerIn: parent; width: 14; height: 1.2; rotation: 45; antialiasing: true; color: parent.uzerinde || kd ? "#fff" : "#1b1b1b" }
        Rectangle { anchors.centerIn: parent; width: 14; height: 1.2; rotation: -45; antialiasing: true; color: parent.uzerinde || kd ? "#fff" : "#1b1b1b" }
        property bool kd: true
        MouseArea { id: cf; anchors.fill: parent; hoverEnabled: true; onClicked: parent.tikla() }
    }

    delegate: FocusScope {
        id: s
        readonly property var ekran: KWin.SceneView.screen
        readonly property color zemin: Kirigami.Theme.backgroundColor
        readonly property bool koyu: (zemin.r * 0.3 + zemin.g * 0.59 + zemin.b * 0.11) < 0.5
        readonly property color yazi: koyu ? "#ffffff" : "#1b1b1b"
        readonly property color vurgu: koyu ? "#4cc2ff" : "#005fb8"
        property var bakilan: KWin.Workspace.currentDesktop        // altta üzerine gelinen masaüstünün pencereleri gösterilir
        property int secili: -1
        property real oran: e.acik ? 1 : 0
        Behavior on oran { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
        focus: true
        Component.onCompleted: { forceActiveFocus(); yerles() }

        readonly property real altBoy: 190
        readonly property int barBoy: 48
        property var yerler: []
        function yerles() {     // satırlara böl, en büyük sığan boyu seç
            var l = [], n = pencereler.count
            for (var i = 0; i < n; i++) { var o = pencereler.itemAt(i); if (!o) { bekle.restart(); return } l.push(o.pencere) }
            var ar = 28, bas = 36, W = width * 0.88, H = height - altBoy - barBoy - 56, en = null
            if (n < 1 || W < 100) { yerler = []; return }
            for (var satir = 1; satir <= Math.min(n, 5); satir++) {
                var g = l.map(function (w) { return Math.max(0.5, Math.min(3, w.width / Math.max(1, w.height))) }), top = g.reduce(function (a, b) { return a + b }, 0)
                var hedef = top / satir, s2 = [[]], t = 0
                g.forEach(function (x, k) { if (t > 0 && t + x / 2 > hedef && s2.length < satir) { s2.push([]); t = 0 } s2[s2.length - 1].push(k); t += x })
                var h = (H - (s2.length - 1) * ar) / s2.length - bas
                s2.forEach(function (d) { var tt = d.reduce(function (a, k) { return a + g[k] }, 0); h = Math.min(h, (W - (d.length - 1) * ar) / tt) })
                h = Math.min(h, H * 0.62)
                if (h > 40 && (!en || h > en.h)) en = { h: h, s: s2, g: g }
            }
            if (!en) return
            var c = [], yuk = en.s.length * (en.h + bas) + (en.s.length - 1) * ar, y = 28 + (H - yuk) / 2
            en.s.forEach(function (d) {
                var ge = d.reduce(function (a, k) { return a + en.g[k] * en.h }, 0) + (d.length - 1) * ar, x = (width - ge) / 2
                d.forEach(function (k) { c[k] = Qt.rect(Math.round(x), Math.round(y), Math.round(en.g[k] * en.h), Math.round(en.h + bas)); x += en.g[k] * en.h + ar })
                y += en.h + bas + ar
            })
            yerler = c
        }
        Timer { id: bekle; interval: 10; onTriggered: s.yerles() }
        onWidthChanged: bekle.restart()
        onHeightChanged: bekle.restart()
        function sec(w) { if (w) { KWin.Workspace.currentDesktop = bakilan; w.minimized = false; KWin.Workspace.activeWindow = w } e.kapat() }

        Keys.onPressed: function (o) {
            o.accepted = true
            var n = pencereler.count
            if (o.key === Qt.Key_Escape) e.kapat()
            else if (o.key === Qt.Key_Right || o.key === Qt.Key_Tab) secili = n ? (secili + 1) % n : -1
            else if (o.key === Qt.Key_Left || o.key === Qt.Key_Backtab) secili = n ? (Math.max(secili, 0) + n - 1) % n : -1
            else if (o.key === Qt.Key_Down || o.key === Qt.Key_Up) {        // en yakın üst ya da alt pencere
                var r = yerler[Math.max(0, secili)], en = -1, u = 1e9
                for (var i = 0; r && i < n; i++) { var q = yerler[i]; if (!q || (o.key === Qt.Key_Down ? q.y <= r.y + 5 : q.y >= r.y - 5)) continue
                    var m = Math.abs(q.y - r.y) * 3 + Math.abs(q.x + q.width / 2 - r.x - r.width / 2); if (m < u) { u = m; en = i } }
                if (en >= 0) secili = en
            }
            else if ((o.key === Qt.Key_Return || o.key === Qt.Key_Enter || o.key === Qt.Key_Space) && secili >= 0) { var x = pencereler.itemAt(secili); if (x) sec(x.pencere) }
            else if (o.key === Qt.Key_Delete && secili >= 0) { var z = pencereler.itemAt(secili); if (z) z.pencere.closeWindow() }
            else o.accepted = false
        }

        KWin.DesktopBackground { anchors.fill: parent; activity: KWin.Workspace.currentActivity; desktop: KWin.Workspace.currentDesktop; outputName: s.ekran.name }
        Rectangle { anchors.fill: parent; color: s.koyu ? "#1c1c1c" : "#e6ebf1"; opacity: s.oran * (s.koyu ? 0.78 : 0.72) }
        MouseArea { anchors.fill: parent; onClicked: e.kapat() }

        // ——— pencereler ———
        Repeater {
            id: pencereler
            model: KWin.WindowFilterModel {
                activity: KWin.Workspace.currentActivity; desktop: s.bakilan; screenName: s.ekran.name; windowModel: pencereModeli
                minimizedWindows: true
                windowType: ~KWin.WindowFilterModel.Dock & ~KWin.WindowFilterModel.Desktop & ~KWin.WindowFilterModel.Notification & ~KWin.WindowFilterModel.CriticalNotification
            }
            onCountChanged: { s.secili = -1; bekle.restart() }
            Item {
                id: p
                required property var window
                required property int index
                readonly property var pencere: window
                readonly property bool gizli: window.skipSwitcher || window.skipTaskbar
                readonly property rect hedef: s.yerler[index] || Qt.rect(s.width / 2 - 100, s.height / 2 - 80, 200, 160)
                readonly property real gx: window.x - s.ekran.geometry.x
                readonly property real gy: window.y - s.ekran.geometry.y
                visible: !gizli && s.yerler.length > index
                x: window.minimized ? hedef.x : gx + (hedef.x - gx) * s.oran
                y: window.minimized ? hedef.y + (1 - s.oran) * 60 : gy + (hedef.y - gy) * s.oran
                width: window.minimized ? hedef.width : window.width + (hedef.width - window.width) * s.oran
                height: window.minimized ? hedef.height : window.height + (hedef.height - window.height) * s.oran
                opacity: window.minimized || s.bakilan !== KWin.Workspace.currentDesktop ? s.oran : 1
                scale: pf.pressed ? 0.98 : 1
                readonly property bool uzerinde: ust.hovered
                HoverHandler { id: ust }
                Rectangle { anchors.fill: parent; anchors.margins: -8; anchors.bottomMargin: -14; radius: 14; color: "#000"; opacity: 0.10 * s.oran }
                Rectangle { anchors.fill: parent; anchors.margins: -3; radius: 11; color: "transparent"; border.width: 3; border.color: s.vurgu; visible: p.uzerinde || s.secili === p.index; opacity: s.oran }
                Rectangle { anchors.fill: parent; radius: 8; color: s.koyu ? "#2d2d2d" : "#f7f9fb"; opacity: s.oran }
                Kirigami.Icon { x: 10; y: 10; width: 16; height: 16; source: p.window.icon; opacity: s.oran }
                Yazi { x: 34; width: p.width - 74; height: 36; text: p.window.caption; color: s.yazi; opacity: s.oran }
                Carpi { anchors.right: parent.right; anchors.rightMargin: 3; y: 3; visible: p.uzerinde && p.window.closeable; z: 3; kd: s.koyu; onTikla: p.window.closeWindow() }
                MouseArea { id: pf; anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.MiddleButton; drag.target: null
                    onClicked: function (o) { if (o.button === Qt.MiddleButton) p.window.closeWindow(); else s.sec(p.window) }
                    property point bas
                    onPressed: function (o) { bas = Qt.point(o.x, o.y) }
                    onPositionChanged: function (o) { if (pressed && !tasi.visible && Math.abs(o.x - bas.x) + Math.abs(o.y - bas.y) > 14) tasi.pencere = p.window; if (tasi.pencere) { var q = mapToItem(s, o.x, o.y); tasi.x = q.x - tasi.width / 2; tasi.y = q.y - tasi.height / 2 } }
                    onReleased: function (o) { if (!tasi.pencere) return; var w = tasi.pencere; tasi.pencere = null; bas = Qt.point(-999, -999); var q = mapToItem(serit, o.x, o.y); serit.birak(w, q.x, q.y) }
                }
                KWin.WindowThumbnail { x: 1; y: 36 * s.oran; width: parent.width - 2; height: parent.height - y - 1; wId: p.window.internalId; opacity: tasi.pencere === p.window ? 0.35 : 1 }
            }
        }
        Yazi { anchors.horizontalCenter: parent.horizontalCenter; y: (s.height - s.altBoy - s.barBoy) / 2 - 10; visible: pencereler.count === 0; opacity: s.oran; font.pixelSize: 16; color: s.yazi; text: e.c("Bu masaüstünde açık pencere yok", "No open windows on this desktop") }

        // ——— masaüstleri ———
        Rectangle {
            id: serit
            anchors.horizontalCenter: parent.horizontalCenter
            y: s.height - s.barBoy - (s.altBoy - 10) * s.oran - 8; opacity: s.oran
            width: Math.min(s.width - 40, dizi.width + 28); height: s.altBoy - 18; radius: 10
            color: s.koyu ? Qt.rgba(0.13, 0.13, 0.13, 0.86) : Qt.rgba(0.96, 0.97, 0.98, 0.86); border.width: 1; border.color: s.koyu ? "#30ffffff" : "#22000000"
            readonly property real en: Math.min(184, (s.width - 80) / (masaTekrar.count + 1) - 12)
            readonly property real boy: en * s.height / Math.max(1, s.width)
            function birak(w, x, y) {
                for (var i = 0; i < masaTekrar.count; i++) { var o = masaTekrar.itemAt(i), q = o.mapFromItem(serit, x, y); if (q.x >= 0 && q.x <= o.width && y > -30) { w.desktops = [o.desktop]; return } }
                if (y > -30 && x > 0 && x < width) { var n = masaTekrar.count; masalar.create(n); var l = KWin.Workspace.desktops; if (l.length > n) w.desktops = [l[n]] }
            }
            MouseArea { anchors.fill: parent }
            Row {
                id: dizi
                x: 14; y: 8; spacing: 12
                Repeater {
                    id: masaTekrar
                    model: masalar
                    Item {
                        id: m
                        required property var desktop
                        required property int index
                        readonly property bool simdiki: desktop === KWin.Workspace.currentDesktop
                        width: serit.en; height: serit.height - 14
                        HoverHandler { id: mf; onHoveredChanged: if (hovered && e.acik) { s.bakilan = m.desktop } }
                        Rectangle { anchors.fill: parent; radius: 6; color: mf.hovered ? (s.koyu ? "#18ffffff" : "#90ffffff") : "transparent" }
                        Yazi { x: 6; y: 1; width: parent.width - 36; height: 28; text: m.desktop.name || e.c("Masaüstü ", "Desktop ") + (m.index + 1); color: s.yazi; font.pixelSize: 12 }
                        Item {
                            y: 30; width: parent.width; height: serit.boy; clip: true
                            KWin.DesktopBackground { anchors.fill: parent; activity: KWin.Workspace.currentActivity; desktop: m.desktop; outputName: s.ekran.name }
                            Repeater {
                                model: KWin.WindowFilterModel { activity: KWin.Workspace.currentActivity; desktop: m.desktop; screenName: s.ekran.name; windowModel: pencereModeli; minimizedWindows: false; windowType: ~KWin.WindowFilterModel.Desktop & ~KWin.WindowFilterModel.Dock & ~KWin.WindowFilterModel.Notification }
                                KWin.WindowThumbnail { required property var window; readonly property real k: serit.en / Math.max(1, s.width); wId: window.internalId; x: (window.x - s.ekran.geometry.x) * k; y: (window.y - s.ekran.geometry.y) * k; width: window.width * k; height: window.height * k; z: window.stackingOrder }
                            }
                        }
                        Rectangle { y: 30 + serit.boy + 5; anchors.horizontalCenter: parent.horizontalCenter; width: m.simdiki ? parent.width - 8 : 0; height: 3; radius: 1.5; color: s.vurgu }
                        MouseArea { anchors.fill: parent; onClicked: { KWin.Workspace.currentDesktop = m.desktop; e.kapat() } }
                        Carpi { anchors.right: parent.right; y: 0; width: 26; height: 26; kd: s.koyu; visible: mf.hovered && masaTekrar.count > 1; onTikla: { s.bakilan = Qt.binding(function () { return KWin.Workspace.currentDesktop }); masalar.remove(m.index) } }
                    }
                }
                Item {
                    width: serit.en; height: serit.height - 14
                    Yazi { x: 6; y: 1; height: 28; width: parent.width - 8; text: e.c("Yeni masaüstü", "New desktop"); color: s.yazi; font.pixelSize: 12 }
                    Rectangle { y: 30; width: parent.width; height: serit.boy; radius: 6; color: yf.containsMouse ? (s.koyu ? "#28ffffff" : "#ffffff") : (s.koyu ? "#14ffffff" : "#a0ffffff")
                        Rectangle { anchors.centerIn: parent; width: 22; height: 1.6; color: s.yazi } Rectangle { anchors.centerIn: parent; width: 1.6; height: 22; color: s.yazi } }
                    MouseArea { id: yf; anchors.fill: parent; hoverEnabled: true; onClicked: masalar.create(masaTekrar.count) }
                }
            }
        }
        // görev çubuğu yerinde durur (Windows'taki gibi); basınca kapanır
        Repeater {
            model: KWin.WindowFilterModel { screenName: s.ekran.name; windowModel: pencereModeli; windowType: KWin.WindowFilterModel.Dock }
            KWin.WindowThumbnail { required property var window; wId: window.internalId; x: window.x - s.ekran.geometry.x; y: window.y - s.ekran.geometry.y; width: window.width; height: window.height
                MouseArea { anchors.fill: parent; onClicked: e.kapat() } }
        }
        // sürüklenen pencere
        KWin.WindowThumbnail { id: tasi; property var pencere: null; visible: pencere !== null; z: 90; opacity: 0.9; width: 220; height: pencere ? 220 * pencere.height / Math.max(1, pencere.width) : 140; wId: pencere ? pencere.internalId : "" }
    }
}
