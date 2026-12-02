import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import "../../services"
import "../../widgets"

/**
 * Overview — Enyxma OS Canlı Mission Control & Çalışma Alanı Yöneticisi.
 *
 * Özellikler:
 *   - Quickshell ScreencopyView ile gerçek canlı pencere önizlemeleri
 *   - Çalışma alanları ve "+ YENİ MASAÜSTÜ" arasında gerçek sürükle-bırak pencere taşıma
 *   - Yazarak anlık pencere arama / filtreleme
 *   - Gerçek uygulama ikonları, sol tık odaklama, orta tık / ✕ kapatma, 1-9 çalışma alanı geçişi
 *   - Kapalıyken tüm GPU/ScreencopyView kaynaklarını boşaltan tembel Loader
 */
PanelWindow {
    id: root

    property var modelData
    screen: modelData

    WlrLayershell.namespace: "enyxma-overview"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: OverviewState.isOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    color: "transparent"
    visible: OverviewState.isOpen || overlayHost.opacity > 0.0

    Item {
        id: overlayHost
        anchors.fill: parent
        opacity: OverviewState.isOpen ? 1.0 : 0.0

        Behavior on opacity {
            enabled: !Theme.reduceMotion
            NumberAnimation {
                duration: Theme.animNormal
                easing.type: Easing.OutQuint
            }
        }

        Loader {
            id: overviewLoader
            anchors.fill: parent
            active: OverviewState.isOpen || overlayHost.opacity > 0.0
            sourceComponent: overviewContentComponent
        }
    }

    Component {
        id: overviewContentComponent

        Rectangle {
            id: overlayRect
            anchors.fill: parent
            color: Theme.scrim
            opacity: 0.92
            focus: true

            Component.onCompleted: overlayRect.forceActiveFocus()

            Connections {
                target: OverviewState
                function onIsOpenChanged() {
                    if (OverviewState.isOpen) {
                        overlayRect.forceActiveFocus()
                    }
                }
            }

            Keys.onPressed: (event) => {
                if (event.key === Qt.Key_Escape) {
                    if (OverviewState.searchQuery.length > 0) {
                        OverviewState.searchQuery = ""
                    } else {
                        OverviewState.close()
                    }
                    event.accepted = true
                } else if (event.key === Qt.Key_Tab) {
                    if (event.modifiers & Qt.AltModifier) {
                        OverviewState.cycleWorkspace(1)
                    } else if (event.modifiers & Qt.ShiftModifier) {
                        OverviewState.prev()
                    } else {
                        OverviewState.next()
                    }
                    event.accepted = true
                } else if (event.key === Qt.Key_Backtab) {
                    OverviewState.prev()
                    event.accepted = true
                } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                    OverviewState.activateSelected()
                    event.accepted = true
                } else if (event.key === Qt.Key_Delete) {
                    OverviewState.closeSelected()
                    event.accepted = true
                } else if (event.key === Qt.Key_Left) {
                    OverviewState.prev()
                    event.accepted = true
                } else if (event.key === Qt.Key_Right) {
                    OverviewState.next()
                    event.accepted = true
                } else if (event.key === Qt.Key_Up) {
                    OverviewState.cycleWorkspace(-1)
                    event.accepted = true
                } else if (event.key === Qt.Key_Down) {
                    OverviewState.cycleWorkspace(1)
                    event.accepted = true
                } else if (event.key === Qt.Key_Backspace) {
                    if (OverviewState.searchQuery.length > 0) {
                        OverviewState.searchQuery = OverviewState.searchQuery.slice(0, -1)
                    }
                    event.accepted = true
                } else if (OverviewState.searchQuery.length === 0
                           && !(event.modifiers & Qt.ControlModifier)
                           && event.key >= Qt.Key_1 && event.key <= Qt.Key_9) {
                    OverviewState.switchWorkspace(event.key - Qt.Key_0)
                    event.accepted = true
                } else if (event.text && event.text.length === 1
                           && event.text.charCodeAt(0) >= 32 && event.text.charCodeAt(0) !== 127
                           && !(event.modifiers & Qt.ControlModifier)
                           && !(event.modifiers & Qt.AltModifier)) {
                    OverviewState.searchQuery += event.text
                    event.accepted = true
                }
            }

            // Dışarıya tıklayınca kapat
            MouseArea {
                anchors.fill: parent
                onClicked: OverviewState.close()
            }

            WheelHandler {
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                onWheel: (event) => {
                    if (event.angleDelta.y < 0) OverviewState.next()
                    else if (event.angleDelta.y > 0) OverviewState.prev()
                }
            }

            // ── SOL ÜST: MARKA & GENEL BAKIŞ BAŞLIĞI ──
            RowLayout {
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.leftMargin: 36
                anchors.topMargin: 24
                spacing: Theme.spacingMedium
                z: 10

                Text {
                    text: Theme.isGotham ? "󰈈" : "✦"
                    color: Theme.accent
                    font.pixelSize: Theme.fontSizeLarge + 6
                }

                ColumnLayout {
                    spacing: 2

                    Text {
                        text: I18n.t("GENEL BAKIŞ", "OVERVIEW")
                        color: Theme.textPrimary
                        font.family: Theme.fontDisplay
                        font.pixelSize: Theme.fontSizeLarge
                        font.bold: true
                        font.letterSpacing: 3
                    }

                    Text {
                        text: (Theme.isGotham ? I18n.t("SEKTÖR ", "SECTOR ") : I18n.t("MASAÜSTÜ ", "DESKTOP "))
                              + ("0" + OverviewState.viewedWorkspaceId).slice(-2)
                              + "  ·  " + OverviewState.filteredClients.length + "/" + OverviewState.clients.length
                        color: Theme.textSecondary
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                        font.letterSpacing: 1.5
                    }
                }
            }

            // ── ORTA ÜST: ÇALIŞMA ALANI ŞERİDİ (DROP DESTEKLİ) ──
            DesktopStrip {
                id: deskStrip
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                anchors.topMargin: 24
                z: 10
            }

            // ── SAĞ ÜST: CANLI ARAMA KUTUSU ──
            Rectangle {
                id: searchBox
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.rightMargin: 36
                anchors.topMargin: 26
                width: 240
                height: 36
                radius: Theme.radiusWidget
                color: Theme.surface1
                border.width: OverviewState.searchQuery.length > 0 ? 2 : Theme.borderWidth
                border.color: OverviewState.searchQuery.length > 0 ? Theme.accent : Theme.borderSubtle
                z: 10

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 10
                    spacing: 8

                    Text {
                        text: "󰍉"
                        color: OverviewState.searchQuery.length > 0 ? Theme.accent : Theme.textMuted
                        font.family: Theme.fontMono
                        font.pixelSize: 14
                    }

                    Text {
                        Layout.fillWidth: true
                        text: OverviewState.searchQuery.length > 0
                            ? OverviewState.searchQuery
                            : I18n.t("Pencere ara...", "Filter windows...")
                        color: OverviewState.searchQuery.length > 0 ? Theme.textPrimary : Theme.textMuted
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeSmall
                        elide: Text.ElideRight
                    }

                    Text {
                        visible: OverviewState.searchQuery.length > 0
                        text: "✕"
                        color: clearSearchMa.containsMouse ? Theme.accent : Theme.textMuted
                        font.family: Theme.fontMono
                        font.pixelSize: 11

                        MouseArea {
                            id: clearSearchMa
                            anchors.fill: parent
                            anchors.margins: -4
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: OverviewState.searchQuery = ""
                        }
                    }
                }
            }

            // ── ORTA BÖLÜM: CANLI ÖNİZLEMELİ ÇALIŞMA ALANLARI ──
            Item {
                id: centerArea
                anchors.top: parent.top
                anchors.topMargin: 92
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 64
                anchors.left: parent.left
                anchors.right: parent.right

                Flickable {
                    id: wsFlickable
                    anchors.fill: parent
                    contentWidth: wsRow.implicitWidth + 80
                    contentHeight: height
                    clip: false
                    boundsBehavior: Flickable.StopAtBounds

                    Row {
                        id: wsRow
                        x: Math.max(40, (wsFlickable.width - implicitWidth) / 2)
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: Theme.spacingLarge

                        Repeater {
                            model: OverviewState.workspaces

                            delegate: Rectangle {
                                id: wsCard
                                required property var modelData
                                required property int index

                                readonly property bool isViewed: OverviewState.viewedWorkspaceId === wsCard.modelData.id
                                readonly property bool isActive: OverviewState.activeWorkspaceId === wsCard.modelData.id
                                readonly property var wsClients: OverviewState.clientsForWorkspace(wsCard.modelData.id)
                                readonly property bool isDropHover: wsDropArea.containsDrag
                                readonly property int gridCols: wsCard.wsClients.length <= 1 ? 1 : (wsCard.wsClients.length <= 4 ? 2 : 3)

                                width: 480
                                height: 320
                                radius: Theme.radiusPanel
                                z: OverviewState.draggedAddress !== "" ? 1 : 0

                                color: wsCard.isDropHover
                                    ? Theme.surfaceActive
                                    : (wsCard.isViewed ? Theme.surface2 : Theme.surface1)
                                border.width: (wsCard.isDropHover || wsCard.isViewed) ? 2 : Theme.borderWidth
                                border.color: (wsCard.isDropHover || wsCard.isViewed) ? Theme.accent : Theme.borderSubtle

                                scale: wsCard.isDropHover ? 1.02 : (wsCard.isViewed ? (Theme.isGotham ? 1.0 : 1.015) : 1.0)

                                // Gotham 2.0 üst 2px kehribar vurgu çizgisi
                                Rectangle {
                                    visible: Theme.isGotham && (wsCard.isViewed || wsCard.isDropHover)
                                    anchors {
                                        left: parent.left
                                        right: parent.right
                                        top: parent.top
                                    }
                                    height: 2
                                    color: Theme.accent
                                }

                                Behavior on scale {
                                    enabled: !Theme.reduceMotion
                                    NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutQuint }
                                }

                                Behavior on border.color {
                                    ColorAnimation { duration: Theme.animFast }
                                }

                                DropArea {
                                    id: wsDropArea
                                    anchors.fill: parent
                                    keys: ["enyxma-window"]
                                    onDropped: (drop) => {
                                        if (drop.source && drop.source.windowAddress) {
                                            OverviewState.moveClientToWorkspace(drop.source.windowAddress, wsCard.modelData.id)
                                            drop.accept()
                                        }
                                    }
                                }

                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: Theme.spacingSmall + 2
                                    spacing: Theme.spacingSmall

                                    // Çalışma Alanı Kart Başlığı
                                    RowLayout {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 26

                                        Rectangle {
                                            implicitHeight: 22
                                            implicitWidth: 34
                                            radius: Theme.radiusSmall
                                            color: (wsCard.isViewed || wsCard.isDropHover) ? Theme.accent : Theme.surfaceActive

                                            Text {
                                                anchors.centerIn: parent
                                                text: ("0" + wsCard.modelData.id).slice(-2)
                                                color: (wsCard.isViewed || wsCard.isDropHover) ? Theme.bgDark : Theme.textPrimary
                                                font.family: Theme.fontMono
                                                font.pixelSize: 11
                                                font.bold: true
                                            }
                                        }

                                        Text {
                                            visible: wsCard.isDropHover
                                            text: I18n.t("BURAYA BIRAK", "DROP HERE")
                                            color: Theme.accent
                                            font.family: Theme.fontMono
                                            font.pixelSize: 10
                                            font.bold: true
                                            font.letterSpacing: 1.5
                                        }

                                        Item { Layout.fillWidth: true }

                                        Text {
                                            text: wsCard.isActive
                                                ? I18n.t("AKTİF", "ACTIVE")
                                                : (wsCard.wsClients.length + I18n.t(" Pencere", " Windows"))
                                            color: wsCard.isActive ? Theme.accent : Theme.textMuted
                                            font.family: Theme.fontMono
                                            font.pixelSize: 10
                                            font.bold: wsCard.isActive
                                        }
                                    }

                                    // Çalışma Alanı İçi: Canlı Pencere Izgarası
                                    Item {
                                        Layout.fillWidth: true
                                        Layout.fillHeight: true

                                        // Boş Durum
                                        Item {
                                            anchors.fill: parent
                                            visible: wsCard.wsClients.length === 0

                                            ColumnLayout {
                                                anchors.centerIn: parent
                                                spacing: Theme.spacingXS

                                                Text {
                                                    Layout.alignment: Qt.AlignHCenter
                                                    text: OverviewState.searchQuery.length > 0 ? "󰍉" : "+"
                                                    color: Theme.textMuted
                                                    font.family: Theme.fontMono
                                                    font.pixelSize: 26
                                                }

                                                Text {
                                                    Layout.alignment: Qt.AlignHCenter
                                                    text: OverviewState.searchQuery.length > 0
                                                        ? I18n.t("Eşleşen pencere yok", "No matching windows")
                                                        : I18n.t("Boş Masaüstü · Geçmek için tıkla", "Empty Desktop · Click to switch")
                                                    color: Theme.textMuted
                                                    font.family: Theme.fontMono
                                                    font.pixelSize: 10
                                                }
                                            }

                                            MouseArea {
                                                anchors.fill: parent
                                                hoverEnabled: true
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: OverviewState.switchWorkspace(wsCard.modelData.id)
                                            }
                                        }

                                        // Canlı Pencere Önizleme Izgarası
                                        GridLayout {
                                            anchors.fill: parent
                                            columns: wsCard.gridCols
                                            rowSpacing: Theme.spacingSmall
                                            columnSpacing: Theme.spacingSmall
                                            visible: wsCard.wsClients.length > 0

                                            Repeater {
                                                model: wsCard.wsClients

                                                delegate: Item {
                                                    id: winSlot
                                                    required property var modelData
                                                    required property int index

                                                    Layout.fillWidth: true
                                                    Layout.fillHeight: true

                                                    readonly property int globalIndex: {
                                                        const list = OverviewState.filteredClients
                                                        for (let i = 0; i < list.length; i++) {
                                                            if (list[i].address === winSlot.modelData.address) return i
                                                        }
                                                        return -1
                                                    }
                                                    readonly property bool isSelected: OverviewState.selectedIndex === winSlot.globalIndex

                                                    Rectangle {
                                                        id: winCard
                                                        width: winSlot.width
                                                        height: winSlot.height
                                                        radius: Theme.radiusWidget
                                                        clip: true

                                                        readonly property string windowAddress: winSlot.modelData.address
                                                        readonly property bool isDragging: winMa.drag.active

                                                        Drag.active: winCard.isDragging
                                                        Drag.keys: ["enyxma-window"]
                                                        Drag.hotSpot.x: width / 2
                                                        Drag.hotSpot.y: height / 2
                                                        Drag.source: winCard

                                                        color: Theme.bgDark
                                                        border.width: (winSlot.isSelected || winMa.containsMouse || winCard.isDragging) ? 2 : Theme.borderWidth
                                                        border.color: (winSlot.isSelected || winCard.isDragging)
                                                            ? Theme.accent
                                                            : (winMa.containsMouse ? Theme.borderFocus : Theme.borderSubtle)
                                                        opacity: winCard.isDragging ? 0.82 : 1.0
                                                        z: winCard.isDragging ? 999 : 1

                                                        states: State {
                                                            when: winCard.isDragging
                                                            ParentChange { target: winCard; parent: overlayRect }
                                                        }

                                                        onIsDraggingChanged: {
                                                            if (winCard.isDragging) {
                                                                OverviewState.draggedAddress = winCard.windowAddress
                                                            } else {
                                                                x = 0
                                                                y = 0
                                                                if (OverviewState.draggedAddress === winCard.windowAddress) {
                                                                    OverviewState.draggedAddress = ""
                                                                }
                                                            }
                                                        }

                                                        // Canlı Pencere Akışı (hyprland-toplevel-export-v1)
                                                        ScreencopyView {
                                                            id: livePreview
                                                            anchors.fill: parent
                                                            anchors.margins: 1
                                                            captureSource: OverviewState.waylandHandleFor(winSlot.modelData.address)
                                                            live: OverviewState.isOpen && !winCard.isDragging
                                                            paintCursor: false
                                                        }

                                                        // Canlı görüntü hazır değilken şık ikon + sınıf yedeği
                                                        ColumnLayout {
                                                            anchors.centerIn: parent
                                                            spacing: 6
                                                            visible: !livePreview.hasContent

                                                            Image {
                                                                Layout.alignment: Qt.AlignHCenter
                                                                source: winSlot.modelData.icon || ""
                                                                sourceSize.width: 36
                                                                sourceSize.height: 36
                                                                width: 36
                                                                height: 36
                                                                visible: status === Image.Ready
                                                                asynchronous: true
                                                            }

                                                            Text {
                                                                Layout.alignment: Qt.AlignHCenter
                                                                text: winSlot.modelData["class"] || I18n.t("Pencere", "Window")
                                                                color: Theme.textSecondary
                                                                font.family: Theme.fontMono
                                                                font.pixelSize: 11
                                                                font.bold: true
                                                            }
                                                        }

                                                        // Alt bilgi şeridi: Uygulama İkonu + Başlık + Kapat
                                                        Rectangle {
                                                            anchors {
                                                                left: parent.left
                                                                right: parent.right
                                                                bottom: parent.bottom
                                                            }
                                                            height: 28
                                                            color: Theme.bgPanel
                                                            opacity: 0.92

                                                            RowLayout {
                                                                anchors.fill: parent
                                                                anchors.leftMargin: 8
                                                                anchors.rightMargin: 6
                                                                spacing: 6

                                                                Image {
                                                                    source: winSlot.modelData.icon || ""
                                                                    sourceSize.width: 16
                                                                    sourceSize.height: 16
                                                                    width: 15
                                                                    height: 15
                                                                    visible: status === Image.Ready
                                                                    asynchronous: true
                                                                }

                                                                Text {
                                                                    text: winSlot.modelData.title || winSlot.modelData["class"] || ""
                                                                    color: Theme.textPrimary
                                                                    font.family: Theme.fontFamily
                                                                    font.pixelSize: 10
                                                                    font.bold: winSlot.isSelected
                                                                    Layout.fillWidth: true
                                                                    elide: Text.ElideRight
                                                                }

                                                                Rectangle {
                                                                    implicitWidth: 18
                                                                    implicitHeight: 18
                                                                    radius: Theme.isGotham ? 0 : 9
                                                                    color: closeMa.containsMouse ? Theme.danger : "transparent"

                                                                    Text {
                                                                        anchors.centerIn: parent
                                                                        text: "✕"
                                                                        color: closeMa.containsMouse ? Theme.textPrimary : Theme.textMuted
                                                                        font.pixelSize: 9
                                                                    }

                                                                    MouseArea {
                                                                        id: closeMa
                                                                        anchors.fill: parent
                                                                        hoverEnabled: true
                                                                        cursorShape: Qt.PointingHandCursor
                                                                        onClicked: OverviewState.closeClient(winSlot.modelData.address)
                                                                    }
                                                                }
                                                            }
                                                        }

                                                        // Tıklama, Orta Tık Kapatma ve Sürükleme Alanı
                                                        MouseArea {
                                                            id: winMa
                                                            anchors.fill: parent
                                                            anchors.bottomMargin: 28
                                                            hoverEnabled: true
                                                            acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                                                            cursorShape: winCard.isDragging ? Qt.ClosedHandCursor : Qt.PointingHandCursor
                                                            drag.target: winCard
                                                            drag.threshold: 10

                                                            onEntered: {
                                                                if (winSlot.globalIndex >= 0) {
                                                                    OverviewState.selectedIndex = winSlot.globalIndex
                                                                }
                                                            }

                                                            onClicked: (mouse) => {
                                                                if (mouse.button === Qt.MiddleButton) {
                                                                    OverviewState.closeClient(winSlot.modelData.address)
                                                                } else {
                                                                    OverviewState.focusClient(winSlot.modelData.address)
                                                                }
                                                            }

                                                            onReleased: {
                                                                if (winCard.Drag.active) {
                                                                    winCard.Drag.drop()
                                                                }
                                                            }
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    z: -1
                                    onClicked: OverviewState.switchWorkspace(wsCard.modelData.id)
                                }
                            }
                        }

                        // Trailing "YENİ MASAÜSTÜ EKLE" Kartı (Drop ile pencereyi yeni masaüstüne taşı)
                        Rectangle {
                            id: newWsCard
                            readonly property bool isDropHover: newWsDrop.containsDrag

                            width: 190
                            height: 320
                            radius: Theme.radiusPanel

                            color: newWsCard.isDropHover
                                ? Theme.surfaceActive
                                : (newWsMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                            border.width: newWsCard.isDropHover ? 2 : Theme.borderWidth
                            border.color: (newWsCard.isDropHover || newWsMa.containsMouse) ? Theme.accent : Theme.borderSubtle

                            scale: (newWsMa.containsMouse || newWsCard.isDropHover) ? (Theme.isGotham ? 1.0 : 1.02) : 1.0

                            Behavior on scale {
                                enabled: !Theme.reduceMotion
                                NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutQuint }
                            }

                            DropArea {
                                id: newWsDrop
                                anchors.fill: parent
                                keys: ["enyxma-window"]
                                onDropped: (drop) => {
                                    if (drop.source && drop.source.windowAddress) {
                                        OverviewState.moveClientToNewWorkspace(drop.source.windowAddress)
                                        drop.accept()
                                    }
                                }
                            }

                            ColumnLayout {
                                anchors.centerIn: parent
                                spacing: Theme.spacingSmall

                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: "+"
                                    color: (newWsCard.isDropHover || newWsMa.containsMouse) ? Theme.accent : Theme.textSecondary
                                    font.pixelSize: 38
                                    font.bold: true
                                }

                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: newWsCard.isDropHover
                                        ? I18n.t("YENİ MASAÜSTÜNE TAŞI", "MOVE TO NEW DESKTOP")
                                        : I18n.t("YENİ MASAÜSTÜ", "NEW WORKSPACE")
                                    color: (newWsCard.isDropHover || newWsMa.containsMouse) ? Theme.accent : Theme.textSecondary
                                    font.family: Theme.fontMono
                                    font.pixelSize: 10
                                    font.bold: true
                                    font.letterSpacing: 1.5
                                }
                            }

                            MouseArea {
                                id: newWsMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: OverviewState.createWorkspace()
                            }
                        }
                    }
                }
            }

            // ── ALT KISAYOL REHBERİ ──
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 24
                text: I18n.t(
                    "YAZ  ARA     ·     SÜRÜKLE  TAŞI     ·     TAB / OKLAR  GEZİN     ·     ENTER  AÇ     ·     DEL / ORTA TIK  KAPAT     ·     1-9  MASAÜSTÜ     ·     ESC",
                    "TYPE  SEARCH     ·     DRAG  MOVE     ·     TAB / ARROWS  NAVIGATE     ·     ENTER  FOCUS     ·     DEL / MIDDLE CLICK  CLOSE     ·     1-9  WORKSPACE     ·     ESC"
                )
                color: Theme.textSecondary
                font.family: Theme.fontMono
                font.pixelSize: 10
                font.letterSpacing: 1.4
                opacity: 0.85
            }
        }
    }
}
