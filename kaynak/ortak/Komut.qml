import QtQuick 2.15
import org.kde.plasma.core 2.0 as PlasmaCore //5
import org.kde.plasma.plasma5support 2.0 as P5 //6

// Kısa komut çalıştırır: komut.calistir("…", function (cikti) { … })
Item {
    id: k
    property var bekleyen: ({})
    PlasmaCore.DataSource { //5
    P5.DataSource { //6
        id: motor
        engine: "executable"
        onNewData: function (kaynak, veri) {
            var f = k.bekleyen[kaynak]
            delete k.bekleyen[kaynak]
            disconnectSource(kaynak)
            if (f) f(veri["stdout"] || "", veri["exit code"])
        }
    }
    function calistir(komut, geri) {
        if (geri) bekleyen[komut] = geri
        motor.connectSource(komut)
    }
    readonly property string qdbus: "$(command -v qdbus6 || command -v qdbus-qt6 || command -v qdbus-qt5 || command -v qdbus) "
    function kwinKisayol(ad) { calistir(qdbus + "org.kde.kglobalaccel /component/kwin org.kde.kglobalaccel.Component.invokeShortcut '" + ad + "'") }
}
