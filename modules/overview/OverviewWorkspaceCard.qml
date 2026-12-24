import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import Quickshell.Wayland
import "../../services"

/**
 * OverviewWorkspaceCard — Tek bir çalışma alanının ölçekli canlı önizleme kartı.
 *
 * - Üstte ayrılmış 28 px kart başlık şeridi: pencere × düğmeleriyle sıfır çakışma
 * - Doğrudan `Hyprland.toplevels` ObjectModel'ine bağlı kalıcı delegate'ler:
 *   başka bir pencere kapandığında dokunulmayan kartlar yıkılmaz, yanıp sönmez
 * - Kapanış animasyonu boyunca ScreencopyView karesi korunur (hayalet ikon flaşı yok)
 * - İlk kare kaçırıldığında veya pencere boyutlandığında sınırlı yeniden yakalama
 */
Item {
    id: card

    required property var overviewRoot
    required property int wsId
    required property int slotIndex
    property bool isAddCard: false
    property bool isSelected: false

    readonly property int headerHeight: 28
    readonly property bool isActive: !card.isAddCard && card.wsId === HyprlandState.focusedWorkspaceId
    readonly property int targetWsId: card.isAddCard ? OverviewState.nextFreeWorkspaceId() : card.wsId
    readonly property bool isDropHot: !!card.overviewRoot
        && card.overviewRoot.dragging
        && card.overviewRoot.dragTargetWs === card.targetWsId
        && card.overviewRoot.dragTargetWs !== card.overviewRoot.dragSrcWs

    property bool hovered: false
    readonly property bool highlighted: card.isDropHot || card.isSelected || card.isActive || card.hovered

    readonly property var summary: {
        var _rev = OverviewState.revision
        if (card.isAddCard) return { count: 0, icons: [] }
        return OverviewState.workspaceSummary(card.wsId)
    }
    readonly property int windowCount: card.summary.count
    readonly property var uniqueIcons: card.summary.icons

    Rectangle {
        id: surface
        anchors.fill: parent
        radius: Theme.radiusPanel
        color: card.isAddCard
            ? (card.highlighted ? Theme.surface2 : Theme.surface1)
            : Theme.bgPanel
        border.width: (card.isDropHot || card.isSelected || card.isActive) ? 2 : 1
        border.color: card.isDropHot
            ? Theme.accent
            : (card.isSelected
                ? Theme.accent
                : (card.isActive
                    ? Theme.borderFocus
                    : (card.hovered ? Theme.borderFocus : Theme.panelBorder)))
        clip: true

        Behavior on border.color {
            enabled: !Theme.reduceMotion
            ColorAnimation { duration: Theme.animFast }
        }

        // Solid profil üst 2 px vurgu çizgisi
        Rectangle {
            visible: StyleTokens.hasTopAccentBar && (card.isActive || card.isSelected || card.isDropHot)
            anchors { top: parent.top; left: parent.left; right: parent.right }
            height: 2
            color: Theme.accent
            z: 10
        }

        // ── Ayrılmış Üst Kart Başlık Şeridi (28 px) ───────────────────
        Rectangle {
            id: cardHeader
            visible: !card.isAddCard
            anchors { top: parent.top; left: parent.left; right: parent.right }
            height: card.headerHeight
            color: Qt.rgba(Theme.bgDark.r, Theme.bgDark.g, Theme.bgDark.b, StyleTokens.isSolid ? 0.94 : 0.80)
            z: 8

            // Alt ince ayırıcı
            Rectangle {
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                height: 1
                color: card.isActive ? Theme.borderFocus : Theme.borderSubtle
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onEntered: {
                    card.hovered = true
                    if (card.overviewRoot && !card.overviewRoot.dragging) {
                        card.overviewRoot.selectedIndex = card.slotIndex
                    }
                }
                onExited: card.hovered = false
                onClicked: OverviewState.switchWorkspace(card.wsId)
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 8
                spacing: 8

                // Çalışma alanı numarası + aktif nokta
                Row {
                    spacing: 6
                    Layout.alignment: Qt.AlignVCenter

                    Rectangle {
                        width: 6
                        height: 6
                        radius: StyleTokens.isSolid ? 0 : 3
                        anchors.verticalCenter: parent.verticalCenter
                        color: card.isActive
                            ? Theme.accent
                            : (card.windowCount > 0 ? Theme.textSecondary : Theme.textMuted)
                    }

                    Text {
                        text: card.wsId < 10 ? ("0" + card.wsId) : String(card.wsId)
                        color: card.isActive ? Theme.accent : Theme.textPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                        font.bold: true
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        visible: card.windowCount > 0
                        text: "· " + card.windowCount + " " + I18n.t("pencere", "win")
                        color: Theme.textSecondary
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                Item { Layout.fillWidth: true }

                // Sağ üst açık uygulama simge şeridi (pencerelerden tamamen ayrı)
                Row {
                    visible: card.uniqueIcons.length > 0
                    spacing: 4
                    Layout.alignment: Qt.AlignVCenter

                    Repeater {
                        model: card.uniqueIcons
                        delegate: Image {
                            required property var modelData
                            width: 14
                            height: 14
                            source: modelData
                            smooth: true
                            mipmap: true
                        }
                    }
                }
            }
        }

        // ── Çalışma Alanı Masaüstü Sahnesi (başlık şeridinin altında) ─
        Item {
            id: viewportHost
            visible: !card.isAddCard
            anchors {
                top: cardHeader.bottom
                left: parent.left
                right: parent.right
                bottom: parent.bottom
            }
            clip: true

            // Duvar kağıdı arka planı
            Image {
                anchors.fill: parent
                visible: WallpaperState.currentWallpaper.length > 0
                source: WallpaperState.currentWallpaper
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: true
                smooth: true
                sourceSize.width: Math.max(320, Math.round(viewportHost.width * 1.25))
                opacity: card.isActive ? 0.44 : 0.28

                Behavior on opacity {
                    enabled: !Theme.reduceMotion
                    NumberAnimation { duration: Theme.animFast }
                }
            }

            // Kontrast tülü
            Rectangle {
                anchors.fill: parent
                color: Theme.bgDark
                opacity: StyleTokens.isSolid ? 0.56 : 0.42
            }

            // Kart boş alanına tıklama
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onEntered: {
                    card.hovered = true
                    if (card.overviewRoot && !card.overviewRoot.dragging) {
                        card.overviewRoot.selectedIndex = card.slotIndex
                    }
                }
                onExited: card.hovered = false
                onClicked: OverviewState.switchWorkspace(card.wsId)
            }

            // Boş çalışma alanı göstergesi
            Column {
                anchors.centerIn: parent
                spacing: 4
                visible: card.windowCount === 0

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: card.wsId < 10 ? ("0" + card.wsId) : String(card.wsId)
                    color: card.highlighted ? Theme.accent : Theme.textMuted
                    font.family: Theme.fontDisplay
                    font.pixelSize: Theme.fontPx(22)
                    font.bold: true
                    opacity: 0.55
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: StyleTokens.uppercaseLabels
                        ? I18n.t("BOŞ ALAN", "EMPTY")
                        : I18n.t("Boş alan", "Empty")
                    color: Theme.textMuted
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                    font.letterSpacing: StyleTokens.isSolid ? 1.4 : 0.4
                }
            }

            // ── Kalıcı Pencere Minyatürleri (ObjectModel: sıfır yanıp sönme) ──
            Item {
                id: stage
                anchors.fill: parent
                anchors.margins: 6

                Repeater {
                    model: card.isAddCard ? null : Hyprland.toplevels

                    delegate: Item {
                        id: tileSlot
                        required property var modelData

                        readonly property var info: {
                            var _rev = OverviewState.revision
                            if (!card.overviewRoot || !tileSlot.modelData) return null
                            return OverviewState.tileGeometry(
                                tileSlot.modelData,
                                card.wsId,
                                card.overviewRoot.monLW,
                                card.overviewRoot.monLH
                            )
                        }
                        readonly property bool belongsHere: tileSlot.info !== null
                        readonly property string addr: tileSlot.info ? tileSlot.info.address : ""
                        readonly property bool isBeingDragged: tileSlot.belongsHere
                            && !!card.overviewRoot
                            && card.overviewRoot.dragging
                            && card.overviewRoot.dragAddr === tileSlot.addr
                        readonly property bool tileHot: tileSlot.belongsHere
                            && (tileMouse.containsMouse || closeMouse.containsMouse)

                        visible: tileSlot.belongsHere
                        x: tileSlot.belongsHere ? Math.round(tileSlot.info.fx * stage.width) : 0
                        y: tileSlot.belongsHere ? Math.round(tileSlot.info.fy * stage.height) : 0
                        width: tileSlot.belongsHere ? Math.max(40, Math.round(tileSlot.info.fw * stage.width) - 2) : 0
                        height: tileSlot.belongsHere ? Math.max(28, Math.round(tileSlot.info.fh * stage.height) - 2) : 0
                        z: tileSlot.tileHot ? 6 : (tileSlot.belongsHere && tileSlot.info.floating ? 3 : 1)

                        property bool _tileSettled: false
                        onBelongsHereChanged: {
                            if (tileSlot.belongsHere) {
                                tileSlot._tileSettled = false
                                tileSettleTimer.restart()
                            } else {
                                tileSlot._tileSettled = false
                            }
                        }
                        Timer {
                            id: tileSettleTimer
                            interval: 60
                            repeat: false
                            onTriggered: tileSlot._tileSettled = true
                        }
                        Component.onCompleted: {
                            if (tileSlot.belongsHere) tileSettleTimer.restart()
                        }

                        Behavior on x {
                            enabled: tileSlot._tileSettled && !Theme.reduceMotion
                            NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutQuint }
                        }
                        Behavior on y {
                            enabled: tileSlot._tileSettled && !Theme.reduceMotion
                            NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutQuint }
                        }
                        Behavior on width {
                            enabled: tileSlot._tileSettled && !Theme.reduceMotion
                            NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutQuint }
                        }
                        Behavior on height {
                            enabled: tileSlot._tileSettled && !Theme.reduceMotion
                            NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutQuint }
                        }

                        // Pencere boyutu değiştiğinde (ör. yanındaki pencere kapandığında) kareyi yenile
                        readonly property string sizeSig: tileSlot.belongsHere
                            ? (tileSlot.info.aw + "x" + tileSlot.info.ah)
                            : ""
                        onSizeSigChanged: {
                            if (tileSlot._tileSettled && tileSlot.belongsHere && previewLoader.item) {
                                resizeRecaptureTimer.restart()
                            }
                        }
                        Timer {
                            id: resizeRecaptureTimer
                            interval: 180
                            repeat: false
                            onTriggered: {
                                if (tileSlot.belongsHere && previewLoader.item) {
                                    previewLoader.item.requestCapture()
                                }
                            }
                        }

                        Rectangle {
                            id: tileBox
                            anchors.fill: parent
                            radius: StyleTokens.isSolid ? 0 : Theme.radiusSmall
                            color: Theme.surface2
                            border.width: tileSlot.tileHot ? 2 : 1
                            border.color: tileSlot.tileHot ? Theme.accent : Theme.borderSubtle
                            clip: true
                            opacity: tileSlot.isBeingDragged ? 0.24 : 1.0

                            Behavior on opacity {
                                enabled: !Theme.reduceMotion
                                NumberAnimation { duration: Theme.animFast }
                            }

                            // Yedek görünüm: önizleme henüz hazır değilse uygulama simgesi ve adı
                            Column {
                                anchors.centerIn: parent
                                spacing: 4
                                width: parent.width - 12
                                visible: !(previewLoader.item && previewLoader.item.hasFrame)

                                Image {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    width: Math.min(34, Math.max(16, Math.min(tileBox.width, tileBox.height) * 0.34))
                                    height: width
                                    source: tileSlot.belongsHere ? (tileSlot.info.icon || "") : ""
                                    visible: source.toString().length > 0
                                    smooth: true
                                    mipmap: true
                                }

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    width: parent.width
                                    horizontalAlignment: Text.AlignHCenter
                                    text: tileSlot.belongsHere ? (tileSlot.info.appName || tileSlot.info.cls || "") : ""
                                    color: Theme.textSecondary
                                    font.family: Theme.fontPanelBody
                                    font.pixelSize: Theme.fontSizeXS
                                    elide: Text.ElideRight
                                }
                            }

                            // Kalıcı ScreencopyView (yalnızca bu alana ait pencerelerde yüklenir;
                            // kapanış animasyonu boyunca aktif kalır, Loader kapanınca serbest bırakılır)
                            Loader {
                                id: previewLoader
                                anchors.fill: parent
                                anchors.margins: 1
                                active: tileSlot.belongsHere && !!tileSlot.modelData && !!tileSlot.modelData.wayland

                                sourceComponent: Item {
                                    id: previewWrap
                                    readonly property bool hasFrame: scView.hasContent
                                    property bool captureStopped: false
                                    property int retryCount: 0

                                    function requestCapture() {
                                        if (scView.captureSource && !previewWrap.captureStopped) {
                                            scView.captureFrame()
                                        }
                                    }

                                    ScreencopyView {
                                        id: scView
                                        anchors.fill: parent
                                        captureSource: (tileSlot.modelData && tileSlot.modelData.wayland)
                                            ? tileSlot.modelData.wayland
                                            : null
                                        live: false
                                        paintCursor: false
                                        visible: scView.captureSource !== null
                                        onStopped: previewWrap.captureStopped = true
                                    }

                                    // İlk kare geç gelirse bağlam hâlâ aktifken en fazla 2 kez tekrar dene
                                    Timer {
                                        id: retryTimer
                                        interval: 220
                                        repeat: true
                                        running: !scView.hasContent && !previewWrap.captureStopped && previewWrap.retryCount < 2
                                        onTriggered: {
                                            if (scView.hasContent || previewWrap.captureStopped) {
                                                running = false
                                                return
                                            }
                                            previewWrap.retryCount += 1
                                            previewWrap.requestCapture()
                                        }
                                    }
                                }
                            }

                            // Fare üzerindeyken pencere başlığı alt bandı
                            Rectangle {
                                visible: tileSlot.tileHot && !tileSlot.isBeingDragged && tileBox.height >= 44
                                anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 1 }
                                height: 22
                                color: Qt.rgba(Theme.bgDark.r, Theme.bgDark.g, Theme.bgDark.b, 0.88)
                                z: 3

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 6
                                    anchors.rightMargin: 6
                                    spacing: 5

                                    Image {
                                        Layout.preferredWidth: 12
                                        Layout.preferredHeight: 12
                                        source: tileSlot.belongsHere ? (tileSlot.info.icon || "") : ""
                                        visible: source.toString().length > 0
                                        smooth: true
                                    }

                                    Text {
                                        Layout.fillWidth: true
                                        text: tileSlot.belongsHere ? (tileSlot.info.title || tileSlot.info.appName || "") : ""
                                        color: Theme.textPrimary
                                        font.family: Theme.fontPanelBody
                                        font.pixelSize: Theme.fontSizeXS
                                        elide: Text.ElideRight
                                    }
                                }
                            }

                            // Pencere etkileşimleri
                            MouseArea {
                                id: tileMouse
                                anchors.fill: parent
                                enabled: tileSlot.belongsHere
                                hoverEnabled: true
                                preventStealing: true
                                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                                cursorShape: Qt.PointingHandCursor

                                property real downX: 0
                                property real downY: 0
                                property bool armed: false
                                property int pressedBtn: Qt.LeftButton

                                onEntered: {
                                    card.hovered = true
                                    if (card.overviewRoot && !card.overviewRoot.dragging) {
                                        card.overviewRoot.selectedIndex = card.slotIndex
                                    }
                                }
                                onExited: card.hovered = false

                                onPressed: (m) => {
                                    tileMouse.pressedBtn = m.button
                                    tileMouse.armed = (m.button === Qt.LeftButton)
                                    tileMouse.downX = m.x
                                    tileMouse.downY = m.y
                                }

                                onPositionChanged: (m) => {
                                    if (!tileMouse.armed || !card.overviewRoot || !tileSlot.belongsHere) return
                                    if (!card.overviewRoot.dragging) {
                                        if (Math.abs(m.x - tileMouse.downX) + Math.abs(m.y - tileMouse.downY) < 8) return
                                        card.overviewRoot.startDrag(
                                            tileSlot.addr,
                                            card.wsId,
                                            tileSlot.modelData ? tileSlot.modelData.wayland : null,
                                            tileSlot.info.title || tileSlot.info.appName || ""
                                        )
                                    }
                                    var pt = tileMouse.mapToItem(card.overviewRoot, m.x, m.y)
                                    card.overviewRoot.updateDrag(pt.x, pt.y)
                                }

                                onReleased: {
                                    if (card.overviewRoot && card.overviewRoot.dragging) {
                                        card.overviewRoot.commitDrop()
                                        card.overviewRoot.endDrag()
                                    } else if (tileMouse.pressedBtn === Qt.MiddleButton) {
                                        OverviewState.closeWindow(tileSlot.addr)
                                    } else if (tileMouse.pressedBtn === Qt.RightButton) {
                                        OverviewState.switchWorkspace(card.wsId)
                                    } else if (tileMouse.armed) {
                                        OverviewState.focusWindow(tileSlot.addr)
                                    }
                                    tileMouse.armed = false
                                }

                                onCanceled: {
                                    if (card.overviewRoot) card.overviewRoot.endDrag()
                                    tileMouse.armed = false
                                }
                            }

                            // Hover kapatma düğmesi (artık başlık rozetiyle sıfır çakışma)
                            Rectangle {
                                id: closeBtn
                                visible: tileSlot.tileHot && !(card.overviewRoot && card.overviewRoot.dragging)
                                anchors { top: parent.top; right: parent.right; margins: 4 }
                                width: 20
                                height: 20
                                radius: StyleTokens.isSolid ? 0 : Theme.radiusSmall
                                color: closeMouse.containsMouse
                                    ? Theme.danger
                                    : Qt.rgba(Theme.bgDark.r, Theme.bgDark.g, Theme.bgDark.b, 0.86)
                                border.width: 1
                                border.color: closeMouse.containsMouse ? Theme.danger : Theme.borderSubtle
                                z: 6

                                Text {
                                    anchors.centerIn: parent
                                    text: Theme.closeGlyph
                                    color: Theme.textPrimary
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.fontSizeXS
                                    font.bold: true
                                }

                                MouseArea {
                                    id: closeMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: OverviewState.closeWindow(tileSlot.addr)
                                }
                            }
                        }
                    }
                }
            }
        }

        // ── Yeni Çalışma Alanı (+) kartı ──────────────────────────────
        Item {
            anchors.fill: parent
            visible: card.isAddCard

            Column {
                anchors.centerIn: parent
                spacing: 8

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "+"
                    color: card.highlighted ? Theme.accent : Theme.textSecondary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontPx(28)
                    font.weight: Font.Light
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    readonly property int nextId: OverviewState.nextFreeWorkspaceId()
                    text: StyleTokens.uppercaseLabels
                        ? (I18n.t("YENİ ALAN ", "NEW SPACE ") + (nextId < 10 ? ("0" + nextId) : nextId))
                        : (I18n.t("Yeni Alan ", "New Space ") + nextId)
                    color: card.highlighted ? Theme.textPrimary : Theme.textMuted
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeSmall
                    font.letterSpacing: StyleTokens.isSolid ? 1.2 : 0.2
                }
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onEntered: {
                    card.hovered = true
                    if (card.overviewRoot && !card.overviewRoot.dragging) {
                        card.overviewRoot.selectedIndex = card.slotIndex
                    }
                }
                onExited: card.hovered = false
                onClicked: OverviewState.switchWorkspace(OverviewState.nextFreeWorkspaceId())
            }
        }
    }
}
