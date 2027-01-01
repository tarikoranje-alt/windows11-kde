import QtQuick 2.15
import org.kde.kirigami 2.19 as Kirigami
Item {
    id: k
    property var pano
    property var renk
    property string kimlik
    readonly property var komut: pano.komut
    implicitHeight: s.height
    property var sehir: []
    property var fark: ({})
    property date simdi: new Date()
    property bool sec: false
    readonly property var hepsi: [["Europe/Istanbul", "İstanbul", "Istanbul"], ["Europe/London", "Londra", "London"], ["Europe/Berlin", "Berlin", "Berlin"], ["Europe/Amsterdam", "Amsterdam", "Amsterdam"], ["Europe/Paris", "Paris", "Paris"], ["Europe/Madrid", "Madrid", "Madrid"], ["Europe/Moscow", "Moskova", "Moscow"],
        ["Asia/Baku", "Bakü", "Baku"], ["Asia/Riyadh", "Mekke", "Mecca"], ["Asia/Dubai", "Dubai", "Dubai"], ["Asia/Kolkata", "Yeni Delhi", "New Delhi"], ["Asia/Shanghai", "Pekin", "Beijing"], ["Asia/Seoul", "Seul", "Seoul"], ["Asia/Tokyo", "Tokyo", "Tokyo"], ["Australia/Sydney", "Sidney", "Sydney"],
        ["America/New_York", "New York", "New York"], ["America/Chicago", "Chicago", "Chicago"], ["America/Los_Angeles", "Los Angeles", "Los Angeles"], ["America/Sao_Paulo", "São Paulo", "São Paulo"]]
    property var secenekler: [{ ad: renk.c("Şehirleri seç", "Choose cities"), simge: "ayar", is: function () { sec = !sec } }]
    Component.onCompleted: { sehir = pano.veri(kimlik).sehir || ["Europe/Istanbul", "Europe/London", "America/New_York"]; oku() }
    // saat farkını sistemden al (yaz saati değişebilir)
    function oku() { komut.calistir("for z in " + hepsi.map(function (x) { return x[0] }).join(" ") + "; do echo \"$z $(TZ=$z date +%z)\"; done; # " + kimlik, function (c) { var f = {}; c.trim().split("\n").forEach(function (x) { var y = x.split(" "), n = parseInt(y[1].slice(1, 3), 10) * 60 + parseInt(y[1].slice(3), 10); f[y[0]] = y[1][0] === "-" ? -n : n }); fark = f }) }
    Connections { target: k.pano; function onSaniye() { var d = new Date(); if (d.getMinutes() !== k.simdi.getMinutes()) { if (d.getHours() !== k.simdi.getHours()) k.oku(); k.simdi = d } } }
    Column { id: s; width: parent.width; spacing: 4
        Repeater { model: k.sec ? [] : k.hepsi.filter(function (x) { return k.sehir.indexOf(x[0]) >= 0 })
            Item { width: s.width; height: 42
                readonly property int dk: (k.fark[modelData[0]] || 0) + k.simdi.getTimezoneOffset()
                readonly property date o: new Date(k.simdi.getTime() + dk * 60000)
                readonly property int gun: { var a = new Date(o.getFullYear(), o.getMonth(), o.getDate()), b = new Date(k.simdi.getFullYear(), k.simdi.getMonth(), k.simdi.getDate()); return Math.round((a - b) / 86400000) }
                Yazi { y: 3; text: k.renk.tr ? modelData[1] : modelData[2]; color: k.renk.yazi }
                Yazi { y: 22; font.pixelSize: 11; color: k.renk.soluk; text: (parent.gun > 0 ? k.renk.c("Yarın", "Tomorrow") : parent.gun < 0 ? k.renk.c("Dün", "Yesterday") : k.renk.c("Bugün", "Today")) + ", " + (parent.dk ? (parent.dk > 0 ? "+" : "−") + Number(Math.abs(parent.dk) / 60).toLocaleString(Qt.locale(), "f", parent.dk % 60 ? 1 : 0) + k.renk.c(" sa", " h") : k.renk.c("aynı saat", "same time")) }
                Yazi { anchors.right: parent.right; y: 6; font.pixelSize: 21; text: Qt.formatTime(parent.o, Qt.locale().timeFormat(Locale.ShortFormat)); color: k.renk.yazi } } }
        Yazi { visible: !k.sec && k.sehir.length === 0; font.pixelSize: 12; color: k.renk.soluk; text: k.renk.c("Şehir seçilmemiş", "No cities chosen") }
        Grid { visible: k.sec; columns: 2; Repeater { model: k.sec ? k.hepsi : []
            Tus { readonly property bool v: k.sehir.indexOf(modelData[0]) >= 0; width: s.width / 2; height: 28; renk: k.renk; ad: k.renk.tr ? modelData[1] : modelData[2]
                onTikla: { var l = v ? k.sehir.filter(function (x) { return x !== modelData[0] }) : k.sehir.concat([modelData[0]]); k.sehir = l; k.pano.koy(k.kimlik, "sehir", l) }
                Rectangle { x: 6; anchors.verticalCenter: parent.verticalCenter; width: 16; height: 16; radius: 3; color: parent.v ? k.renk.vurgu : "transparent"; border.width: 1; border.color: parent.v ? k.renk.vurgu : k.renk.soluk
                    Kirigami.Icon { anchors.centerIn: parent; visible: parent.parent.v; width: 10; height: 10; source: Qt.resolvedUrl("../resimler/tik.svg"); isMask: true; color: k.renk.vurguYazi } }
                Yazi { x: 30; width: parent.width - 34; anchors.verticalCenter: parent.verticalCenter; font.pixelSize: 12; text: parent.ad; color: k.renk.yazi } } } }
        Tus { visible: k.sec; width: 90; height: 28; renk: k.renk; ad: k.renk.c("Tamam", "Done"); color: k.renk.vurgu; onTikla: k.sec = false; Yazi { anchors.centerIn: parent; text: parent.ad; color: k.renk.vurguYazi } }
    }
}
