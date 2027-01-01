// Windows kısayollarının KDE'de karşılığı olmayanları. Tuş başkasındaysa KWin onu vermez, kullanıcınınki kalır.
var etkin = function () { return workspace.activeWindow !== undefined ? workspace.activeWindow : workspace.activeClient }
var pencereler = function () { return workspace.windowList ? workspace.windowList() : workspace.clientList() }
var olagan = function (w) { return w && w.normalWindow && !w.skipTaskbar }

// Görev çubuğundaki parçalara iş verir: parça, "istek" ayarı değişince işi yapar
var sayac = 0
function iste(parca, is) {
    var js = "var b=0;panels().forEach(function(p){p.widgets('windows11." + parca + "').forEach(function(w){if(b++)return;" +
        "w.currentConfigGroup=['General'];w.writeConfig('istek','" + is + ":" + Date.now() + "." + (++sayac) + "');w.reloadConfig()})})"
    callDBus("org.kde.plasmashell", "/PlasmaShell", "org.kde.PlasmaShell", "evaluateScript", js)
}
function tus(ad, dizi, is) { registerShortcut("Windows 11: " + ad, "Windows 11: " + ad, dizi, is) }

tus("Search", "Meta+S", function () { iste("baslat", "ara") })
tus("Search (Q)", "Meta+Q", function () { iste("baslat", "ara") })
tus("Quick Link menu", "Meta+X", function () { iste("baslat", "x") })
tus("Quick Settings", "Meta+A", function () { iste("hizli", "ac") })
tus("Notifications", "Meta+N", function () { iste("saat", "ac") })
tus("Widgets", "Meta+W", function () { iste("widget", "ac") })
tus("Accessibility settings", "Meta+U", function () { iste("baslat", "erisim") })
tus("Display settings", "Meta+K", function () { iste("baslat", "ekran") })
tus("About this computer", "Meta+Pause", function () { iste("baslat", "hakkinda") })
tus("Task Manager", "Ctrl+Shift+Esc", function () { iste("baslat", "gorev") })
tus("Sound output", "Meta+Ctrl+V", function () { iste("baslat", "ses") })

// ——— pencere yerleşimi: Windows'taki sırayla ———
function alan(w) { return workspace.clientArea(KWin.MaximizeArea, w) }
function yer(w) {
    var a = alan(w), g = w.frameGeometry, y = function (p, q) { return Math.abs(p - q) < 40 }
    var tamEn = y(g.width, a.width), tamBoy = y(g.height, a.height), sol = y(g.x, a.x), ust = y(g.y, a.y)
    var sag = y(g.x + g.width, a.x + a.width), alt = y(g.y + g.height, a.y + a.height)
    if (tamEn && tamBoy) return "tam"
    if (tamBoy && sol && !sag) return "sol"
    if (tamBoy && sag && !sol) return "sag"
    if (y(g.height, a.height / 2) && (sol !== sag)) return (ust ? "ust" : alt ? "alt" : "") + (sol ? "Sol" : "Sag")
    return ""
}
// Plasma 6: köşedeki pencere önce serbest bırakılmazsa yarıma dönmüyor
function yasla(ad) { var w = etkin(); if (yeni && ad.length < 6 && w.tile) w.tile = null; workspace["slotWindowQuickTile" + ad]() }
var yeni = typeof workspace.desktops === "object"      // Plasma 6'da masaüstleri nesne, 5'te sayı
tus("Maximize or snap up", "Meta+Up", function () {
    var w = etkin(); if (!olagan(w)) return
    switch (yer(w)) {
    case "sol": yasla("TopLeft"); break
    case "sag": yasla("TopRight"); break
    case "altSol": yasla("Left"); break
    case "altSag": yasla("Right"); break
    default: w.setMaximize(true, true)
    }
})
tus("Restore, snap down or minimize", "Meta+Down", function () {
    var w = etkin(); if (!olagan(w)) return
    switch (yer(w)) {
    case "tam": w.setMaximize(false, false); break
    case "sol": yasla("BottomLeft"); break
    case "sag": yasla("BottomRight"); break
    case "ustSol": yasla("Left"); break
    case "ustSag": yasla("Right"); break
    default: w.minimized = true
    }
})
tus("Stretch to full height", "Meta+Shift+Up", function () { var w = etkin(); if (olagan(w)) w.setMaximize(true, false) })
tus("Restore height", "Meta+Shift+Down", function () { var w = etkin(); if (olagan(w)) w.setMaximize(false, false) })

// ——— küçült, geri aç ———
var inenler = []
function indir(l) { l.forEach(function (w) { w.minimized = true }); if (l.length) inenler = l }
function acik(haric) { return pencereler().filter(function (w) { return olagan(w) && !w.minimized && w !== haric && w.minimizable }) }
function one(w) { if (yeni) workspace.activeWindow = w; else workspace.activeClient = w }
function geriAc() { var l = inenler; inenler = []; l.forEach(function (w) { w.minimized = false }); if (l.length) one(l[l.length - 1]) }
tus("Minimize all windows", "Meta+M", function () { indir(acik(null)) })
tus("Restore minimized windows", "Meta+Shift+M", geriAc)
tus("Minimize all but the active window", "Meta+Home", function () {
    var w = etkin(), l = acik(w)
    if (!olagan(w)) return
    if (l.length) indir(l); else { geriAc(); one(w) }
})
var kaldir = function (w) { inenler = inenler.filter(function (x) { return x !== w }) }
if (workspace.windowRemoved) workspace.windowRemoved.connect(kaldir); else workspace.clientRemoved.connect(kaldir)

// ——— sanal masaüstleri ———
tus("New desktop", "Meta+Ctrl+D", function () {
    if (yeni) { var n = workspace.desktops.length; workspace.createDesktop(n, ""); if (workspace.desktops.length > n) workspace.currentDesktop = workspace.desktops[n] }
    else { var m = workspace.desktops; workspace.createDesktop(m, ""); if (workspace.desktops > m) workspace.currentDesktop = m + 1 }
})
tus("Close desktop", "Meta+Ctrl+F4", function () {
    if (yeni) { if (workspace.desktops.length > 1) workspace.removeDesktop(workspace.currentDesktop) }
    else if (workspace.desktops > 1) workspace.removeDesktop(workspace.currentDesktop - 1)
})
