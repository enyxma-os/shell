import Quickshell
import QtQuick
import QtQuick.Layouts
import "../../services"

/**
 * CenterQuickShelf — Solid ve Glass profilleri icin tek ortak merkez hizli arac rafi.
 *
 * - Normalde kapali durur (Awake/Focus aktifse tek kompakt gostergesi sabit kalir).
 * - Fare saat veya raf uzerine geldiginde Uyanik Tut, Kayit, Ekran Alintisi,
 *   Odak/Hatirlatici, Duvar Kagidi ve Galeri araclarini yumusakca acar.
 */
Item {
    id: root

    property bool clockHovered: false

    property bool keepOpen: false
    readonly property bool anyHover: root.clockHovered || awakeBtn.hovered || recBtn.hovered || shotBtn.hovered || focusBtn.hovered || wpBtn.hovered || galBtn.hovered
    readonly property bool isExpanded: SettingsState.centerQuickShelf && (
        anyHover || keepOpen || WallpaperState.pickerVisible || MediaBrowserState.isOpen
    )
    readonly property bool showPinnedBadges: !isExpanded && (SettingsState.keepAwake || FocusState.running)
    readonly property string hoveredLabel: awakeBtn.hovered ? I18n.t("UYANIK TUT", "AWAKE")
        : recBtn.hovered ? I18n.t("EKRAN KAYDI", "RECORD")
        : shotBtn.hovered ? I18n.t("EKRAN ALINTISI", "SCREENSHOT")
        : focusBtn.hovered ? (FocusState.running ? (I18n.t("ODAK ", "FOCUS ") + FocusState.displayText) : I18n.t("ODAK SAYACI", "FOCUS"))
        : wpBtn.hovered ? I18n.t("DUVAR KAĞIDI", "WALLPAPER")
        : galBtn.hovered ? I18n.t("GALERİ", "GALLERY")
        : ""

    onAnyHoverChanged: {
        if (anyHover) {
            hideTimer.stop()
            keepOpen = true
        } else {
            hideTimer.restart()
        }
    }

    Timer {
        id: hideTimer
        interval: 260
        repeat: false
        onTriggered: root.keepOpen = false
    }

    implicitHeight: StyleTokens.isSolid ? (Theme.barHeight - 1) : 24
    width: isExpanded ? shelfBox.implicitWidth : (showPinnedBadges ? pinnedRow.implicitWidth : 0)
    visible: (SettingsState.centerQuickShelf && (width > 1 || isExpanded)) || showPinnedBadges
    clip: true

    Behavior on width {
        enabled: !Theme.reduceMotion
        NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
    }

    component ShelfBtn: Rectangle {
        id: btn
        property string icon: ""
        property bool active: false
        property bool danger: false
        readonly property bool hovered: ma.containsMouse
        signal clicked()
        signal rightClicked()

        Layout.fillHeight: StyleTokens.isSolid
        implicitWidth: StyleTokens.isSolid ? 30 : 24
        implicitHeight: StyleTokens.isSolid ? (Theme.barHeight - 1) : 22
        radius: StyleTokens.isSolid ? 0 : 11
        color: btn.active
            ? Theme.surfaceActive
            : (btn.hovered ? Theme.surfaceHover : "transparent")

        Rectangle {
            visible: StyleTokens.isSolid && btn.active
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: 2
            color: btn.danger ? Theme.danger : Theme.accent
        }

        Text {
            anchors.centerIn: parent
            text: btn.icon
            color: btn.active
                ? (btn.danger ? Theme.danger : Theme.accent)
                : (btn.hovered ? Theme.textPrimary : Theme.textSecondary)
            font.family: Theme.fontMono
            font.pixelSize: StyleTokens.isSolid ? Theme.fontSizeNormal : Theme.fontSizeSmall
        }

        MouseArea {
            id: ma
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: (mouse) => {
                if (mouse.button === Qt.RightButton) btn.rightClicked()
                else btn.clicked()
            }
        }
    }

    // Awake veya Odak aktifken raf kapali olsa bile saat yaninda sabit kalan kompakt rozetler
    RowLayout {
        id: pinnedRow
        visible: root.showPinnedBadges
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        height: parent.height
        spacing: StyleTokens.isSolid ? 0 : 4

        Rectangle {
            visible: FocusState.running
            Layout.fillHeight: StyleTokens.isSolid
            implicitWidth: focusPinTxt.implicitWidth + (StyleTokens.isSolid ? 12 : 14)
            implicitHeight: StyleTokens.isSolid ? parent.height : 24
            radius: StyleTokens.isSolid ? 0 : 12
            color: StyleTokens.isSolid ? Theme.surfaceActive : Theme.surface1
            border.width: StyleTokens.isSolid ? 0 : 1
            border.color: Theme.accent

            Rectangle {
                visible: StyleTokens.isSolid
                anchors { left: parent.left; top: parent.top; bottom: parent.bottom }
                width: 1
                color: Theme.borderSubtle
            }

            Rectangle {
                visible: StyleTokens.isSolid
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                height: 2
                color: Theme.accent
            }

            Text {
                id: focusPinTxt
                anchors.centerIn: parent
                text: "󰔟 " + FocusState.displayText
                color: Theme.accent
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeXS
                font.bold: true
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: FocusState.toggle()
            }
        }

        Rectangle {
            visible: SettingsState.keepAwake
            Layout.fillHeight: StyleTokens.isSolid
            implicitWidth: StyleTokens.isSolid ? 30 : 24
            implicitHeight: StyleTokens.isSolid ? parent.height : 24
            radius: StyleTokens.isSolid ? 0 : 12
            color: StyleTokens.isSolid ? Theme.surfaceActive : Theme.surface1
            border.width: StyleTokens.isSolid ? 0 : 1
            border.color: Theme.accent

            Rectangle {
                visible: StyleTokens.isSolid
                anchors { left: parent.left; top: parent.top; bottom: parent.bottom }
                width: 1
                color: Theme.borderSubtle
            }

            Rectangle {
                visible: StyleTokens.isSolid
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                height: 2
                color: Theme.accent
            }

            Text {
                anchors.centerIn: parent
                text: "󰅶"
                color: Theme.accent
                font.family: Theme.fontMono
                font.pixelSize: StyleTokens.isSolid ? Theme.fontSizeNormal : Theme.fontSizeSmall
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: SettingsState.toggleKeepAwake()
            }
        }
    }

    // Hover ile acilan ortak arac kutusu
    Rectangle {
        id: shelfBox
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        implicitWidth: shelfRow.implicitWidth + (StyleTokens.isSolid ? 0 : 8)
        implicitHeight: StyleTokens.isSolid ? parent.height : 24
        radius: StyleTokens.isSolid ? 0 : 12
        color: StyleTokens.isSolid ? Theme.bgDark : Theme.surface1
        border.width: StyleTokens.isSolid ? 0 : Theme.borderWidth
        border.color: Theme.borderSubtle
        opacity: root.isExpanded ? 1.0 : 0.0
        visible: opacity > 0.01

        Behavior on opacity {
            enabled: !Theme.reduceMotion
            NumberAnimation { duration: 150 }
        }

        RowLayout {
            id: shelfRow
            anchors.centerIn: parent
            height: parent.height
            spacing: StyleTokens.isSolid ? 0 : 2

            Rectangle {
                visible: StyleTokens.isSolid
                Layout.fillHeight: true
                Layout.preferredWidth: 1
                color: Theme.borderSubtle
            }

            // Canli ipucu etiketi (hangi ikonun uzerindeysen adini gosterir)
            Text {
                visible: root.hoveredLabel.length > 0
                text: root.hoveredLabel
                color: Theme.accent
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeXS
                font.bold: true
                Layout.leftMargin: StyleTokens.isSolid ? 8 : 6
                Layout.rightMargin: StyleTokens.isSolid ? 8 : 4
                Layout.alignment: Qt.AlignVCenter
            }

            Rectangle {
                visible: StyleTokens.isSolid && root.hoveredLabel.length > 0
                Layout.fillHeight: true
                Layout.preferredWidth: 1
                color: Theme.borderSubtle
            }

            // 1. Uyanik Tut (Awake / hypridle duraklat)
            ShelfBtn {
                id: awakeBtn
                icon: "󰅶"
                active: SettingsState.keepAwake
                onClicked: SettingsState.toggleKeepAwake()
            }

            Rectangle {
                visible: StyleTokens.isSolid
                Layout.fillHeight: true
                Layout.preferredWidth: 1
                color: Theme.borderSubtle
            }

            // 2. Ekran Kaydi (ENYXMA // RECORD)
            ShelfBtn {
                id: recBtn
                icon: "󰑋"
                onClicked: Quickshell.execDetached(["enyxma-record", "panel", "toggle"])
            }

            Rectangle {
                visible: StyleTokens.isSolid
                Layout.fillHeight: true
                Layout.preferredWidth: 1
                color: Theme.borderSubtle
            }

            // 3. Ekran Alintisi (enyxma-shot)
            ShelfBtn {
                id: shotBtn
                icon: "󰄀"
                onClicked: Quickshell.execDetached(["env", "-u", "QS_CONFIG_PATH", "enyxma-shot"])
            }

            Rectangle {
                visible: StyleTokens.isSolid
                Layout.fillHeight: true
                Layout.preferredWidth: 1
                color: Theme.borderSubtle
            }

            // 4. Odak / Hatirlatici
            ShelfBtn {
                id: focusBtn
                icon: "󰔟"
                active: FocusState.running
                onClicked: FocusState.toggle()
                onRightClicked: FocusState.cycleMode()
            }

            Rectangle {
                visible: StyleTokens.isSolid
                Layout.fillHeight: true
                Layout.preferredWidth: 1
                color: Theme.borderSubtle
            }

            // 5. Duvar Kagidi / Tema
            ShelfBtn {
                id: wpBtn
                icon: "󰏘"
                active: WallpaperState.pickerVisible
                onClicked: WallpaperState.togglePicker()
                onRightClicked: WallpaperState.cycleTheme()
            }

            Rectangle {
                visible: StyleTokens.isSolid
                Layout.fillHeight: true
                Layout.preferredWidth: 1
                color: Theme.borderSubtle
            }

            // 6. Medya & SS Galerisi
            ShelfBtn {
                id: galBtn
                icon: "󰋩"
                active: MediaBrowserState.isOpen
                onClicked: MediaBrowserState.toggle("screenshots")
                onRightClicked: MediaBrowserState.toggle("videos")
            }
        }
    }
}
