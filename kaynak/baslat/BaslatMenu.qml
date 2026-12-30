import QtQuick 2.15
import QtQuick.Layouts 1.15
import org.kde.kirigami 2.19 as Kirigami
import org.kde.plasma.private.kicker 0.1 as Kicker
import org.kde.plasma.private.sessions 2.0 as Sessions
import org.kde.kcoreaddons 1.0 as KCoreAddons //5
import org.kde.coreaddons 1.0 as KCoreAddons //6

Item {
    id: m
    property var renk
    property var komut
    property var uygulama
    property var arayuz     // Kicker modellerinin beklediği nesne (Plasma 6'da öğenin kendisi)
    property bool aramaAcik: false
    property bool tumu: false
    property var tumModel: null
    readonly property bool araniyor: ara.text.length > 0
    signal kapat()

    function hazirla() { ara.text = ""; tumu = false; guc.visible = false; sagMenu.visible = false; ara.forceActiveFocus(); izgara.currentIndex = -1; if (!tumModel) tumBul() }
    function tumBul() {
        for (var i = 0; i < kokModel.count; i++) {
            var x = kokModel.modelForRow(i)
            if (x && x.description === "KICKER_ALL_MODEL") { tumModel = x; return }
        }
    }
    function calistir(model, i) { model.trigger(i, "", null); kapat() }

    Kicker.RootModel {
        id: kokModel
        autoPopulate: false
        appletInterface: m.arayuz
        flat: true; sorted: true; showSeparators: true; showTopLevelItems: true
        showAllApps: true; showAllAppsCategorized: false
        showRecentApps: false; showRecentDocs: false; showPowerSession: false
        showFavoritesPlaceholder: true
        Component.onCompleted: {
            favoritesModel.initForClient("windows11.baslat.favorites.instance-" + m.uygulama.id)
            if (!m.uygulama.configuration.tasindi) {
                if (favoritesModel.count < 1) favoritesModel.portOldFavorites(m.uygulama.configuration.ilkler)
                // sabitlenmiş uygulama azsa Windows'taki gibi tamamla (kurulu olmayanları KDE kendisi atlar)
                var l = m.uygulama.configuration.ilkler
                for (var i = 0; i < l.length && favoritesModel.count < 12; i++) if (!favoritesModel.isFavorite("applications:" + l[i]) && !favoritesModel.isFavorite(l[i])) favoritesModel.addFavorite(l[i])
                m.uygulama.configuration.tasindi = true
            }
            refresh()
        }
        onRefreshed: m.tumBul()
        onCountChanged: m.tumBul()
    }
    Kicker.RunnerModel {
        id: bulucu
        appletInterface: m.arayuz
        mergeResults: true
        favoritesModel: kokModel.favoritesModel
        query: ara.text
    }
    Kicker.RecentUsageModel { id: sonlar; favoritesModel: kokModel.favoritesModel }
    Sessions.SessionManagement { id: oturum }
    KCoreAddons.KUser { id: kisi }

    readonly property var sonucModel: araniyor && bulucu.count > 0 ? bulucu.modelForRow(0) : null

    // ——— arama kutusu ———
    Rectangle {
        id: araKutu
        x: 24; y: 22; width: parent.width - 48; height: 36; radius: 18
        color: m.renk.koyu ? Qt.rgba(0, 0, 0, 0.18) : "#ffffff"
        border.width: 1; border.color: m.renk.cizgi
        Rectangle { visible: ara.activeFocus && (m.aramaAcik || m.araniyor); anchors.fill: parent; radius: 18; color: "transparent"; border.width: 2; border.color: m.renk.vurgu }
        Kirigami.Icon { x: 13; anchors.verticalCenter: parent.verticalCenter; width: 16; height: 16; source: Qt.resolvedUrl("../resimler/ara.svg"); isMask: true; color: m.renk.yazi }
        Yazi { x: 40; anchors.verticalCenter: parent.verticalCenter; visible: !ara.text; text: m.renk.c("Uygulama, ayar ve belge arayın", "Search for apps, settings and documents"); color: m.renk.soluk }
        TextInput {
            id: ara
            x: 40; width: parent.width - 60; anchors.verticalCenter: parent.verticalCenter
            clip: true; focus: true; selectByMouse: true
            color: m.renk.yazi; selectionColor: m.renk.vurgu; selectedTextColor: m.renk.vurguYazi
            font.family: m.renk.font; font.pixelSize: 14
            onTextChanged: sonucListe.currentIndex = 0
            Keys.onPressed: function (e) {
                e.accepted = true
                if (e.key === Qt.Key_Escape) { if (guc.visible || sagMenu.visible) { guc.visible = false; sagMenu.visible = false } else if (m.araniyor) ara.text = ""; else if (m.tumu) m.tumu = false; else m.kapat() }
                else if (m.araniyor && e.key === Qt.Key_Down) sonucListe.incrementCurrentIndex()
                else if (m.araniyor && e.key === Qt.Key_Up) sonucListe.decrementCurrentIndex()
                else if (!m.araniyor && !m.tumu && e.key === Qt.Key_Down) izgara.currentIndex < 0 ? izgara.currentIndex = 0 : izgara.moveCurrentIndexDown()
                else if (!m.araniyor && !m.tumu && e.key === Qt.Key_Up) izgara.moveCurrentIndexUp()
                else if (!m.araniyor && !m.tumu && e.key === Qt.Key_Right && izgara.currentIndex >= 0) izgara.moveCurrentIndexRight()
                else if (!m.araniyor && !m.tumu && e.key === Qt.Key_Left && izgara.currentIndex >= 0) izgara.moveCurrentIndexLeft()
                else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) {
                    if (m.araniyor && m.sonucModel) m.calistir(m.sonucModel, Math.max(0, sonucListe.currentIndex))
                    else if (!m.araniyor && izgara.currentIndex >= 0) m.calistir(kokModel.favoritesModel, izgara.currentIndex)
                } else e.accepted = false
            }
        }
    }

    // ——— ana sayfa ———
    Item {
        id: ana
        visible: !m.araniyor && !m.tumu
        x: 0; y: 74; width: parent.width; height: alt.y - y
        Yazi { x: 40; y: 6; kalin: true; font.pixelSize: 14; text: m.renk.c("Sabitlenmiş", "Pinned"); color: m.renk.yazi }
        Tus {
            anchors.right: parent.right; anchors.rightMargin: 40; y: 2; width: tumYazi.implicitWidth + 34; height: 26
            renk: m.renk; ad: tumYazi.text; color: uzerinde ? m.renk.uzeri : m.renk.kart; border.width: 1; border.color: m.renk.cizgi
            onTikla: m.tumu = true
            Yazi { id: tumYazi; x: 10; anchors.verticalCenter: parent.verticalCenter; font.pixelSize: 12; text: m.renk.c("Tümü", "All"); color: m.renk.yazi }
            Kirigami.Icon { anchors.right: parent.right; anchors.rightMargin: 8; anchors.verticalCenter: parent.verticalCenter; width: 10; height: 10; source: Qt.resolvedUrl("../resimler/ok-sag.svg"); isMask: true; color: m.renk.yazi }
        }
        GridView {
            id: izgara
            x: 24; y: 40; width: 600; height: 84 * 3
            clip: true; cellWidth: 100; cellHeight: 84
            boundsBehavior: Flickable.StopAtBounds
            snapMode: GridView.SnapToRow
            model: kokModel.favoritesModel
            currentIndex: -1
            delegate: Tus {
                width: 96; height: 82
                renk: m.renk; ad: model.display || ""
                secili: GridView.isCurrentItem
                onTikla: m.calistir(kokModel.favoritesModel, index)
                onSagTikla: function (x, y) { sagMenu.ac(kokModel.favoritesModel, index, model, mapToItem(m, x, y)) }
                Kirigami.Icon { anchors.horizontalCenter: parent.horizontalCenter; y: 12; width: 32; height: 32; source: model.decoration; scale: parent.basildi ? 0.88 : 1; Behavior on scale { NumberAnimation { duration: 100 } } }
                Yazi { x: 3; y: 50; width: 90; height: 26; text: parent.ad; font.pixelSize: 12; color: m.renk.yazi; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignTop }
            }
        }
        Yazi { x: 40; y: 308; kalin: true; font.pixelSize: 14; text: m.renk.c("Önerilen", "Recommended"); color: m.renk.yazi }
        Yazi { x: 40; y: 344; width: 560; visible: sonlar.count === 0; color: m.renk.soluk; wrapMode: Text.WordWrap
            text: m.renk.c("Kullandıkça son açtıklarınız ve yeni uygulamalarınız burada görünür.", "The more you use your device, the more your recent files and apps will show here.") }
        GridView {
            id: onerilen
            x: 24; y: 338; width: 600; height: Math.max(0, Math.floor((ana.height - y - 6) / 56) * 56)
            clip: true; interactive: false; cellWidth: 300; cellHeight: 56
            model: sonlar
            delegate: Tus {
                width: 296; height: 54
                visible: !!ad
                renk: m.renk; ad: model.display || ""
                onTikla: m.calistir(sonlar, index)
                onSagTikla: function (x, y) { sagMenu.ac(sonlar, index, model, mapToItem(m, x, y)) }
                Kirigami.Icon { x: 14; anchors.verticalCenter: parent.verticalCenter; width: 32; height: 32; source: model.decoration || "" }
                Yazi { x: 58; y: 9; width: 228; text: parent.ad; color: m.renk.yazi }
                Yazi { x: 58; y: 28; width: 228; font.pixelSize: 12; color: m.renk.soluk; text: model.description || m.renk.c("Son kullanılan", "Recently used") }
            }
        }
    }

    // ——— tüm uygulamalar ———
    Item {
        visible: !m.araniyor && m.tumu
        x: 0; y: 74; width: parent.width; height: alt.y - y
        Yazi { x: 40; y: 6; kalin: true; font.pixelSize: 14; text: m.renk.c("Tüm uygulamalar", "All apps"); color: m.renk.yazi }
        Tus {
            anchors.right: parent.right; anchors.rightMargin: 40; y: 2; width: geriYazi.implicitWidth + 34; height: 26
            renk: m.renk; ad: geriYazi.text; color: uzerinde ? m.renk.uzeri : m.renk.kart; border.width: 1; border.color: m.renk.cizgi
            onTikla: m.tumu = false
            Kirigami.Icon { x: 8; anchors.verticalCenter: parent.verticalCenter; width: 10; height: 10; rotation: 180; source: Qt.resolvedUrl("../resimler/ok-sag.svg"); isMask: true; color: m.renk.yazi }
            Yazi { id: geriYazi; x: 24; anchors.verticalCenter: parent.verticalCenter; font.pixelSize: 12; text: m.renk.c("Geri", "Back"); color: m.renk.yazi }
        }
        ListView {
            id: tumListe
            x: 24; y: 40; width: 600; height: parent.height - 44
            clip: true; model: m.tumModel
            boundsBehavior: Flickable.StopAtBounds
            section.property: "group"
            section.criteria: ViewSection.FirstCharacter
            section.delegate: Yazi { x: 16; height: 38; kalin: true; text: section; color: m.renk.yazi }
            delegate: Tus {
                width: 592; height: 42
                renk: m.renk; ad: model.display || ""
                onTikla: m.calistir(m.tumModel, index)
                onSagTikla: function (x, y) { sagMenu.ac(m.tumModel, index, model, mapToItem(m, x, y)) }
                Kirigami.Icon { x: 14; anchors.verticalCenter: parent.verticalCenter; width: 24; height: 24; source: model.decoration || "" }
                Yazi { x: 52; width: 520; anchors.verticalCenter: parent.verticalCenter; text: parent.ad; color: m.renk.yazi }
            }
            Rectangle { anchors.right: parent.right; width: 3; radius: 1.5; color: m.renk.soluk; opacity: 0.6; visible: tumListe.contentHeight > tumListe.height
                height: Math.max(30, tumListe.height * tumListe.visibleArea.heightRatio); y: tumListe.visibleArea.yPosition * tumListe.height }
        }
    }

    // ——— arama sonuçları ———
    Item {
        visible: m.araniyor
        x: 0; y: 74; width: parent.width; height: alt.y - y
        Yazi { x: 40; y: 6; kalin: true; font.pixelSize: 14; text: m.renk.c("En iyi eşleşme", "Best match"); color: m.renk.yazi; visible: sonucListe.count > 0 }
        Yazi { anchors.horizontalCenter: parent.horizontalCenter; y: 150; visible: sonucListe.count === 0 && !bekle.running; color: m.renk.soluk; font.pixelSize: 14
            text: m.renk.c("Sonuç bulunamadı", "No results found"); Timer { id: bekle; interval: 900; running: false } Connections { target: ara; function onTextChanged() { bekle.restart() } } }
        ListView {
            id: sonucListe
            x: 24; y: 36; width: 330; height: parent.height - 40
            clip: true; model: m.sonucModel; currentIndex: 0; spacing: 2
            boundsBehavior: Flickable.StopAtBounds
            delegate: Tus {
                property string aciklama: model.description || ""
                property var simge: model.decoration
                width: 326; height: index === 0 ? 68 : 42
                renk: m.renk; ad: model.display || ""; secili: ListView.isCurrentItem
                onTikla: m.calistir(m.sonucModel, index)
                onSagTikla: function (x, y) { sonucListe.currentIndex = index; sagMenu.ac(m.sonucModel, index, model, mapToItem(m, x, y)) }
                Rectangle { visible: parent.secili; x: 0; anchors.verticalCenter: parent.verticalCenter; width: 3; height: 18; radius: 1.5; color: m.renk.vurgu }
                Kirigami.Icon { x: 14; anchors.verticalCenter: parent.verticalCenter; width: index === 0 ? 40 : 22; height: width; source: model.decoration || "" }
                Yazi { x: index === 0 ? 68 : 50; y: index === 0 ? 15 : 0; height: index === 0 ? 18 : 42; width: 326 - x - 10; text: parent.ad; kalin: index === 0; font.pixelSize: index === 0 ? 14 : 13; color: m.renk.yazi }
                Yazi { visible: index === 0; x: 68; y: 36; width: 248; font.pixelSize: 12; text: parent.aciklama || m.renk.c("Uygulama", "App"); color: m.renk.soluk }
            }
        }
        Rectangle {
            visible: sonucListe.currentItem !== null && sonucListe.count > 0
            x: 366; y: 36; width: 258; height: 246; radius: 7
            color: m.renk.kart; border.width: 1; border.color: m.renk.cizgi
            Kirigami.Icon { anchors.horizontalCenter: parent.horizontalCenter; y: 26; width: 64; height: 64; source: sonucListe.currentItem ? sonucListe.currentItem.simge : "" }
            Yazi { x: 12; y: 100; width: 234; horizontalAlignment: Text.AlignHCenter; font.pixelSize: 17; kalin: true; text: sonucListe.currentItem ? sonucListe.currentItem.ad : ""; color: m.renk.yazi }
            Yazi { x: 12; y: 126; width: 234; height: 34; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignTop; wrapMode: Text.WordWrap; maximumLineCount: 2; font.pixelSize: 12; text: sonucListe.currentItem ? sonucListe.currentItem.aciklama : ""; color: m.renk.soluk }
            Rectangle { x: 14; y: 172; width: 230; height: 1; color: m.renk.cizgi }
            Tus { x: 8; y: 184; width: 242; height: 40; renk: m.renk; ad: m.renk.c("Aç", "Open"); onTikla: m.calistir(m.sonucModel, sonucListe.currentIndex)
                Kirigami.Icon { x: 14; anchors.verticalCenter: parent.verticalCenter; width: 16; height: 16; source: Qt.resolvedUrl("../resimler/ac.svg"); isMask: true; color: m.renk.yazi }
                Yazi { x: 44; anchors.verticalCenter: parent.verticalCenter; text: parent.ad; color: m.renk.yazi } }
        }
    }

    // ——— alt şerit: hesap ve güç ———
    Item {
        id: alt
        width: parent.width; height: 58; y: parent.height - height
        Rectangle { x: -8; width: parent.width + 16; height: 1; color: m.renk.cizgi }
        Tus {
            x: 44; y: 9; height: 42; width: Math.min(300, kisiAdi.implicitWidth + 62)
            renk: m.renk; ad: kisiAdi.text
            onTikla: { m.komut.calistir("systemsettings kcm_users || systemsettings5 kcm_users"); m.kapat() }
            Rectangle { x: 8; anchors.verticalCenter: parent.verticalCenter; width: 32; height: 32; radius: 16; color: m.renk.koyu ? "#4a4a4a" : "#d8dde3"
                Kirigami.Icon { anchors.centerIn: parent; width: 18; height: 18; source: Qt.resolvedUrl("../resimler/kisi.svg"); isMask: true; color: m.renk.koyu ? "#ffffff" : "#5a6470" } }
            Yazi { id: kisiAdi; x: 50; anchors.verticalCenter: parent.verticalCenter; text: kisi.fullName || kisi.loginName; color: m.renk.yazi }
        }
        Tus {
            id: gucDugme
            anchors.right: parent.right; anchors.rightMargin: 44; y: 9; width: 42; height: 42
            renk: m.renk; ad: m.renk.c("Güç", "Power"); onTikla: guc.visible = !guc.visible
            Kirigami.Icon { anchors.centerIn: parent; width: 18; height: 18; source: Qt.resolvedUrl("../resimler/guc.svg"); isMask: true; color: m.renk.yazi }
        }
    }

    MouseArea { anchors.fill: parent; visible: guc.visible || sagMenu.visible; acceptedButtons: Qt.AllButtons; onPressed: { guc.visible = false; sagMenu.visible = false } }

    AcilirMenu {
        id: guc
        renk: m.renk
        x: m.width - width - 36; y: alt.y - height + 2
        ogeler: [
            { ad: m.renk.c("Kilitle", "Lock"), simge: "kilit", acik: oturum.canLock, is: function () { oturum.lock() } },
            { ad: m.renk.c("Uyku", "Sleep"), simge: "uyku", acik: oturum.canSuspend, is: function () { oturum.suspend() } },
            { ad: m.renk.c("Kapat", "Shut down"), simge: "guc", acik: oturum.canShutdown, is: function () { oturum.requestShutdown() } },
            { ad: m.renk.c("Yeniden başlat", "Restart"), simge: "yeniden", acik: oturum.canReboot, is: function () { oturum.requestReboot() } },
            { ad: m.renk.c("Oturumu kapat", "Sign out"), simge: "cikis", acik: oturum.canLogout, is: function () { oturum.requestLogout() } }
        ]
        onSecildi: m.kapat()
    }
    AcilirMenu {
        id: sagMenu
        renk: m.renk
        function ac(model, i, veri, nokta) {
            var fav = kokModel.favoritesModel, kimlik = veri.favoriteId || "", l = []
            l.push({ ad: m.renk.c("Aç", "Open"), simge: "ac", acik: true, is: function () { m.calistir(model, i) } })
            if (kimlik) {
                var var_ = fav.isFavorite(kimlik)
                l.push({ ad: var_ ? m.renk.c("Başlangıç'tan kaldır", "Unpin from Start") : m.renk.c("Başlangıç'a sabitle", "Pin to Start"), simge: "igne", acik: true, kal: true,
                    is: function () { var_ ? fav.removeFavorite(kimlik) : fav.addFavorite(kimlik) } })
            }
            // KDE'nin o uygulama için sunduğu işler (görev çubuğuna ve masaüstüne ekleme, kaldırma)
            var adlar = { addToTaskManager: [m.renk.c("Görev çubuğuna sabitle", "Pin to taskbar"), "igne"], addToDesktop: [m.renk.c("Masaüstüne ekle", "Add to desktop"), "kablo"], manageApplication: [m.renk.c("Kaldır ya da yönet", "Uninstall or manage"), "cop"] }
            var isler = veri.actionList || []
            for (var k = 0; k < isler.length; k++) (function (o) {
                if (o && adlar[o.actionId]) l.push({ ad: adlar[o.actionId][0], simge: adlar[o.actionId][1], acik: true, is: function () { model.trigger(i, o.actionId, o.actionArgument === undefined ? null : o.actionArgument) } })
            })(isler[k])
            ogeler = l
            x = Math.min(nokta.x, m.width - width - 4)
            y = Math.min(nokta.y, m.height - height - 4)
            visible = true
        }
    }
}
