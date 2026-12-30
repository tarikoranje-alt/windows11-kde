import QtQuick 2.15

Rectangle {
    id: kok
    color: "#000000"
    property int stage

    onStageChanged: if (stage === 2) giris.start(); else if (stage === 5) cikis.start()

    Item {
        id: orta
        anchors.fill: parent
        opacity: 0
        Image {
            id: amblem
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -parent.height * 0.08
            width: Math.round(parent.height * 0.13); height: width
            sourceSize.width: 512; sourceSize.height: 512
            source: "images/basla.svg"
        }
        Item {
            id: halka
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height * 0.74
            width: Math.round(parent.height * 0.045); height: width
            property real t: 0
            NumberAnimation on t { from: 0; to: 1; duration: 4200; loops: Animation.Infinite }
            Repeater {
                model: 6
                Item {
                    anchors.fill: parent
                    property real f: Math.max(0, Math.min(1, (halka.t * 2 % 1) * 1.45 - index * 0.055))
                    // başta ve sonda hızlı, ortada yavaş dönen noktalar
                    rotation: 360 * (f + 0.13 * Math.sin(2 * Math.PI * f)) + 215
                    opacity: f <= 0 || f >= 1 ? 0 : 1
                    Rectangle { width: Math.max(3, halka.width * 0.09); height: width; radius: width / 2; color: "white"; anchors.horizontalCenter: parent.horizontalCenter; antialiasing: true }
                }
            }
        }
    }
    NumberAnimation { id: giris; target: orta; property: "opacity"; from: 0; to: 1; duration: 500 }
    NumberAnimation { id: cikis; target: orta; property: "opacity"; from: 1; to: 0; duration: 300 }
}
