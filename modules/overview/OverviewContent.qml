import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import Quickshell.Wayland
import "../../services"

/**
 * OverviewContent — Enyxma OS Çalışma Alanı ve Pencere Kuşbakışı ana sahnesi.
 *
 * Klavye:
 *   Tab / Oklar / HJKL : kartlar arasında gezin
 *   1..9               : ilgili çalışma alanına anında geç
 *   M                  : özel çalışma alanını (magic) aç / kapat
 *   Enter / Space      : seçili çalışma alanına gir
 *   Esc                : kuşbakışını kapat
 */
FocusScope {
    id: root
    anchors.fill: parent
    focus: true

    property var screenObj: null

    // Aktif monitörün mantıksal en/boy oranı
    readonly property var monObj: root.screenObj ? Hyprland.monitorFor(root.screenObj) : null
    readonly property real monScale: (root.monObj && root.monObj.scale > 0) ? root.monObj.scale : 1.0
    readonly property real monLW: (root.monObj && root.monObj.width > 0)
        ? (root.monObj.width / root.monScale)
        : (root.width > 0 ? root.width : 1920)
    readonly property real monLH: (root.monObj && root.monObj.height > 0)
        ? (root.monObj.height / root.monScale)
        : (root.height > 0 ? root.height : 1080)
    readonly property real aspect: Math.max(0.42, Math.min(0.85, root.monLH / Math.max(1, root.monLW)))

    // Gösterilecek kartlar: tüm temel + dolu çalışma alanları + bir adet "+" yeni alan kartı
    readonly property var slots: {
        var _rev = OverviewState.revision
        var base = HyprlandState.workspaceSlots || []
        var out = []
        for (var i = 0; i < base.length; i++) {
            var id = base[i] ? base[i].id : 0
            if (id > 0) out.push({ wsId: id, isAdd: false })
        }
        out.push({ wsId: -1, isAdd: true })
        return out
    }

    property int selectedIndex: 0
    property bool _layoutSettled: false

    Timer {
        interval: 60
        running: true
        repeat: false
        onTriggered: root._layoutSettled = true
    }

    Component.onCompleted: {
        var cur = HyprlandState.focusedWorkspaceId
        for (var i = 0; i < root.slots.length; i++) {
            if (!root.slots[i].isAdd && root.slots[i].wsId === cur) {
                root.selectedIndex = i
                break
            }
        }
        root.forceActiveFocus()
    }

    // Dinamik ızgara yerleşimi (taşma olmadan en dengeli ve büyük kart boyutu;
    // tek kartlı yetim son satırları önler ve 28 px kart başlığını orana ekler)
    readonly property real gridGap: StyleTokens.isSolid ? 14 : 18
    readonly property int cardHeaderH: 28
    readonly property real availW: Math.max(320, gridHost.width)
    readonly property real availH: Math.max(200, gridHost.height)

    readonly property var gridLayout: {
        var n = root.slots.length
        if (n <= 0) return { cols: 1, rows: 1, cardW: 320, cardH: 208, contentWidth: 760, items: [] }

        var bestCols = 1
        var bestW = 0
        var bestH = 0
        var bestScore = -1e9
        var maxCols = Math.min(n, 4)

        for (var c = 1; c <= maxCols; c++) {
            var r = Math.ceil(n / c)
            var maxWByWidth = (root.availW - (c - 1) * root.gridGap) / c
            var maxHByHeight = (root.availH - (r - 1) * root.gridGap) / r
            var maxStageH = Math.max(80, maxHByHeight - root.cardHeaderH)
            var cw = Math.min(maxWByWidth, maxStageH / root.aspect, 620)
            var ch = cw * root.aspect + root.cardHeaderH
            var rem = n % c
            var hasOrphan = (r > 1 && rem === 1)
            var score = cw - (hasOrphan ? 75 : 0) - r * 14
            if (score > bestScore) {
                bestScore = score
                bestW = cw
                bestH = ch
                bestCols = c
            }
        }

        var rows = Math.ceil(n / bestCols)
        var totalH = rows * bestH + Math.max(0, rows - 1) * root.gridGap
        var y0 = Math.max(0, (root.availH - totalH) / 2)
        var items = []
        var widestRowW = 0

        for (var row = 0; row < rows; row++) {
            var start = row * bestCols
            var end = Math.min(n, start + bestCols)
            var rowCount = end - start
            var rowW = rowCount * bestW + Math.max(0, rowCount - 1) * root.gridGap
            if (rowW > widestRowW) widestRowW = rowW
            var x0 = Math.max(0, (root.availW - rowW) / 2)
            var yy = y0 + row * (bestH + root.gridGap)

            for (var col = 0; col < rowCount; col++) {
                items[start + col] = {
                    x: Math.round(x0 + col * (bestW + root.gridGap)),
                    y: Math.round(yy),
                    w: Math.round(bestW),
                    h: Math.round(bestH)
                }
            }
        }

        var headerW = Math.min(root.availW, Math.max(640, Math.round(widestRowW)))
        return { cols: bestCols, rows: rows, cardW: bestW, cardH: bestH, contentWidth: headerW, items: items }
    }

    function stepSelection(delta) {
        var n = root.slots.length
        if (n <= 0) return
        root.selectedIndex = ((root.selectedIndex + delta) % n + n) % n
    }

    function activateSelected() {
        if (root.selectedIndex < 0 || root.selectedIndex >= root.slots.length) return
        var slot = root.slots[root.selectedIndex]
        if (slot.isAdd) {
            OverviewState.switchWorkspace(OverviewState.nextFreeWorkspaceId())
        } else {
            OverviewState.switchWorkspace(slot.wsId)
        }
    }

    // ── Sürükle-bırak durumu ──────────────────────────────────────────
    readonly property int noWs: -999
    property bool dragging: false
    property string dragAddr: ""
    property string dragTitle: ""
    property int dragSrcWs: noWs
    property int dragTargetWs: noWs
    property var dragWayland: null
    property real dragX: 0
    property real dragY: 0

    function startDrag(addr, srcWs, wl, title) {
        root.dragging = true
        root.dragAddr = addr
        root.dragSrcWs = srcWs
        root.dragTargetWs = root.noWs
        root.dragWayland = wl
        root.dragTitle = title
    }

    function updateDrag(rx, ry) {
        root.dragX = rx
        root.dragY = ry
        var lx = rx - gridHost.x
        var ly = ry - gridHost.y
        var items = root.gridLayout.items
        var hit = root.noWs
        for (var i = 0; i < root.slots.length; i++) {
            var b = items[i]
            if (b && lx >= b.x && lx <= b.x + b.w && ly >= b.y && ly <= b.y + b.h) {
                var slot = root.slots[i]
                hit = slot.isAdd ? OverviewState.nextFreeWorkspaceId() : slot.wsId
                break
            }
        }
        root.dragTargetWs = hit
    }

    function commitDrop() {
        if (root.dragTargetWs !== root.noWs && root.dragTargetWs !== root.dragSrcWs && root.dragAddr.length > 0) {
            OverviewState.moveWindowToWorkspace(root.dragAddr, root.dragTargetWs)
        }
    }

    function endDrag() {
        root.dragging = false
        root.dragAddr = ""
        root.dragTitle = ""
        root.dragSrcWs = root.noWs
        root.dragTargetWs = root.noWs
        root.dragWayland = null
    }

    // Klavye kısayolları
    Keys.onPressed: (e) => {
        var shift = (e.modifiers & Qt.ShiftModifier) !== 0
        if (e.key === Qt.Key_Escape) {
            OverviewState.close()
            e.accepted = true
        } else if (e.key === Qt.Key_Tab) {
            root.stepSelection(shift ? -1 : 1)
            e.accepted = true
        } else if (e.key === Qt.Key_Backtab || e.key === Qt.Key_Left || e.key === Qt.Key_H) {
            root.stepSelection(-1)
            e.accepted = true
        } else if (e.key === Qt.Key_Right || e.key === Qt.Key_L) {
            root.stepSelection(1)
            e.accepted = true
        } else if (e.key === Qt.Key_Down || e.key === Qt.Key_J) {
            root.stepSelection(root.gridLayout.cols)
            e.accepted = true
        } else if (e.key === Qt.Key_Up || e.key === Qt.Key_K) {
            root.stepSelection(-root.gridLayout.cols)
            e.accepted = true
        } else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) {
            root.activateSelected()
            e.accepted = true
        } else if (e.key === Qt.Key_M) {
            OverviewState.toggleMagic()
            e.accepted = true
        } else if (e.key >= Qt.Key_1 && e.key <= Qt.Key_9) {
            var num = e.key - Qt.Key_0
            OverviewState.switchWorkspace(num)
            e.accepted = true
        }
    }

    // Fare tekerleği ile kart seçimi
    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: (w) => {
            if (w.angleDelta.y === 0) return
            root.stepSelection(w.angleDelta.y < 0 ? 1 : -1)
        }
    }

    // ── Üst Başlık Şeridi (ızgara genişliğine hizalı) ─────────────────
    Item {
        id: headerBar
        anchors {
            top: parent.top
            horizontalCenter: parent.horizontalCenter
            topMargin: Theme.barHeight + Theme.barMarginTop + 24
        }
        width: root.gridLayout.contentWidth
        height: 40

        RowLayout {
            anchors.fill: parent
            spacing: Theme.spacingMedium

            Row {
                spacing: 10
                Layout.alignment: Qt.AlignVCenter

                Rectangle {
                    width: 4
                    height: 18
                    radius: StyleTokens.isSolid ? 0 : 2
                    color: Theme.accent
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    text: StyleTokens.uppercaseLabels
                        ? I18n.t("ÇALIŞMA ALANLARI", "WORKSPACES")
                        : I18n.t("Çalışma Alanları", "Workspaces")
                    color: Theme.textPrimary
                    font.family: Theme.fontDisplay
                    font.pixelSize: StyleTokens.isSolid ? Theme.fontPx(14) : Theme.fontSizeLarge
                    font.bold: true
                    font.letterSpacing: StyleTokens.isSolid ? 2.0 : 0.3
                    anchors.verticalCenter: parent.verticalCenter
                }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: statsText.implicitWidth + 14
                    height: 22
                    radius: StyleTokens.isSolid ? 0 : Theme.radiusSmall
                    color: Theme.surface1
                    border.width: 1
                    border.color: Theme.borderSubtle

                    Text {
                        id: statsText
                        anchors.centerIn: parent
                        readonly property int wsCount: Math.max(0, root.slots.length - 1)
                        readonly property int winCount: OverviewState.totalNormalWindows()
                        text: wsCount + " " + I18n.t("alan", "spaces") + " · " + winCount + " " + I18n.t("pencere", "windows")
                        color: Theme.textSecondary
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeSmall
                    }
                }
            }

            Item { Layout.fillWidth: true }

            // Özel Magic çalışma alanı kısayolu (pencere varsa görünür)
            Rectangle {
                visible: HyprlandState.magicWindowCount > 0 || HyprlandState.magicActive
                Layout.preferredWidth: magicRow.implicitWidth + 18
                Layout.preferredHeight: 30
                radius: Theme.radiusButton
                color: magicMouse.containsMouse ? Theme.surfaceActive : Theme.surface1
                border.width: 1
                border.color: Theme.accent

                Row {
                    id: magicRow
                    anchors.centerIn: parent
                    spacing: 6

                    Text {
                        text: "✦"
                        color: Theme.accent
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                    }

                    Text {
                        text: StyleTokens.uppercaseLabels
                            ? ("MAGIC · " + HyprlandState.magicWindowCount)
                            : ("Magic · " + HyprlandState.magicWindowCount)
                        color: Theme.textPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeSmall
                        font.bold: true
                    }
                }

                MouseArea {
                    id: magicMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: OverviewState.toggleMagic()
                }
            }

            // Kapatma düğmesi
            Rectangle {
                Layout.preferredWidth: 30
                Layout.preferredHeight: 30
                radius: Theme.radiusButton
                color: closeAllMouse.containsMouse ? Theme.surfaceActive : Theme.surface1
                border.width: 1
                border.color: closeAllMouse.containsMouse ? Theme.borderFocus : Theme.borderSubtle

                Text {
                    anchors.centerIn: parent
                    text: Theme.closeGlyph
                    color: closeAllMouse.containsMouse ? Theme.textPrimary : Theme.textSecondary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeNormal
                    font.bold: true
                }

                MouseArea {
                    id: closeAllMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: OverviewState.close()
                }
            }
        }
    }

    // ── Çalışma Alanı Izgarası ────────────────────────────────────────
    Item {
        id: gridHost
        anchors {
            top: headerBar.bottom
            bottom: footerBar.top
            left: parent.left
            right: parent.right
            topMargin: 22
            bottomMargin: 22
            leftMargin: 48
            rightMargin: 48
        }

        Repeater {
            model: root.slots

            delegate: OverviewWorkspaceCard {
                id: wsCard
                required property var modelData
                required property int index
                readonly property var box: root.gridLayout.items[wsCard.index] || ({ x: 0, y: 0, w: 280, h: 160 })

                overviewRoot: root
                wsId: wsCard.modelData.wsId
                slotIndex: wsCard.index
                isAddCard: wsCard.modelData.isAdd === true
                isSelected: root.selectedIndex === wsCard.index

                x: wsCard.box.x
                y: wsCard.box.y
                width: wsCard.box.w
                height: wsCard.box.h

                Behavior on x {
                    enabled: root._layoutSettled && !Theme.reduceMotion
                    NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutQuint }
                }
                Behavior on y {
                    enabled: root._layoutSettled && !Theme.reduceMotion
                    NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutQuint }
                }
            }
        }
    }

    // ── Alt Kısayol İpucu Bandı ───────────────────────────────────────
    Item {
        id: footerBar
        anchors {
            bottom: parent.bottom
            left: parent.left
            right: parent.right
            bottomMargin: 24
            leftMargin: 48
            rightMargin: 48
        }
        height: 28

        Rectangle {
            anchors.centerIn: parent
            width: hintText.implicitWidth + 24
            height: 26
            radius: StyleTokens.isSolid ? 0 : Theme.radiusPill
            color: Qt.rgba(Theme.bgPanel.r, Theme.bgPanel.g, Theme.bgPanel.b, 0.85)
            border.width: 1
            border.color: Theme.borderSubtle

            Text {
                id: hintText
                anchors.centerIn: parent
                text: I18n.t(
                    "TAB / OK  GEZİN   ·   1-9  ATLA   ·   SÜRÜKLE  TAŞI   ·   ORTA TIK  KAPAT   ·   ENTER  GİT   ·   ESC  KAPAT",
                    "TAB / ARROWS  NAVIGATE   ·   1-9  JUMP   ·   DRAG  MOVE   ·   MID-CLICK  CLOSE   ·   ENTER  GO   ·   ESC  CLOSE"
                )
                color: Theme.textSecondary
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeXS
                font.letterSpacing: StyleTokens.isSolid ? 1.1 : 0.3
            }
        }
    }

    // ── Sürüklenen Pencere Hayalet Önizlemesi ─────────────────────────
    Rectangle {
        id: dragGhost
        visible: root.dragging
        z: 100
        width: 180
        height: Math.round(180 * root.aspect)
        x: root.dragX - width / 2
        y: root.dragY - height / 2
        radius: Theme.radiusCard
        color: Theme.bgPanel
        border.width: 2
        border.color: Theme.accent
        clip: true

        ScreencopyView {
            anchors.fill: parent
            anchors.margins: 2
            captureSource: root.dragWayland
            live: false
            paintCursor: false
            visible: root.dragWayland !== null
        }

        Rectangle {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 2 }
            height: 20
            color: Qt.rgba(Theme.bgDark.r, Theme.bgDark.g, Theme.bgDark.b, 0.88)

            Text {
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                verticalAlignment: Text.AlignVCenter
                text: root.dragTitle
                color: Theme.textPrimary
                font.family: Theme.fontPanelBody
                font.pixelSize: Theme.fontSizeXS
                elide: Text.ElideRight
            }
        }
    }
}
