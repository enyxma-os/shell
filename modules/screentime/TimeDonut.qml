import QtQuick
import "../../services"

/**
 * TimeDonut — Enyxma Time için hafif, saf Qt Canvas halka grafik.
 * Dış bağımlılık yok; renkler Theme.chartPalette üzerinden tema uyumlu okunur.
 */
Item {
    id: root

    property var items: []
    property int totalSeconds: 0
    property string centerTitle: ""
    property string centerValue: ""

    implicitWidth: 128
    implicitHeight: 128

    onItemsChanged: canvas.requestPaint()
    onTotalSecondsChanged: canvas.requestPaint()

    Connections {
        target: Theme
        function onAccentChanged() { canvas.requestPaint() }
        function onStyleProfileChanged() { canvas.requestPaint() }
    }

    Canvas {
        id: canvas
        anchors.fill: parent
        antialiasing: true

        onPaint: {
            const ctx = getContext("2d")
            ctx.reset()

            const cx = width / 2
            const cy = height / 2
            const lineW = 14
            const r = Math.min(cx, cy) - lineW / 2 - 2

            // Zemin halkası
            ctx.beginPath()
            ctx.arc(cx, cy, r, 0, Math.PI * 2, false)
            ctx.lineWidth = lineW
            ctx.strokeStyle = Qt.rgba(Theme.textMuted.r, Theme.textMuted.g, Theme.textMuted.b, 0.25)
            ctx.stroke()

            const list = root.items || []
            const total = Math.max(1, root.totalSeconds)
            if (list.length === 0 || root.totalSeconds <= 0) return

            const palette = Theme.chartPalette
            const gap = list.length > 1 ? 0.04 : 0
            let angle = -Math.PI / 2

            for (let i = 0; i < list.length; i++) {
                const frac = Math.max(0, (list[i].seconds || 0) / total)
                const sweep = Math.max(0.03, frac * Math.PI * 2 - gap)
                ctx.beginPath()
                ctx.arc(cx, cy, r, angle, angle + sweep, false)
                ctx.lineWidth = lineW
                ctx.lineCap = "butt"
                ctx.strokeStyle = palette[i % palette.length]
                ctx.stroke()
                angle += sweep + gap
            }
        }
    }

    Column {
        anchors.centerIn: parent
        spacing: 2

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.centerTitle
            color: Theme.textMuted
            font.family: Theme.fontMono
            font.pixelSize: Theme.fontSizeXS
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.centerValue
            color: Theme.textPrimary
            font.family: Theme.fontMono
            font.pixelSize: Theme.fontSizeNormal
            font.bold: true
        }
    }
}
