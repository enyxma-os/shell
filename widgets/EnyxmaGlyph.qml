import QtQuick

/**
 * EnyxmaGlyph — Font bagimsiz, kararli 2D Canvas vektor Orhun / Gokturk damga ikonu.
 *
 * QtQuick.Shapes CurveRenderer'in dinamik strokeWidth/scale degisimlerindeki GPU
 * bozulma hatasini tamamen ortadan kaldirir; harici Unicode fontu veya qtsvg
 * eklentisi gerektirmez, NixOS/Fedora/Arch uzerinde her boyutta keskin cizilir.
 */
Item {
    id: root

    property string glyph: "tamga"
    property color tint: "#e2e8f0"
    property real size: 16
    property real strokeWidth: 2.0
    property bool sharp: true

    implicitWidth: size
    implicitHeight: size

    // Her damga 24x24 izgarada [x0, y0, x1, y1, ...] coklu cizgi segmentlerinden olusur
    readonly property var strokes: ({
        // ── Ana Marka Damgalari ──────────────────────────────────────
        "tamga":  [
            [12, 3, 12, 21],
            [6, 7, 12, 12, 18, 7],
            [6, 17, 12, 12, 18, 17],
            [6, 5, 6, 9],
            [18, 15, 18, 19]
        ],
        "tengri": [
            [12, 4, 12, 20],
            [6, 9, 12, 4, 18, 9],
            [7, 15, 17, 15]
        ],
        "spark":  [
            [12, 3, 14.5, 9.5, 21, 12, 14.5, 14.5, 12, 21, 9.5, 14.5, 3, 12, 9.5, 9.5, 12, 3]
        ],

        // ── Calisma Alani Gokturk Damgalari (1..10) ──────────────────
        "ws1": [ [16, 4, 16, 20], [8, 10, 16, 4], [8, 16, 16, 10] ],
        "ws2": [ [12, 4, 12, 20], [12, 8, 18, 4], [12, 14, 6, 10] ],
        "ws3": [ [7, 5, 7, 19], [17, 5, 17, 19], [7, 12, 17, 12], [12, 5, 12, 12] ],
        "ws4": [ [12, 4, 12, 20], [6, 12, 12, 4, 18, 12], [7, 18, 17, 18] ],
        "ws5": [ [12, 4, 12, 20], [6, 8, 12, 12, 18, 8], [6, 16, 12, 12, 18, 16] ],
        "ws6": [ [7, 6, 7, 16, 12, 20, 17, 16, 17, 6] ],
        "ws7": [ [8, 4, 8, 20], [8, 12, 16, 5], [8, 12, 16, 19] ],
        "ws8": [ [8, 4, 8, 20], [16, 4, 16, 20], [8, 9, 16, 15] ],
        "ws9": [ [12, 4, 12, 20], [6, 9, 12, 4, 18, 9], [7, 15, 17, 15] ],
        "ws0": [ [6, 6, 18, 6, 6, 18, 18, 18], [12, 6, 12, 18] ]
    })

    onGlyphChanged: canvas.requestPaint()
    onTintChanged: canvas.requestPaint()
    onSizeChanged: canvas.requestPaint()
    onStrokeWidthChanged: canvas.requestPaint()
    onSharpChanged: canvas.requestPaint()
    onVisibleChanged: if (visible) canvas.requestPaint()

    Canvas {
        id: canvas
        anchors.centerIn: parent
        width: Math.max(1, Math.round(root.size))
        height: Math.max(1, Math.round(root.size))
        antialiasing: true
        smooth: true

        onPaint: {
            var ctx = getContext("2d")
            ctx.setTransform(1, 0, 0, 1, 0, 0)
            ctx.clearRect(0, 0, width, height)

            var s = width / 24.0
            ctx.scale(s, s)

            var segs = root.strokes[root.glyph] || root.strokes["tamga"]
            ctx.strokeStyle = root.tint
            ctx.fillStyle = root.tint
            ctx.lineWidth = root.strokeWidth
            ctx.lineCap = root.sharp ? "square" : "round"
            ctx.lineJoin = root.sharp ? "miter" : "round"
            ctx.miterLimit = 4

            ctx.beginPath()
            for (var i = 0; i < segs.length; i++) {
                var pts = segs[i]
                if (pts.length < 4) continue
                ctx.moveTo(pts[0], pts[1])
                for (var j = 2; j < pts.length; j += 2) {
                    ctx.lineTo(pts[j], pts[j + 1])
                }
            }

            if (root.glyph === "spark") {
                ctx.closePath()
                ctx.fill()
            } else {
                ctx.stroke()
            }
        }
    }
}
