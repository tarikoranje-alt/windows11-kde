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
for (var i = eski.length - 1; i >= 0; i--) eski[i].remove()
var p = new Panel
p.location = "bottom"
p.height = 48
try { p.floating = false } catch (e) {}
try { p.lengthMode = "fill" } catch (e) {}
try { p.hiding = "none" } catch (e) {}
function bosluk() { var b = p.addWidget("org.kde.plasma.panelspacer"); b.currentConfigGroup = ["General"]; b.writeConfig("expanding", true) }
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
print("tamam " + p.id)
