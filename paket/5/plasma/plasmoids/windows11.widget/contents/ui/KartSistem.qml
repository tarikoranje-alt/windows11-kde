import QtQuick 2.15
import org.kde.kirigami 2.19 as Kirigami
Item {
    id: k
    property var pano
    property var renk
    property string kimlik
    property var secenekler: []
    readonly property var komut: pano.komut
    implicitHeight: s.height
    property var once: null
    property var olcum: []
    function gb(x) { return (x / 1048576).toLocaleString(Qt.locale(), "f", 1) }
    function oku() {
        komut.calistir("head -n1 /proc/stat; grep -E '^(MemTotal|MemAvailable):' /proc/meminfo; df -Pk \"$HOME\" | tail -n1; cat /sys/class/power_supply/BAT*/capacity /sys/class/power_supply/macsmc-battery/capacity 2>/dev/null | head -n1; # " + kimlik, function (c) {
            var l = c.split("\n"), a = l[0].trim().split(/\s+/).slice(1, 9).map(Number), top = a.reduce(function (x, y) { return x + y }, 0), bos = a[3] + a[4], o = []
            var is = once && top > once[0] ? 1 - (bos - once[1]) / (top - once[0]) : -1; once = [top, bos]
            o.push({ ad: renk.c("İşlemci", "CPU"), o: Math.max(0, is), y: is < 0 ? "…" : yuzde(is * 100) })
            var T = parseInt(l[1].split(/\s+/)[1]), K = T - parseInt(l[2].split(/\s+/)[1])
            o.push({ ad: renk.c("Bellek", "Memory"), o: K / T, y: gb(K) + " / " + gb(T) + " GB" })
            var d = l[3].trim().split(/\s+/), n = d.length
            o.push({ ad: renk.c("Disk", "Disk"), o: 1 - d[n - 3] / (Number(d[n - 4]) + Number(d[n - 3])), y: Math.round(d[n - 3] / 1048576) + renk.c(" GB boş", " GB free") })
            if (l[4] && !isNaN(parseInt(l[4]))) o.push({ ad: renk.c("Pil", "Battery"), o: parseInt(l[4]) / 100, y: yuzde(parseInt(l[4])) })
            olcum = o
        })
    }
    function yuzde(x) { return renk.tr ? "%" + Math.round(x) : Math.round(x) + "%" }
    property int say: 0
    Connections { target: k.pano; function onSaniye() { if (k.say++ % 2 === 0) k.oku() } }
    Column { id: s; width: parent.width; spacing: 9
        Repeater { model: 4
            Item { readonly property var o: k.olcum[index] || null; visible: o !== null; width: s.width; height: 30
                Yazi { text: parent.o ? parent.o.ad : ""; color: k.renk.yazi } Yazi { anchors.right: parent.right; text: parent.o ? parent.o.y : ""; color: k.renk.soluk; font.pixelSize: 12 }
                Rectangle { y: 23; width: parent.width; height: 4; radius: 2; color: k.renk.cizgi
                    Rectangle { height: 4; radius: 2; color: k.renk.vurgu; width: parent.width * Math.max(0, Math.min(1, parent.parent.o ? parent.parent.o.o : 0)); Behavior on width { NumberAnimation { duration: 300 } } } } } }
        Tus { width: gy.implicitWidth + 24; height: 30; renk: k.renk; ad: gy.text; color: uzerinde ? k.renk.uzeri : k.renk.kart; border.width: 1; border.color: k.renk.cizgi; onTikla: { k.komut.calistir("plasma-systemmonitor || ksysguard"); k.pano.kapat() }
            Yazi { id: gy; anchors.centerIn: parent; font.pixelSize: 12; text: k.renk.c("Görev Yöneticisi", "Task Manager"); color: k.renk.yazi } }
    }
}
