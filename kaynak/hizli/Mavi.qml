import QtQuick 2.15
import org.kde.bluezqt 1.0 as BluezQt

Item {
    readonly property var yon: BluezQt.Manager
    readonly property bool var_: yon.adapters.length > 0 || yon.bluetoothBlocked
    readonly property bool acik: { if (yon.bluetoothBlocked) return false; for (var i = 0; i < yon.adapters.length; i++) if (yon.adapters[i].powered) return true; return false }
    readonly property string ad: { var l = yon.connectedDevices || []; return l.length === 1 ? l[0].name : l.length > 1 ? String(l.length) : "" }
    function degistir() {
        var ac = !acik
        yon.bluetoothBlocked = !ac
        for (var i = 0; i < yon.adapters.length; i++) yon.adapters[i].powered = ac
    }
}
