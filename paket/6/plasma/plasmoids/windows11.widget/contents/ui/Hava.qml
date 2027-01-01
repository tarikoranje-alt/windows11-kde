import QtQuick 2.15

// Hava bilgisi (open-meteo.com). Şehir seçilmeden internete hiç çıkılmaz.
Item {
    id: h
    property string yer: ""         // {"ad","en","boy"}
    property var renk
    property var veri: null
    property bool hata: false
    readonly property var konum: { try { return yer ? JSON.parse(yer) : null } catch (e) { return null } }
    readonly property bool var_: veri !== null && konum !== null
    readonly property string derece: var_ ? Math.round(veri.current.temperature_2m) + "°" : ""
    readonly property string simge: var_ ? simgesi(veri.current.weather_code, veri.current.is_day) : "weather-clouds"
    readonly property string durum: var_ ? adi(veri.current.weather_code) : ""
    onYerChanged: { veri = null; hata = false; Qt.callLater(yenile) }      // konum bu değişiklikten sonra hesaplanır
    function simgesi(k, gun) {
        var g = gun ? "" : "-night"
        if (k === 0) return "weather-clear" + g
        if (k <= 2) return "weather-few-clouds" + g
        if (k === 3) return "weather-many-clouds"
        if (k <= 48) return "weather-fog"
        if (k <= 57) return "weather-showers-scattered"
        if (k <= 67) return "weather-showers"
        if (k <= 77) return "weather-snow"
        if (k <= 82) return "weather-showers"
        if (k <= 86) return "weather-snow"
        return "weather-storm"
    }
    function adi(k) {
        var c = renk.c
        return k === 0 ? c("Açık", "Clear") : k <= 2 ? c("Az bulutlu", "Partly cloudy") : k === 3 ? c("Bulutlu", "Cloudy") : k <= 48 ? c("Sisli", "Fog") : k <= 57 ? c("Çisenti", "Drizzle") :
            k <= 67 ? c("Yağmurlu", "Rain") : k <= 77 ? c("Karlı", "Snow") : k <= 82 ? c("Sağanak", "Showers") : k <= 86 ? c("Kar sağanağı", "Snow showers") : c("Fırtına", "Storm")
    }
    function al(adres, geri) {
        var x = new XMLHttpRequest()
        x.onreadystatechange = function () { if (x.readyState !== XMLHttpRequest.DONE) return; var v = null; try { if (x.status === 200) v = JSON.parse(x.responseText) } catch (e) {} geri(v) }
        x.open("GET", adres); x.send()
    }
    function yenile() {
        if (!konum) return
        var eski = yer
        al("https://api.open-meteo.com/v1/forecast?latitude=" + konum.en + "&longitude=" + konum.boy + "&current=temperature_2m,relative_humidity_2m,wind_speed_10m,weather_code,is_day&hourly=temperature_2m,weather_code,is_day&forecast_days=2&timezone=auto&timeformat=unixtime",
            function (v) { if (eski !== yer) return; hata = !v || !v.current; if (!hata) veri = v })
    }
    function ara(ad, geri) { al("https://geocoding-api.open-meteo.com/v1/search?count=5&language=" + renk.dil + "&name=" + encodeURIComponent(ad), function (v) { geri(v ? v.results || [] : null) }) }
    function tahminler() {
        if (!var_) return []
        var s = [], simdi = Date.now() / 1000, sa = veri.hourly
        for (var i = 0; i < sa.time.length && s.length < 5; i++) if (sa.time[i] > simdi && (!s.length || sa.time[i] >= s[s.length - 1].t + 10800)) s.push({ t: sa.time[i], d: Math.round(sa.temperature_2m[i]) + "°", s: simgesi(sa.weather_code[i], sa.is_day[i]) })
        return s
    }
    Timer { interval: h.hata ? 120000 : 1800000; running: h.konum !== null; repeat: true; onTriggered: h.yenile() }
}
