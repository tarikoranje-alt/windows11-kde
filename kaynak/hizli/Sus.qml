import QtQuick 2.15
import org.kde.notificationmanager 1.0 as NM //5
import org.kde.notificationmanager as NM //6

Item {
    NM.Settings { id: ayar }
    readonly property bool acik: { var t = ayar.notificationsInhibitedUntil; return !!t && !isNaN(t.getTime()) && t.getTime() > Date.now() }
    function degistir() {
        var t = new Date()
        if (acik) t.setTime(0); else t.setFullYear(t.getFullYear() + 1)
        ayar.notificationsInhibitedUntil = t
        ayar.save()
    }
}
