import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../../services"

/**
 * OmniLauncher — Tek Dosyalı Uygulama, Komut ve Pano Başlatıcısı.
 */
PanelWindow {
    id: root

    property var modelData
    screen: modelData

    WlrLayershell.namespace: "enyxma-launcher"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: (LauncherState.isOpen && visible) ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    color: "transparent"
    visible: LauncherState.isOpen || contentHost.opacity > 0.0

    function grabLauncherFocus() {
        if (!LauncherState.isOpen) return
        contentHost.forceActiveFocus()
        if (launcherLoader.item && launcherLoader.item.syncFocus) {
            launcherLoader.item.syncFocus()
        }
    }

    Connections {
        target: LauncherState
        function onIsOpenChanged() {
            if (LauncherState.isOpen) {
                root.grabLauncherFocus()
                Qt.callLater(root.grabLauncherFocus)
            }
        }
    }

    FocusScope {
        id: contentHost
        anchors.fill: parent
        focus: LauncherState.isOpen
        opacity: LauncherState.isOpen ? 1.0 : 0.0

        Keys.onEscapePressed: (event) => {
            LauncherState.close()
            event.accepted = true
        }

        Behavior on opacity {
            enabled: !Theme.reduceMotion
            NumberAnimation {
                duration: Theme.animNormal
                easing.type: Easing.OutQuint
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: LauncherState.close()
        }

        Loader {
            id: launcherLoader
            anchors.fill: parent
            focus: LauncherState.isOpen
            active: LauncherState.isOpen || contentHost.opacity > 0.0
            sourceComponent: launcherContent
            onLoaded: {
                if (LauncherState.isOpen) {
                    root.grabLauncherFocus()
                    Qt.callLater(root.grabLauncherFocus)
                }
            }
        }

        Component {
            id: launcherContent

            FocusScope {
                id: scope
                anchors.fill: parent

                function launchCurrent() {
                    const items = LauncherState.currentItems
                    if (items && items.length > 0) {
                        const idx = Math.max(0, Math.min(appList.currentIndex, items.length - 1))
                        LauncherState.activateItem(items[idx])
                    }
                }

                function syncFocus() {
                    if (LauncherState.isOpen) {
                        searchField.text = LauncherState.searchText
                        searchField.forceActiveFocus()
                        appList.currentIndex = 0
                    }
                }

                Component.onCompleted: syncFocus()

                Connections {
                    target: LauncherState
                    function onIsOpenChanged() { scope.syncFocus() }
                    function onActiveModeChanged() {
                        if (searchField.text !== LauncherState.searchText) {
                            searchField.text = LauncherState.searchText
                        }
                        appList.currentIndex = 0
                        if (LauncherState.isOpen) searchField.forceActiveFocus()
                    }
                }

                Rectangle {
                    id: deck
                    anchors.centerIn: parent
                    implicitWidth: Theme.scaled(660)
                    implicitHeight: mainCol.implicitHeight + 28
                    color: StyleTokens.isSolid ? Theme.bgPanel : Theme.bgGlass
                    radius: Theme.radiusPanel
                    border.color: Theme.panelBorder
                    border.width: Theme.borderWidth
                    clip: true

                    Rectangle {
                        visible: Theme.hasTopAccentBar
                        anchors { left: parent.left; right: parent.right; top: parent.top }
                        height: 2
                        color: Theme.accent
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {}
                    }

                    ColumnLayout {
                        id: mainCol
                        anchors {
                            top: parent.top
                            left: parent.left
                            right: parent.right
                            margins: 12
                            topMargin: 14
                        }
                        spacing: 8

                        // Başlık Şeridi
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Text {
                                text: Theme.uppercaseLabels
                                    ? I18n.upper(I18n.t("Enyxma // Komut Başlatıcısı", "Enyxma // Command Launcher"))
                                    : I18n.t("Enyxma Başlatıcı", "Enyxma Launcher")
                                color: Theme.textPrimary
                                font.family: Theme.fontDisplay
                                font.pixelSize: StyleTokens.isSolid ? Theme.fontSizeXS : Theme.fontSizeNormal
                                font.bold: true
                                font.letterSpacing: StyleTokens.isSolid ? 1.4 : 0.2
                                Layout.fillWidth: true
                            }

                            Text {
                                text: LauncherState.currentItems.length + " " + (Theme.uppercaseLabels
                                    ? I18n.upper(I18n.t("öğe", "items"))
                                    : I18n.t("öğe", "items"))
                                color: Theme.accent
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeXS
                                font.bold: true
                            }
                        }

                        // 3 Sekme Şeridi
                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 32
                            radius: Theme.radiusButton
                            color: Theme.bgDark
                            border.color: Theme.borderSubtle
                            border.width: Theme.borderWidth
                            clip: true

                            RowLayout {
                                anchors.fill: parent
                                spacing: 0

                                Repeater {
                                    model: LauncherState.modes

                                    delegate: Rectangle {
                                        id: modeTab
                                        required property var modelData
                                        readonly property bool isTabActive: LauncherState.activeMode === modelData.id

                                        Layout.fillWidth: true
                                        Layout.fillHeight: true
                                        radius: StyleTokens.isSolid ? 0 : Theme.radiusSmall
                                        color: isTabActive
                                            ? Theme.surfaceActive
                                            : (tabArea.containsMouse ? Theme.surfaceHover : "transparent")

                                        RowLayout {
                                            anchors.centerIn: parent
                                            spacing: 6

                                            Text {
                                                text: modeTab.modelData.icon
                                                color: modeTab.isTabActive ? Theme.accent : Theme.textSecondary
                                                font.family: Theme.fontMono
                                                font.pixelSize: Theme.fontSizeSmall
                                            }

                                            Text {
                                                text: Theme.uppercaseLabels
                                                    ? I18n.upper(modeTab.modelData.label)
                                                    : modeTab.modelData.label
                                                color: modeTab.isTabActive ? Theme.textPrimary : Theme.textSecondary
                                                font.family: Theme.fontPanelBody
                                                font.pixelSize: Theme.fontSizeXS
                                                font.bold: modeTab.isTabActive
                                                font.letterSpacing: StyleTokens.isSolid ? 1 : 0.2
                                            }
                                        }

                                        Rectangle {
                                            visible: modeTab.isTabActive
                                            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                                            height: 2
                                            color: Theme.accent
                                        }

                                        MouseArea {
                                            id: tabArea
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: LauncherState.setMode(modeTab.modelData.id)
                                        }
                                    }
                                }
                            }
                        }

                        // Arama Çubuğu
                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 42
                            radius: Theme.radiusButton
                            color: Theme.bgDark
                            border.color: searchField.activeFocus ? Theme.borderFocus : Theme.borderSubtle
                            border.width: Theme.borderWidth

                            RowLayout {
                                anchors { fill: parent; leftMargin: 12; rightMargin: 10 }
                                spacing: 8

                                Text {
                                    text: StyleTokens.isSolid ? ">" : "󰍉"
                                    color: Theme.accent
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.iconSm
                                    font.bold: true
                                }

                                TextField {
                                    id: searchField
                                    Layout.fillWidth: true
                                    placeholderText: {
                                        if (LauncherState.activeMode === "actions") return I18n.t("sistem komutu ara...", "search system commands...")
                                        if (LauncherState.activeMode === "clipboard") return I18n.t("pano geçmişinde ara...", "search clipboard history...")
                                        return I18n.t("uygulama veya > komut...", "app or > command...")
                                    }
                                    placeholderTextColor: Theme.textMuted
                                    color: Theme.textPrimary
                                    font.family: Theme.fontPanelBody
                                    font.pixelSize: Theme.fontSizeNormal
                                    background: null
                                    focus: true

                                    onTextChanged: {
                                        if (text.startsWith(">")) {
                                            const rest = text.substring(1).trimStart()
                                            LauncherState.setMode("actions")
                                            text = rest
                                            return
                                        }
                                        LauncherState.searchText = text
                                        appList.currentIndex = 0
                                    }

                                    Keys.onTabPressed: (event) => { LauncherState.cycleMode(1); event.accepted = true }
                                    Keys.onBacktabPressed: (event) => { LauncherState.cycleMode(-1); event.accepted = true }
                                    Keys.onEscapePressed: (event) => { LauncherState.close(); event.accepted = true }
                                    Keys.onDownPressed: (event) => { appList.incrementCurrentIndex(); event.accepted = true }
                                    Keys.onUpPressed: (event) => { appList.decrementCurrentIndex(); event.accepted = true }
                                    Keys.onReturnPressed: (event) => { scope.launchCurrent(); event.accepted = true }
                                }

                                Rectangle {
                                    visible: LauncherState.activeMode === "clipboard" && LauncherState.clipboardItems.length > 0
                                    implicitWidth: wipeTxt.implicitWidth + 12
                                    implicitHeight: 22
                                    radius: Theme.radiusSmall
                                    color: wipeMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                                    border.color: Theme.danger
                                    border.width: Theme.borderWidth

                                    Text {
                                        id: wipeTxt
                                        anchors.centerIn: parent
                                        text: Theme.uppercaseLabels ? I18n.upper(I18n.t("Temizle", "Clear")) : I18n.t("Temizle", "Clear")
                                        color: Theme.danger
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                        font.bold: true
                                    }

                                    MouseArea {
                                        id: wipeMa
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: LauncherState.wipeClipboard()
                                    }
                                }

                                Rectangle {
                                    visible: searchField.text.length > 0
                                    implicitWidth: 22
                                    implicitHeight: 22
                                    radius: Theme.radiusSmall
                                    color: clearSearchMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                                    border.color: Theme.borderSubtle
                                    border.width: Theme.borderWidth

                                    Text {
                                        anchors.centerIn: parent
                                        text: Theme.closeGlyph
                                        color: Theme.textSecondary
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                    }

                                    MouseArea {
                                        id: clearSearchMa
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            searchField.text = ""
                                            searchField.forceActiveFocus()
                                        }
                                    }
                                }
                            }
                        }

                        // Sonuç Listesi
                        ListView {
                            id: appList
                            Layout.fillWidth: true
                            implicitHeight: Math.min(contentHeight, 360)
                            clip: true
                            spacing: StyleTokens.isSolid ? 0 : 2
                            model: LauncherState.currentItems
                            currentIndex: 0
                            highlightFollowsCurrentItem: true
                            visible: LauncherState.currentItems.length > 0

                            delegate: Rectangle {
                                id: itemRow
                                required property var modelData
                                required property int index

                                width: appList.width
                                implicitHeight: (modelData.kind === "clipboard" && modelData.isImage) ? 58 : 46
                                radius: Theme.radiusButton
                                color: (appList.currentIndex === index)
                                    ? Theme.surfaceActive
                                    : (delegateArea.containsMouse ? Theme.surfaceHover : "transparent")
                                border.color: (appList.currentIndex === index) ? Theme.borderSubtle : "transparent"
                                border.width: Theme.borderWidth
                                clip: true

                                Rectangle {
                                    visible: Theme.hasLeftAccentBar && appList.currentIndex === itemRow.index
                                    anchors { left: parent.left; top: parent.top; bottom: parent.bottom }
                                    width: 3
                                    color: Theme.accent
                                }

                                RowLayout {
                                    anchors { fill: parent; leftMargin: 12; rightMargin: 10 }
                                    spacing: 10

                                    Item {
                                        Layout.preferredWidth: (itemRow.modelData.kind === "clipboard" && itemRow.modelData.isImage) ? 48 : 28
                                        Layout.preferredHeight: (itemRow.modelData.kind === "clipboard" && itemRow.modelData.isImage) ? 36 : 28

                                        Image {
                                            id: appIconImg
                                            anchors.fill: parent
                                            sourceSize.width: 28
                                            sourceSize.height: 28
                                            fillMode: Image.PreserveAspectFit
                                            source: (itemRow.modelData.kind === "app" && itemRow.modelData.iconName.length > 0)
                                                ? (Quickshell.iconPath(itemRow.modelData.iconName, true) || "")
                                                : ""
                                            visible: itemRow.modelData.kind === "app" && status === Image.Ready
                                        }

                                        Rectangle {
                                            anchors.fill: parent
                                            visible: itemRow.modelData.kind === "clipboard" && !!itemRow.modelData.isImage && clipThumbImg.status === Image.Ready
                                            radius: Theme.radiusSmall
                                            color: Theme.bgDark
                                            border.color: Theme.borderSubtle
                                            border.width: Theme.borderWidth
                                            clip: true

                                            Image {
                                                id: clipThumbImg
                                                anchors.fill: parent
                                                anchors.margins: 1
                                                source: (itemRow.modelData.kind === "clipboard" && itemRow.modelData.thumbPath) ? itemRow.modelData.thumbPath : ""
                                                fillMode: Image.PreserveAspectCrop
                                                asynchronous: true
                                                sourceSize.width: 96
                                                sourceSize.height: 72
                                            }
                                        }

                                        Rectangle {
                                            anchors.fill: parent
                                            visible: !(itemRow.modelData.kind === "app" && appIconImg.status === Image.Ready)
                                                  && !(itemRow.modelData.kind === "clipboard" && !!itemRow.modelData.isImage && clipThumbImg.status === Image.Ready)
                                            radius: Theme.radiusSmall
                                            color: (appList.currentIndex === itemRow.index) ? Theme.surfaceActive : Theme.bgDark
                                            border.color: Theme.borderSubtle
                                            border.width: Theme.borderWidth

                                            Text {
                                                anchors.centerIn: parent
                                                text: {
                                                    if (itemRow.modelData.kind === "app") {
                                                        return (itemRow.modelData.title && itemRow.modelData.title.length > 0)
                                                            ? itemRow.modelData.title.charAt(0).toUpperCase()
                                                            : "󰀻"
                                                    }
                                                    return itemRow.modelData.iconGlyph
                                                }
                                                color: (appList.currentIndex === itemRow.index) ? Theme.accent : Theme.textSecondary
                                                font.family: Theme.fontMono
                                                font.pixelSize: Theme.fontSizeNormal
                                                font.bold: true
                                            }
                                        }
                                    }

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 1

                                        Text {
                                            Layout.fillWidth: true
                                            text: itemRow.modelData.title || ""
                                            color: Theme.textPrimary
                                            font.family: Theme.fontFamily
                                            font.pixelSize: Theme.fontSizeSmall
                                            font.bold: true
                                            elide: Text.ElideRight
                                        }

                                        Text {
                                            Layout.fillWidth: true
                                            text: itemRow.modelData.subtitle || ""
                                            color: Theme.textSecondary
                                            font.family: Theme.fontFamily
                                            font.pixelSize: Theme.fontSizeXS
                                            elide: Text.ElideRight
                                            visible: text.length > 0
                                        }
                                    }

                                    Rectangle {
                                        visible: itemRow.modelData.badge && itemRow.modelData.badge.length > 0 && itemRow.modelData.kind !== "app"
                                        implicitWidth: badgeText.implicitWidth + 12
                                        implicitHeight: Theme.scaled(20)
                                        radius: Theme.radiusSmall
                                        color: (appList.currentIndex === itemRow.index) ? Theme.surfaceActive : Theme.bgDark
                                        border.color: Theme.borderSubtle
                                        border.width: Theme.borderWidth

                                        Text {
                                            id: badgeText
                                            anchors.centerIn: parent
                                            text: itemRow.modelData.badge || ""
                                            color: (appList.currentIndex === itemRow.index) ? Theme.accent : Theme.textSecondary
                                            font.family: Theme.fontMono
                                            font.pixelSize: Theme.fontSizeXS
                                            font.bold: true
                                        }
                                    }

                                    Text {
                                        visible: itemRow.modelData.kind === "app"
                                        text: StyleTokens.isSolid ? "[ ↵ ]" : "↵"
                                        color: (appList.currentIndex === itemRow.index) ? Theme.accent : "transparent"
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                        font.bold: true
                                    }
                                }

                                MouseArea {
                                    id: delegateArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        appList.currentIndex = itemRow.index
                                        scope.launchCurrent()
                                    }
                                }
                            }
                        }

                        Item {
                            Layout.fillWidth: true
                            implicitHeight: 60
                            visible: LauncherState.currentItems.length === 0

                            RowLayout {
                                anchors.centerIn: parent
                                spacing: 8

                                Text {
                                    text: LauncherState.activeMode === "clipboard" ? "󰅍" : "󰍉"
                                    color: Theme.textMuted
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.fontSizeLarge
                                }

                                Text {
                                    text: {
                                        if (LauncherState.activeMode === "actions") return I18n.t("Eşleşen sistem komutu yok", "No matching system command")
                                        if (LauncherState.activeMode === "clipboard") {
                                            return LauncherState.clipboardLoading
                                                ? I18n.t("Pano yükleniyor...", "Loading clipboard...")
                                                : I18n.t("Pano geçmişi boş", "Clipboard history empty")
                                        }
                                        return I18n.t("Eşleşen uygulama yok", "No matching application")
                                    }
                                    color: Theme.textMuted
                                    font.family: Theme.fontPanelBody
                                    font.pixelSize: Theme.fontSizeXS
                                }
                            }
                        }

                        Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Theme.borderSubtle; opacity: 0.5 }

                        RowLayout {
                            Layout.fillWidth: true

                            Text {
                                text: I18n.t("TAB Sekme  ·  ↑↓ Gezin  ·  ↵ Çalıştır  ·  ESC Kapat", "TAB Mode  ·  ↑↓ Navigate  ·  ↵ Run  ·  ESC Close")
                                color: Theme.textMuted
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeXS
                            }

                            Item { Layout.fillWidth: true }

                            Text {
                                text: {
                                    var lbl = LauncherState.activeMode === "actions"
                                        ? I18n.t("Komutlar", "Commands")
                                        : (LauncherState.activeMode === "clipboard" ? I18n.t("Pano", "Clipboard") : I18n.t("Uygulamalar", "Apps"))
                                    return Theme.uppercaseLabels ? I18n.upper(lbl) : lbl
                                }
                                color: Theme.accent
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeXS
                                font.bold: true
                            }
                        }
                    }
                }
            }
        }
    }
}
