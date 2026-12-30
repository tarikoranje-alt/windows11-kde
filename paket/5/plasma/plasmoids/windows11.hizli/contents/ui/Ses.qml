import QtQuick 2.15
import org.kde.plasma.private.volume 0.1 as Vol

Item {
    Vol.SinkModel { id: cikislar }
    readonly property var cikis: cikislar.preferredSink
    readonly property bool var_: !!cikis
    readonly property bool sessiz: var_ && cikis.muted
    readonly property real oran: var_ ? cikis.volume / 65536 : 0
    readonly property string ad: var_ ? cikis.description : ""
    function ayarla(o) { if (var_) { cikis.volume = Math.round(o * 65536); cikis.muted = o < 0.005 } }
    function sus() { if (var_) cikis.muted = !cikis.muted }
}
