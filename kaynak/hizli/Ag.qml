import QtQuick 2.15
import org.kde.plasma.networkmanagement 0.2 as NM //5
import org.kde.plasma.networkmanagement as NM //6

Item {
    id: a
    NM.EnabledConnections { id: acikOlan }
    NM.AvailableDevices { id: aygit }
    NM.Handler { id: el }
    NM.ConnectionIcon { id: simgeci }
    NM.NetworkModel { id: ham }
    NM.AppletProxyModel { id: suzgec; sourceModel: ham }
    readonly property var liste: suzgec
    readonly property bool kablosuzVar: aygit.wirelessDeviceAvailable
    readonly property bool acik: acikOlan.wirelessEnabled && acikOlan.wirelessHwEnabled
    readonly property bool ucak: NM.Configuration.airplaneModeEnabled
    readonly property string kde: simgeci.connectionIcon || ""
    // KDE'nin simge adından Windows'unkine
    readonly property string simge: {
        if (ucak) return "ucak"
        if (bagliGuc > 0) return guc(bagliGuc)
        if (kde.indexOf("wired") >= 0) return kde.indexOf("activated") >= 0 || kde.indexOf("unavailable") < 0 ? "kablo" : "ag-yok"
        if (kde.indexOf("wireless") < 0) return "ag-yok"
        if (kde.indexOf("unavailable") >= 0 || kde.indexOf("available") >= 0 || kde.indexOf("off") >= 0 || kde.indexOf("disconnected") >= 0) return "ag-yok"
        var m = kde.match(/(\d+)/)
        return guc(m ? parseInt(m[1]) : 100)
    }
    function guc(s) { return s > 75 ? "wifi4" : s > 50 ? "wifi3" : s > 25 ? "wifi2" : "wifi1" }
    property string bagliAd: ""
    property int bagliGuc: 0       // bağlı kablosuz ağın gücü (kabloluysa 0)
    Instantiator {
        model: suzgec
        delegate: QtObject {
            property string ad: model.ItemUniqueName || ""
            property bool bagli: model.ConnectionState === 2
            property int guc: model.Signal || 0
            onGucChanged: a.tazele()
            onBagliChanged: a.tazele()
            onAdChanged: a.tazele()
            Component.onCompleted: a.tazele()
        }
        id: gozcu
        onObjectRemoved: a.tazele()
    }
    function tazele() {
        var b = "", g = 0
        for (var i = 0; i < gozcu.count; i++) { var o = gozcu.objectAt(i); if (o && o.bagli) { b = o.ad; g = o.guc; break } }
        bagliAd = b
        bagliGuc = g
    }
    function wifi(ac) { el.enableWireless(ac) }
    function ucakKipi() { var ac = !NM.Configuration.airplaneModeEnabled; el.enableAirplaneMode(ac); NM.Configuration.airplaneModeEnabled = ac }
    function tara() { el.requestScan() }
    function baglan(yol, aygit_, ozel) { el.activateConnection(yol, aygit_, ozel) }
    function yeniBaglan(aygit_, ozel, sifre) { if (sifre) el.addAndActivateConnection(aygit_, ozel, sifre); else el.addAndActivateConnection(aygit_, ozel) }
    function ayril(yol, aygit_) { el.deactivateConnection(yol, aygit_) }
}
