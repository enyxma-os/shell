import QtQuick
import QtQuick.Shapes

/**
 * EnyxmaGlyph — Font bagimsiz, GPU vektorlu Orhun / Gokturk damga ve marka ikonu.
 *
 * Hicbir harici Unicode fontuna (Noto Sans Old Turkic vb.) ihtiyac duymaz;
 * NixOS, Fedora ve Arch uzerinde her boyutta keskin cizilir.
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

    readonly property real vb: 24

    readonly property var paths: ({
        // ── Ana Marka Damgalari ──────────────────────────────────────
        // Enyxma Orhun Damgasi (dikey omurga + keskin E/X runik kanatlar)
        "tamga":  "M12 3V21 M6 7L12 12L18 7 M6 17L12 12L18 17 M6 5V9 M18 15V19",
        // Saf Orhun T / Tengri Damgasi
        "tengri": "M12 4V20 M6 9L12 4L18 9 M7 15H17",
        // Minimalist Dort Uclu Yildiz
        "spark":  "M12 3L14.5 9.5L21 12L14.5 14.5L12 21L9.5 14.5L3 12L9.5 9.5Z",

        // ── Calisma Alani Gokturk Damgalari (1..10) ──────────────────
        "ws1": "M16 4V20 M8 10L16 4 M8 16L16 10",
        "ws2": "M12 4V20 M12 8L18 4 M12 14L6 10",
        "ws3": "M7 5V19 M17 5V19 M7 12H17 M12 5V12",
        "ws4": "M12 4V20 M6 12L12 4L18 12 M7 18H17",
        "ws5": "M12 4V20 M6 8L12 12L18 8 M6 16L12 12L18 16",
        "ws6": "M7 6V16L12 20L17 16V6",
        "ws7": "M8 4V20 M8 12L16 5 M8 12L16 19",
        "ws8": "M8 4V20 M16 4V20 M8 9L16 15",
        "ws9": "M12 4V20 M6 9L12 4L18 9 M7 15H17",
        "ws0": "M6 6H18L6 18H18 M12 6V18"
    })

    readonly property string svgPath: paths[glyph] !== undefined ? paths[glyph] : paths["tamga"]

    Shape {
        anchors.centerIn: parent
        width: root.vb
        height: root.vb
        scale: root.size / root.vb
        preferredRendererType: Shape.CurveRenderer
        antialiasing: true

        ShapePath {
            strokeColor: root.tint
            strokeWidth: root.strokeWidth
            fillColor: root.glyph === "spark" ? root.tint : "transparent"
            capStyle: root.sharp ? ShapePath.SquareCap : ShapePath.RoundCap
            joinStyle: root.sharp ? ShapePath.MiterJoin : ShapePath.RoundJoin
            PathSvg { path: root.svgPath }
        }
    }
}
