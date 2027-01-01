// Eski panellerdeki sabitlenmiş uygulamaları al, panelleri kaldır, Windows 11 görev çubuğunu kur
var sabit = "", eski = panels()
for (var i = 0; i < eski.length; i++) {
    var w = eski[i].widgets()
    for (var j = 0; j < w.length; j++) {
        if (w[j].type === "org.kde.plasma.icontasks" || w[j].type === "org.kde.plasma.taskmanager") {
            w[j].currentConfigGroup = ["General"]
            var l = String(w[j].readConfig("launchers", ""))
            if (l.length > sabit.length) sabit = l
        }
    }
}
if (!sabit) sabit = "applications:systemsettings.desktop,preferred://filemanager,preferred://browser"
var ekran = eski.length ? Math.max(0, eski[0].screen) : 0      // kabuk yeni açıldıysa -1 dönebiliyor
for (var i = eski.length - 1; i >= 0; i--) eski[i].remove()
var p = new Panel
p.location = "bottom"
p.height = 48
try { p.floating = false } catch (e) {}
try { p.lengthMode = "fill" } catch (e) {}
try { p.hiding = "none" } catch (e) {}
function bosluk() { var b = p.addWidget("org.kde.plasma.panelspacer"); b.currentConfigGroup = ["General"]; b.writeConfig("expanding", true) }
p.addWidget("windows11.widget")
bosluk()
var b = p.addWidget("windows11.baslat")
b.globalShortcut = "Alt+F1"
var g = p.addWidget("org.kde.plasma.icontasks")
g.currentConfigGroup = ["General"]
g.writeConfig("launchers", sabit.split(","))
g.writeConfig("fill", false)
g.writeConfig("iconSpacing", 0)
g.writeConfig("maxStripes", 1)
bosluk()
var t = p.addWidget("org.kde.plasma.systemtray")
p.addWidget("windows11.hizli")
p.addWidget("windows11.saat")
// bunların yerini hızlı ayarlar ve saat alır; okun altında durmaya devam ederler
var gizli = ["org.kde.plasma.networkmanagement", "org.kde.plasma.volume", "org.kde.plasma.battery", "org.kde.plasma.brightness", "org.kde.plasma.bluetooth", "org.kde.plasma.notifications",
    "org.kde.plasma.clipboard", "org.kde.plasma.devicenotifier", "org.kde.kscreen", "org.kde.plasma.keyboardlayout"]
// Plasma 6.7'ye kadar tepsi ayrı bir kapsayıcıdır, sonrasında ayarı doğrudan kendisinde tutar
var no = t.readConfig("SystrayContainmentId"), c = no ? desktopById(no) : t
if (c) {
    c.currentConfigGroup = ["General"]
    c.writeConfig("hiddenItems", gizli)
    c.reloadConfig()
}
// öteki ekranlar: Windows'taki gibi Başlat ve o ekranın uygulamaları
// Plasma 5'te betik çubuğun ekranını seçemiyor
for (var e = 0; parseInt(applicationVersion) >= 6 && e < screenCount; e++) {
    if (e === p.screen) continue
    var q = new Panel
    q.screen = e; q.location = "bottom"; q.height = 48
    try { q.floating = false } catch (x) {}
    try { q.lengthMode = "fill" } catch (x) {}
    try { q.hiding = "none" } catch (x) {}
    var bos = function () { var b = q.addWidget("org.kde.plasma.panelspacer"); b.currentConfigGroup = ["General"]; b.writeConfig("expanding", true) }
    bos()
    q.addWidget("windows11.baslat")
    var u = q.addWidget("org.kde.plasma.icontasks")
    u.currentConfigGroup = ["General"]
    u.writeConfig("launchers", sabit.split(","))
    u.writeConfig("fill", false); u.writeConfig("iconSpacing", 0); u.writeConfig("maxStripes", 1); u.writeConfig("showOnlyCurrentScreen", true)
    bos()
    q.addWidget("windows11.saat")
}
print("tamam " + p.id)
// Plasma 5 yeni çubuğu başka ekrana koyabiliyor; ekranı install.sh, kabuk kapalıyken ayar dosyasına yazar
if (parseInt(applicationVersion) < 6 && screenCount > 1) print("EKRAN " + p.id + " " + ekran)
