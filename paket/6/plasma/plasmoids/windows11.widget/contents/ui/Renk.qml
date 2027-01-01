import QtQuick 2.15
import "Ceviri.js" as Ceviri

// Sistemin renk şemasına göre açık/koyu Windows 11 renkleri
Item {
    visible: false
    // ekranda duran parça doldurur; görünmeyen bir öğe KDE'nin renklerini alamıyor
    property color zemin: "#f3f3f3"
    readonly property bool koyu: (zemin.r * 0.3 + zemin.g * 0.59 + zemin.b * 0.11) < 0.5
    readonly property color yazi: koyu ? "#ffffff" : "#1b1b1b"
    readonly property color soluk: koyu ? "#c5c5c5" : "#5d5d5d"
    readonly property color vurgu: koyu ? "#4cc2ff" : "#005fb8"
    readonly property color vurguYazi: koyu ? "#000000" : "#ffffff"
    readonly property color kart: koyu ? Qt.rgba(1, 1, 1, 0.055) : Qt.rgba(1, 1, 1, 0.75)
    readonly property color kartUst: koyu ? Qt.rgba(1, 1, 1, 0.09) : Qt.rgba(1, 1, 1, 0.45)
    readonly property color cizgi: koyu ? Qt.rgba(1, 1, 1, 0.09) : Qt.rgba(0, 0, 0, 0.08)
    readonly property color uzeri: koyu ? Qt.rgba(1, 1, 1, 0.07) : Qt.rgba(0, 0, 0, 0.045)
    readonly property color basili: koyu ? Qt.rgba(1, 1, 1, 0.04) : Qt.rgba(0, 0, 0, 0.025)
    readonly property color cubukUzeri: koyu ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(1, 1, 1, 0.7)
    readonly property color menu: koyu ? "#2c2c2c" : "#f9f9f9"
    readonly property string font: "Selawik"
    readonly property bool tr: Qt.locale().name.indexOf("tr") === 0
    readonly property string dil: Qt.locale().name.substring(0, 2)
    function c(turkce, ingilizce) { return Ceviri.cevir(dil, turkce, ingilizce) }
}
