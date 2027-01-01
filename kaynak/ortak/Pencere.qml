import QtQuick 2.15
import org.kde.plasma.core 2.0 as PlasmaCore //5
import org.kde.plasma.core as PlasmaCore //6

// Görev çubuğunun üstünde, ortada ya da sağda açılan Windows 11 penceresi
PlasmaCore.Dialog {
    id: p
    property rect ekran
    property int cubuk: 48
    property bool sagda: false
    property bool solda: false
    property real bagliX: -1      // >= 0: pencerenin sol kenarı ekranın bu noktasında
    property int gen: 600
    property int yuk: 600
    property alias icerik: kap.data
    property double kapandi: 0
    signal acildi()
    location: PlasmaCore.Types.Floating
    type: PlasmaCore.Dialog.PopupMenu
    flags: Qt.WindowStaysOnTopHint
    hideOnWindowDeactivate: true
    readonly property int bosY: 12
    // pencere açılırken istenen boy değişikliği kaybolabiliyor (Plasma 6.3): açılış bitince uygulanır
    property int boy: 600
    property Timer boyT: Timer { interval: 350; onTriggered: p.boy = p.yuk }
    onYukChanged: if (!visible || !boyT.running) boy = yuk
    Component.onCompleted: boy = yuk
    mainItem: Item {
        width: p.gen
        height: Math.min(p.boy, p.ekran.height - p.cubuk - 3 * p.bosY)
        Item {
            id: kap
            width: parent.width; height: parent.height
            opacity: 0
        }
    }
    function yerles() {
        var g = mainItem.width + margins.left + margins.right, y = mainItem.height + margins.top + margins.bottom
        x = bagliX >= 0 ? ekran.x + Math.min(bagliX, ekran.width - g - bosY) : solda ? ekran.x + bosY : sagda ? ekran.x + ekran.width - g - bosY : ekran.x + Math.round((ekran.width - g) / 2)
        this.y = ekran.y + ekran.height - cubuk - y - bosY
    }
    onWidthChanged: yerles()
    onCubukChanged: yerles()
    onEkranChanged: yerles()
    onHeightChanged: yerles()
    onVisibleChanged: {
        // kapanırken içeriğe dokunulmaz: 5.27'de gizlenen pencereye çizim yapmak kabuğu çökertebiliyor
        if (visible) { boy = yuk; boyT.restart(); kap.opacity = 0; yerles(); gel.restart(); requestActivate(); acildi() }
        else { kapandi = Date.now(); gel.stop() }
    }
    property Timer sonra: Timer { interval: 130; onTriggered: p.visible = false } //5
    function kapat() { gel.stop(); sonra.restart() } // düğmelerin renk geçişi bitsin //5
    function kapat() { visible = false } //6
    // Düğmeye ikinci basış: pencere odak kaybından kapanmışsa yeniden açma
    function degistir() { if (visible) kapat(); else if (Date.now() - kapandi > 250) { yerles(); visible = true } }
    property ParallelAnimation gelis: ParallelAnimation {
        id: gel
        NumberAnimation { target: kap; property: "opacity"; from: 0; to: 1; duration: 140 }
        NumberAnimation { target: kap; property: "y"; from: 46; to: 0; duration: 260; easing.type: Easing.OutQuint }
    }
}
