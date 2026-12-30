import QtQuick 2.15

Text {
    property bool kalin: false
    font.family: "Selawik"
    font.pixelSize: 13
    font.weight: kalin ? Font.DemiBold : Font.Normal
    renderType: Text.NativeRendering
    elide: Text.ElideRight
    textFormat: Text.PlainText
    verticalAlignment: Text.AlignVCenter
}
