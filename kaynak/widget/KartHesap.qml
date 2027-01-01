import QtQuick 2.15
import org.kde.kirigami 2.19 as Kirigami
Item {
    id: k
    property var pano
    property var renk
    property string kimlik
    property var secenekler: []
    readonly property var komut: pano.komut
    implicitHeight: 250
    property string ekran: "0"
    property var sol: null
    property string islem: ""
    property bool yeni: true
    readonly property string nokta: Qt.locale().decimalPoint
    function bicim(x) { if (!isFinite(x)) return renk.c("Bölünemez", "Cannot divide"); return String(parseFloat(x.toPrecision(12))) }
    function bas(t) {
        if (/^[0-9.]$/.test(t)) {
            if (yeni) { ekran = t === "." ? "0." : t; yeni = false } else if (t !== "." || ekran.indexOf(".") < 0) { if (ekran.replace(/\D/g, "").length < 14) ekran = ekran === "0" && t !== "." ? t : ekran + t }
            return
        }
        var x = parseFloat(ekran); if (isNaN(x)) x = 0
        if (t === "C") { ekran = "0"; sol = null; islem = ""; yeni = true }
        else if (t === "sil") { ekran = yeni || ekran.length < 2 || (ekran.length === 2 && ekran[0] === "-") ? "0" : ekran.slice(0, -1) }
        else if (t === "±") { if (x) ekran = ekran[0] === "-" ? ekran.slice(1) : "-" + ekran }
        else if (t === "%") { ekran = bicim(sol !== null && (islem === "+" || islem === "−") ? sol * x / 100 : x / 100); yeni = true }
        else {
            if (islem && !yeni) { x = islem === "+" ? sol + x : islem === "−" ? sol - x : islem === "×" ? sol * x : sol / x; ekran = bicim(x) }
            if (!isFinite(x)) { sol = null; islem = "" } else { sol = x; islem = t === "=" ? "" : t }
            yeni = true
        }
    }
    activeFocusOnTab: true
    Keys.onPressed: function (e) { var t = { "*": "×", "/": "÷", "-": "−", ",": ".", "\r": "=", "\n": "=" }[e.text] || (e.key === Qt.Key_Backspace ? "sil" : e.key === Qt.Key_Delete ? "C" : e.text); if (/^([0-9.+−×÷=%]|sil|C)$/.test(t)) { bas(t); e.accepted = true } }
    MouseArea { width: parent.width; height: 48; onClicked: k.forceActiveFocus() }
    Yazi { x: 4; y: 6; font.pixelSize: 12; color: k.renk.soluk; text: k.islem ? k.bicim(k.sol).replace(".", k.nokta) + " " + k.islem : "" }
    Yazi { anchors.right: parent.right; anchors.rightMargin: 6; width: parent.width - 70; horizontalAlignment: Text.AlignRight; height: 46; font.pixelSize: k.ekran.length > 11 ? 20 : 30; kalin: true; text: k.ekran.replace(".", k.nokta); color: k.renk.yazi }
    Grid { y: 52; columns: 4; spacing: 3
        Repeater { model: ["C", "%", "sil", "÷", "7", "8", "9", "×", "4", "5", "6", "−", "1", "2", "3", "+", "±", "0", ".", "="]
            Tus { width: (k.width - 9) / 4; height: 36; renk: k.renk; ad: modelData === "sil" ? k.renk.c("Sil", "Backspace") : modelData; readonly property bool es: modelData === "="
                color: es ? (uzerinde ? Qt.darker(k.renk.vurgu, 1.1) : k.renk.vurgu) : basildi ? k.renk.basili : uzerinde ? k.renk.kartUst : k.renk.kart; border.width: 1; border.color: k.renk.cizgi; onTikla: { k.forceActiveFocus(); k.bas(modelData) }
                Yazi { anchors.centerIn: parent; font.pixelSize: 15; text: modelData === "sil" ? "" : modelData === "." ? k.nokta : modelData; color: parent.es ? k.renk.vurguYazi : k.renk.yazi }
                Kirigami.Icon { anchors.centerIn: parent; visible: modelData === "sil"; width: 17; height: 17; source: Qt.resolvedUrl("../resimler/geri-sil.svg"); isMask: true; color: k.renk.yazi } } } }
}
