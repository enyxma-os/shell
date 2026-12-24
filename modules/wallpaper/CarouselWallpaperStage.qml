import QtQuick
import QtQuick.Layouts
import "../../services"

/**
 * CarouselWallpaperStage — Enyxma OS Yatay Akordeon Karusel Duvar Kağıdı Seçicisi.
 */
Item {
    id: stage

    property var wallpapers: []
    property int selectedIndex: 0
    property string filterText: ""
    property bool onlyFavorites: false
    property bool showPalettes: false

    signal selectIndexRequested(int idx)
    signal applyRequested()
    signal toggleFavoritesRequested()
    signal togglePalettesRequested()
    signal randomRequested()
    signal refocusRequested()

    readonly property int focusedW: 460
    readonly property int focusedH: 259
    readonly property int peekW: 104
    readonly property int stripW: 24
    readonly property int gap: 8
    readonly property int maxVisible: 5

    function stripWidthFor(d) {
        if (d <= 0) return focusedW
        if (d === 1) return peekW
        return stripW
    }

    function xForRel(r) {
        var cx = stage.width / 2
        var fLeft = cx - focusedW / 2
        var fRight = cx + focusedW / 2
        if (r === 0) return fLeft
        if (r < 0) {
            var x = fLeft
            for (var k = -1; k >= r; k--) {
                x -= (gap + stripWidthFor(-k))
            }
            return x
        }
        var xr = fRight + gap
        for (var j = 1; j < r; j++) {
            xr += (stripWidthFor(j) + gap)
        }
        return xr
    }

    // Yüzey Stili Seçici Şeridi (Solid / Glass)
    Row {
        id: themePresetRow
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: headerRow.top
        anchors.bottomMargin: 16
        spacing: 10

        Repeater {
            model: StyleTokens.profiles

            delegate: Rectangle {
                id: profPill
                required property var modelData
                readonly property bool isSelected: StyleTokens.profileId === modelData.id

                height: 28
                width: presetTxt.implicitWidth + 24
                radius: Theme.radiusButton
                color: isSelected
                    ? Theme.accent
                    : (presetMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                border.width: Theme.borderWidth
                border.color: isSelected ? Theme.accent : Theme.borderSubtle

                Text {
                    id: presetTxt
                    anchors.centerIn: parent
                    text: I18n.upper(I18n.isEn ? profPill.modelData.nameEn : profPill.modelData.nameTr)
                    color: profPill.isSelected ? Theme.accentOn : Theme.textPrimary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeSmall
                    font.bold: true
                    font.letterSpacing: 1
                }

                MouseArea {
                    id: presetMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (StyleTokens.profileId !== profPill.modelData.id) {
                            Qt.callLater(function() { WallpaperState.setStyleProfile(profPill.modelData.id) })
                        }
                        stage.refocusRequested()
                    }
                }
            }
        }

        // Favori filtresi
        Rectangle {
            height: 28; width: 32; radius: Theme.radiusButton
            color: stage.onlyFavorites ? Theme.accent : (dynFavMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
            border.width: Theme.borderWidth; border.color: stage.onlyFavorites ? Theme.accent : Theme.borderSubtle
            Text { anchors.centerIn: parent; text: stage.onlyFavorites ? "★" : "☆"; color: stage.onlyFavorites ? Theme.accentOn : Theme.textPrimary; font.pixelSize: Theme.fontSizeNormal }
            MouseArea { id: dynFavMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: stage.toggleFavoritesRequested() }
        }

        // Rastgele
        Rectangle {
            height: 28; width: 32; radius: Theme.radiusButton
            color: dynRndMa.containsMouse ? Theme.surfaceHover : Theme.surface1
            border.width: Theme.borderWidth; border.color: Theme.borderSubtle
            Text { anchors.centerIn: parent; text: "󰒟"; color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeNormal }
            MouseArea { id: dynRndMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: stage.randomRequested() }
        }

        // Paletler
        Rectangle {
            height: 28; width: dynPalTxt.implicitWidth + 20; radius: Theme.radiusButton
            color: stage.showPalettes ? Theme.accent : (dynPalMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
            border.width: Theme.borderWidth; border.color: stage.showPalettes ? Theme.accent : Theme.borderSubtle
            Text { id: dynPalTxt; anchors.centerIn: parent; text: I18n.t("PALETLER", "PALETTES"); color: stage.showPalettes ? Theme.accentOn : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall; font.bold: true }
            MouseArea { id: dynPalMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: stage.togglePalettesRequested() }
        }
    }

    // Birleşik Renk Paletleri Paneli (showPalettes aktifken)
    Rectangle {
        visible: stage.showPalettes
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -20
        width: Math.min(parent.width - 120, 900)
        height: 270
        radius: Theme.radiusPanel
        color: Theme.bgPanel
        border.width: 1
        border.color: Theme.borderSubtle

        GridLayout {
            anchors.fill: parent
            anchors.margins: 16
            columns: 5
            columnSpacing: 10
            rowSpacing: 10

            Repeater {
                model: ColorPalette.curatedPalettes
                delegate: Rectangle {
                    id: carPalTile
                    required property var modelData
                    readonly property bool active: ColorPalette.paletteId === modelData.id
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: Theme.radiusWidget
                    color: Theme.surface1
                    border.width: active ? 2 : 1
                    border.color: active ? Theme.accent : (dpMa.containsMouse ? Theme.borderFocus : Theme.borderSubtle)

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 8
                        spacing: 6

                        RowLayout {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            spacing: 0
                            Repeater {
                                model: carPalTile.modelData.swatches
                                delegate: Rectangle {
                                    required property string modelData
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    color: modelData
                                }
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            text: carPalTile.modelData.id === "auto"
                                ? I18n.t("Duvar Kağıdı", "Wallpaper")
                                : carPalTile.modelData.name
                            color: carPalTile.active ? Theme.accent : Theme.textPrimary
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeXS
                            font.bold: carPalTile.active
                            elide: Text.ElideRight
                        }
                    }

                    MouseArea {
                        id: dpMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            WallpaperState.setPalette(carPalTile.modelData.id)
                            stage.refocusRequested()
                        }
                    }
                }
            }
        }
    }

    // Üst Bilgi Satırı
    Item {
        id: headerRow
        visible: !stage.showPalettes
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: carouselArea.top
        anchors.bottomMargin: 24
        width: stage.focusedW
        height: 20

        Text {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: I18n.t("ENYXMA DUVAR KAĞITLARI", "ENYXMA WALLPAPERS")
            color: Theme.textSecondary
            font.family: Theme.fontDisplay
            font.pixelSize: Theme.fontSizeSmall
            font.letterSpacing: 2
            font.weight: Font.Medium
        }

        Text {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: (stage.selectedIndex + 1) + " / " + stage.wallpapers.length
            color: Theme.textMuted
            font.family: Theme.fontMono
            font.pixelSize: Theme.fontSizeSmall
        }
    }

    // Tanzaku Kartlar Alani
    Item {
        id: carouselArea
        visible: !stage.showPalettes
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -20
        width: parent.width
        height: stage.focusedH

        Repeater {
            model: stage.wallpapers.length

            delegate: Item {
                id: cardItem
                required property int index
                readonly property var entry: stage.wallpapers[index] || null
                readonly property int relIdx: index - stage.selectedIndex
                readonly property bool focused: relIdx === 0
                readonly property bool near: Math.abs(relIdx) <= stage.maxVisible

                width: stage.stripWidthFor(Math.abs(relIdx))
                height: stage.focusedH
                y: 0
                x: stage.xForRel(relIdx)
                z: focused ? 100 : (50 - Math.abs(relIdx))
                visible: near
                opacity: near ? 1.0 : 0.0

                Behavior on x {
                    enabled: !Theme.reduceMotion
                    NumberAnimation { duration: 250; easing.type: Easing.OutCubic }
                }
                Behavior on width {
                    enabled: !Theme.reduceMotion
                    NumberAnimation { duration: 250; easing.type: Easing.OutCubic }
                }
                Behavior on opacity {
                    enabled: !Theme.reduceMotion
                    NumberAnimation { duration: 200 }
                }

                // Dis Kart Cercevesi
                Rectangle {
                    id: cardFrame
                    anchors.fill: parent
                    radius: Theme.radiusWidget
                    color: Theme.bgPanel
                    border.width: cardItem.focused ? 2 : 1
                    border.color: cardItem.focused ? Theme.accent : Theme.borderSubtle

                    Behavior on border.color {
                        enabled: !Theme.reduceMotion
                        ColorAnimation { duration: 180 }
                    }

                    Item {
                        anchors.fill: parent
                        anchors.margins: cardItem.focused ? 2 : 1
                        clip: true

                        Image {
                            id: imgThumb
                            anchors.fill: parent
                            source: cardItem.entry ? cardItem.entry.filePath : ""
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            cache: true
                            smooth: true
                            sourceSize.width: stage.focusedW
                            sourceSize.height: stage.focusedH
                        }

                        // Odak disi kart karartmasi
                        Rectangle {
                            anchors.fill: parent
                            color: Theme.bgDark
                            opacity: cardItem.focused ? 0.0 : (Math.abs(cardItem.relIdx) === 1 ? 0.25 : 0.55)
                            Behavior on opacity {
                                enabled: !Theme.reduceMotion
                                NumberAnimation { duration: 180 }
                            }
                        }
                    }
                }

                // Favori yıldız butonu (odaklı kartta sağ üst)
                Rectangle {
                    visible: cardItem.focused && !!cardItem.entry
                    readonly property bool fav: cardItem.entry ? WallpaperState.isFavorite(cardItem.entry.filePath) : false
                    width: 26
                    height: 26
                    radius: Theme.radiusSmall
                    anchors.top: parent.top
                    anchors.right: parent.right
                    anchors.margins: 10
                    z: 12
                    color: fav ? Theme.accent : Theme.bgDark
                    border.color: fav ? Theme.accent : Theme.borderSubtle
                    border.width: 1

                    Text {
                        anchors.centerIn: parent
                        text: parent.fav ? "★" : "☆"
                        color: parent.fav ? Theme.accentOn : Theme.textPrimary
                        font.pixelSize: Theme.fontSizeNormal
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (cardItem.entry) WallpaperState.toggleFavorite(cardItem.entry.filePath)
                            stage.refocusRequested()
                        }
                    }
                }

                // Aktif Duvar Kagidi Rozeti — Yalnizca tema tokenlari
                Rectangle {
                    visible: cardItem.entry && cardItem.entry.filePath === WallpaperState.currentWallpaper
                    width: 72
                    height: 22
                    radius: 11
                    x: 10
                    y: 10
                    z: 10
                    color: Theme.bgDark
                    border.color: Theme.accent
                    border.width: 1

                    Row {
                        anchors.centerIn: parent
                        spacing: 5

                        Rectangle {
                            width: 6
                            height: 6
                            radius: 3
                            color: Theme.accent
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            text: I18n.t("AKTİF", "ACTIVE")
                            color: Theme.textPrimary
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            font.bold: true
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (cardItem.focused) {
                            stage.applyRequested()
                        } else {
                            stage.selectIndexRequested(cardItem.index)
                        }
                    }
                }
            }
        }
    }

    // Alt Bilgi Bolumu
    Column {
        anchors.top: carouselArea.bottom
        anchors.topMargin: 20
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 12

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 220
            height: 3
            radius: 1.5
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: "transparent" }
                GradientStop { position: 0.5; color: Theme.accent }
                GradientStop { position: 1.0; color: "transparent" }
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: (stage.wallpapers.length > 0 && stage.selectedIndex >= 0 && stage.selectedIndex < stage.wallpapers.length)
                ? stage.wallpapers[stage.selectedIndex].label
                : ""
            color: Theme.textPrimary
            font.family: Theme.fontMono
            font.pixelSize: Theme.fontPx(22)
            font.weight: Font.DemiBold
            horizontalAlignment: Text.AlignHCenter
        }

        Text {
            visible: stage.filterText.length > 0
            anchors.horizontalCenter: parent.horizontalCenter
            text: I18n.t("Filtre: ", "Filter: ") + stage.filterText
            color: Theme.accent
            font.family: Theme.fontMono
            font.pixelSize: Theme.fontSizeNormal
            font.bold: true
            horizontalAlignment: Text.AlignHCenter
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: I18n.t("← →  kaydır   ·   Enter  uygula   ·   F  favori   ·   R  rastgele   ·   P  palet   ·   T  tema   ·   Esc  kapat", "← →  scroll   ·   Enter  apply   ·   F  favorite   ·   R  random   ·   P  palette   ·   T  theme   ·   Esc  close")
            color: Theme.textMuted
            font.family: Theme.fontMono
            font.pixelSize: Theme.fontSizeSmall
            horizontalAlignment: Text.AlignHCenter
        }
    }
}
