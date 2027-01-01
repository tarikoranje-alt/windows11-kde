import QtQuick 2.15
import org.kde.kirigami 2.19 as Kirigami
Item {
    id: k
    property var pano
    property var renk
    property string kimlik
    property var secenekler: []
    readonly property var komut: pano.komut
    implicitHeight: calan ? 112 : 44
    property string calan: ""
    property string baslik: ""
    property string kim: ""
    property string kapak: ""
    property bool caliyor: false
    readonly property string bus: "busctl --user --timeout=2 --json=short "
    function tara() {
        // çalan varsa o, yoksa ilk oynatıcı
        komut.calistir("for a in $(busctl --user list --no-legend 2>/dev/null | grep -o '^org\\.mpris\\.MediaPlayer2\\.[^ ]*'); do s=$(" + bus + "get-property $a /org/mpris/MediaPlayer2 org.mpris.MediaPlayer2.Player PlaybackStatus 2>/dev/null); [ -n \"$s\" ] || continue; case $s in *Playing*) b=$a; d=1; break;; *) [ -n \"$b\" ] || b=$a;; esac; done; [ -n \"$b\" ] && echo \"$b ${d:-0}\" && " + bus + "get-property $b /org/mpris/MediaPlayer2 org.mpris.MediaPlayer2.Player Metadata; # " + kimlik, function (c) {
            var l = c.split("\n"), i = l[0].indexOf(" "), m = {}
            if (i < 0) { calan = ""; return }
            try { m = JSON.parse(l.slice(1).join("\n")).data } catch (e) {}
            var al = function (a) { return m[a] ? m[a].data : "" }, s = al("xesam:artist"), r = String(al("mpris:artUrl"))
            baslik = al("xesam:title") || renk.c("Adsız parça", "Untitled"); kim = (Array.isArray(s) ? s.join(", ") : s) || al("xesam:album") || ""
            kapak = r.indexOf("file://") === 0 ? r : ""      // yalnız bilgisayardaki kapak; internetten indirilmez
            caliyor = l[0].slice(i + 1) === "1"; calan = l[0].slice(0, i)
        })
    }
    function yap(is) { if (/^org\.mpris\.MediaPlayer2\.[\w.-]+$/.test(calan)) komut.calistir("busctl --user call " + calan + " /org/mpris/MediaPlayer2 org.mpris.MediaPlayer2.Player " + is, function () { tara() }) }
    property int say: 0
    Connections { target: k.pano; function onSaniye() { if (k.say++ % 2 === 0) k.tara() } }
    Yazi { visible: !k.calan; width: parent.width; wrapMode: Text.WordWrap; font.pixelSize: 12; color: k.renk.soluk; text: k.renk.c("Müzik ya da video açınca burada görünür.", "Music and videos you play will show up here.") }
    Item { visible: !!k.calan; anchors.fill: parent
        Rectangle { width: 60; height: 60; radius: 6; color: k.renk.cizgi; Kirigami.Icon { anchors.centerIn: parent; width: 32; height: 32; source: "audio-x-generic"; visible: !k.kapak } Image { anchors.fill: parent; source: k.kapak; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize: Qt.size(120, 120) } }
        Yazi { x: 74; y: 10; width: parent.width - 74; kalin: true; text: k.baslik; color: k.renk.yazi } Yazi { x: 74; y: 31; width: parent.width - 74; font.pixelSize: 12; text: k.kim; color: k.renk.soluk }
        Row { anchors.horizontalCenter: parent.horizontalCenter; y: 72; spacing: 8
            Repeater { model: [["media-skip-backward", "Previous", k.renk.c("Önceki", "Previous")], [k.caliyor ? "media-playback-pause" : "media-playback-start", "PlayPause", k.renk.c("Oynat ya da duraklat", "Play or pause")], ["media-skip-forward", "Next", k.renk.c("Sonraki", "Next")]]
                Tus { width: 40; height: 36; renk: k.renk; ad: modelData[2]; onTikla: k.yap(modelData[1]); Kirigami.Icon { anchors.centerIn: parent; width: 20; height: 20; source: modelData[0]; isMask: true; color: k.renk.yazi } } } } }
}
