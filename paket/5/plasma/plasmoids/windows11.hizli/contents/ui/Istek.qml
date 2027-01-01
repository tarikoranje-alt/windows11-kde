import QtQuick 2.15

// KWin betiği kısayola basılınca parçanın "istek" ayarına "iş:zaman" yazar; burada işe çevrilir
Item {
    property string deger: ""
    property bool hazir: false
    signal geldi(string is)
    Component.onCompleted: hazir = true
    onDegerChanged: {
        if (!hazir || !deger) return
        var i = deger.lastIndexOf(":"), z = parseFloat(deger.slice(i + 1))
        if (i > 0 && Math.abs(Date.now() - z) < 5000) geldi(deger.slice(0, i))      // eskiden kalan istek yapılmaz
    }
}
