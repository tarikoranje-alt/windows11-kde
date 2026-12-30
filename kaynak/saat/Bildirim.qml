import QtQuick 2.15
import org.kde.notificationmanager 1.0 as NM //5
import org.kde.notificationmanager as NM //6

Item {
    property alias model: m
    readonly property int sayi: m.count
    readonly property int okunmamis: m.unreadNotificationsCount
    readonly property bool sessiz: { var t = ayar.notificationsInhibitedUntil; return !!t && !isNaN(t.getTime()) && t.getTime() > Date.now() }
    NM.Settings { id: ayar }
    NM.Notifications {
        id: m
        showExpired: true; showDismissed: true; showJobs: false
        sortMode: NM.Notifications.SortByDate
        groupMode: NM.Notifications.GroupDisabled
        blacklistedDesktopEntries: ayar.historyBlacklistedApplications
        blacklistedNotifyRcNames: ayar.historyBlacklistedServices
    }
    function kapat(i) { m.close(m.index(i, 0)) }
    function ac(i) { m.invokeDefaultAction(m.index(i, 0)) }
    function temizle() { for (var i = m.count - 1; i >= 0; i--) m.close(m.index(i, 0)); m.clear(NM.Notifications.ClearExpired) }
    function okundu() { m.lastRead = undefined }
    function sus() { var t = new Date(); if (sessiz) t.setTime(0); else t.setFullYear(t.getFullYear() + 1); ayar.notificationsInhibitedUntil = t; ayar.save() }
}
