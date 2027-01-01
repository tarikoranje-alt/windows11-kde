import QtQuick 2.15
import org.kde.kirigami 2.19 as Kirigami
Item {
    id: k
    property var pano
    property var renk
    property string kimlik
    readonly property var komut: pano.komut
    implicitHeight: s.height
    property var bulunan: null
    property bool degis: false
    property bool ariyor: false
    readonly property var h: pano.hava
    property var secenekler: h.konum ? [{ ad: renk.c("Şehri değiştir", "Change city"), simge: "yeniden", is: function () { degis = true; bulunan = null } }] : []
    Column {
        id: s
        width: parent.width; spacing: 8
        Column {
            width: parent.width; spacing: 6; visible: !k.h.konum || k.degis
            Yazi { width: parent.width; wrapMode: Text.WordWrap; font.pixelSize: 12; color: k.renk.soluk; text: k.renk.c("Şehrini yaz, Enter'a bas. Bilgi open-meteo.com'dan gelir.", "Type your city and press Enter. Data comes from open-meteo.com.") }
            Giris { id: g; width: parent.width; renk: k.renk; ipucu: k.renk.c("Şehir", "City"); onTamam: { if (!metin.trim()) return; k.ariyor = true; k.bulunan = null; k.h.ara(metin.trim(), function (l) { k.ariyor = false; k.bulunan = l; }) } }
            Yazi { visible: k.ariyor || (k.bulunan !== undefined && k.bulunan !== null && k.bulunan.length === 0); font.pixelSize: 12; color: k.renk.soluk; text: k.ariyor ? k.renk.c("Aranıyor…", "Searching…") : k.renk.c("Bulunamadı ya da internete ulaşılamadı", "Not found, or no internet connection") }
            Repeater {
                model: k.bulunan || []
                Tus { width: s.width; height: 34; renk: k.renk; ad: [modelData.name, modelData.admin1, modelData.country].filter(function (x, i, a) { return x && a.indexOf(x) === i }).join(", ")
                    onTikla: { k.pano.ayar.yer = JSON.stringify({ ad: modelData.name, en: modelData.latitude, boy: modelData.longitude }); k.degis = false; k.bulunan = null; g.metin = "" }
                    Yazi { x: 10; width: parent.width - 20; anchors.verticalCenter: parent.verticalCenter; text: parent.ad; color: k.renk.yazi } }
            }
        }
        Item {
            visible: k.h.var_ && !k.degis; width: parent.width; height: 62
            Kirigami.Icon { id: hs; width: 52; height: 52; y: 2; source: k.h.simge }
            Yazi { id: dy; x: 62; y: 4; font.pixelSize: 34; text: k.h.derece; color: k.renk.yazi }
            Column { x: dy.x + dy.implicitWidth + 14; y: 8; width: parent.width - x; spacing: 1
                Yazi { width: parent.width; font.pixelSize: 13; kalin: true; text: k.h.konum ? k.h.konum.ad : ""; color: k.renk.yazi }
                Yazi { width: parent.width; font.pixelSize: 12; text: k.h.durum; color: k.renk.soluk }
                Yazi { width: parent.width; font.pixelSize: 11; color: k.renk.soluk; text: k.h.var_ ? k.renk.c("Nem %", "Humidity ") + Math.round(k.h.veri.current.relative_humidity_2m) + (k.renk.tr ? "" : "%") + " · " + Math.round(k.h.veri.current.wind_speed_10m) + k.renk.c(" km/sa", " km/h") : "" } }
        }
        Row {
            visible: k.h.var_ && !k.degis; width: parent.width
            Repeater { model: k.h.var_ ? k.h.tahminler() : []
                Column { width: s.width / 5; spacing: 3
                    Yazi { width: parent.width; horizontalAlignment: Text.AlignHCenter; font.pixelSize: 11; color: k.renk.soluk; text: Qt.formatTime(new Date(modelData.t * 1000), "hh:mm") }
                    Kirigami.Icon { anchors.horizontalCenter: parent.horizontalCenter; width: 26; height: 26; source: modelData.s }
                    Yazi { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: modelData.d; color: k.renk.yazi } } }
        }
        Yazi { visible: k.h.konum !== null && !k.h.var_ && !k.degis; width: parent.width; wrapMode: Text.WordWrap; color: k.renk.soluk; text: k.h.hata ? k.renk.c("Hava bilgisine şu an ulaşılamıyor. Birazdan yeniden denenecek.", "Weather is not available right now. It will try again shortly.") : k.renk.c("Hava bilgisi alınıyor…", "Loading weather…") }
    }
}
