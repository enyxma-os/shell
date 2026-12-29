import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "../../services"
import "../../widgets"

/**
 * ProfileTab — Enyxma OS hafif Sistem Dosyasi ve Kimlik acilis sayfasi.
 *
 * Mevcut singleton servislerden beslenir; sifir yeni arka plan sureci,
 * kapaliyken LazyLoader ile 0 KB bellek tuketimi.
 */
Flickable {
    id: root
    contentWidth: width
    contentHeight: outerCol.implicitHeight + 24
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    readonly property int r: StyleTokens.isSolid ? 0 : Theme.radiusSmall
    readonly property string userName: Quickshell.env("USER") || "user"
    readonly property string facePath: (Quickshell.env("HOME") || "") + "/.face"
    property bool hasFace: false

    FileView {
        path: root.facePath
        printErrors: false
        blockLoading: false
        onLoaded: root.hasFace = true
        onLoadFailed: root.hasFace = false
    }

    Column {
        id: outerCol
        width: Math.min(root.width, 960)
        x: Math.max(0, Math.floor((root.width - width) / 2))
        spacing: 20

        // ── 1. Ust Kimlik ────────────────────────────────────────────
        RowLayout {
            width: parent.width
            spacing: 16

            Column {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                spacing: 4

                Text {
                    text: "ENYXMA OS // " + I18n.upper(StyleTokens.profileLabel) + " · " + I18n.upper(ColorPalette.activePaletteName(I18n.isEn))
                    color: Theme.accent
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                    font.bold: true
                    font.letterSpacing: 1.4
                }

                Text {
                    text: root.userName
                    color: Theme.textPrimary
                    font.family: Theme.fontDisplay
                    font.pixelSize: Theme.fontPx(34)
                    font.bold: true
                    elide: Text.ElideRight
                    width: parent.width
                }

                Text {
                    text: "@" + SettingsState.nixosHost + "  ·  " + SettingsState.nixosVersion + (SettingsState.isNixos ? (" · #" + SettingsState.nixosGeneration) : "")
                    color: Theme.textSecondary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                    elide: Text.ElideRight
                    width: parent.width
                }
            }

            // Profil avatari (~/.face varsa onu, yoksa saf QML Enyxma amblemini gosterir)
            Rectangle {
                width: 80
                height: 80
                radius: StyleTokens.isSolid ? 0 : 14
                color: Theme.surface1
                border.color: Theme.accent
                border.width: 1
                clip: true

                Image {
                    id: faceImg
                    anchors.fill: parent
                    source: root.hasFace ? ("file://" + root.facePath) : ""
                    fillMode: Image.PreserveAspectCrop
                    visible: root.hasFace && status === Image.Ready
                }

                Column {
                    anchors.centerIn: parent
                    visible: faceImg.status !== Image.Ready
                    spacing: 2

                    EnyxmaGlyph {
                        anchors.horizontalCenter: parent.horizontalCenter
                        glyph: SettingsState.brandMark
                        tint: Theme.accent
                        size: Theme.fontPx(28)
                        strokeWidth: 1.9
                        sharp: StyleTokens.isSolid
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "ENYXMA"
                        color: Theme.textSecondary
                        font.family: Theme.fontDisplay
                        font.pixelSize: Theme.fontSizeXS
                        font.bold: true
                        font.letterSpacing: 1.2
                    }
                }
            }
        }

        Rectangle { width: parent.width; height: 1; color: Theme.borderSubtle; opacity: 0.22 }

        // ── 2. Kutusuz Canli Telemetri ───────────────────────────────
        RowLayout {
            width: parent.width
            spacing: 16

            Repeater {
                model: [
                    { label: "CPU", value: I18n.pct(PerformanceState.cpuPercent), sub: PerformanceState.cpuModel },
                    { label: I18n.t("BELLEK", "MEMORY"), value: I18n.pct(PerformanceState.memPercent), sub: PerformanceState.memUsedGiB.toFixed(1) + " / " + PerformanceState.memTotalGiB.toFixed(1) + " GiB" },
                    { label: I18n.t("DEPOLAMA", "STORAGE"), value: I18n.pct(StorageState.rootPercent), sub: StorageState.rootMount + " · " + StorageState.rootUsedGiB.toFixed(0) + " GiB" },
                    { label: I18n.t("EKRAN SÜRESİ", "SCREEN TIME"), value: ScreenTimeState.fmtCompact(ScreenTimeState.activeToday), sub: I18n.t("Bugün aktif", "Active today") }
                ]
                delegate: Column {
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    Layout.minimumWidth: 0
                    clip: true
                    spacing: 2

                    Text { text: modelData.label; color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true; font.letterSpacing: 0.8 }
                    Text { text: modelData.value; color: Theme.textPrimary; font.family: Theme.fontDisplay; font.pixelSize: Theme.fontPx(24); font.bold: true }
                    Text { width: parent.width; text: modelData.sub; color: Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; elide: Text.ElideRight }
                }
            }
        }

        Rectangle { width: parent.width; height: 1; color: Theme.borderSubtle; opacity: 0.22 }

        // ── 3. Teknik Sistem Kimligi (Cercevesiz Temiz Satirlar) ─────
        Column {
            width: parent.width
            spacing: 0

            Repeater {
                model: [
                    { k: I18n.t("EKRAN KARTI", "GPU"),          v: PerformanceState.gpuModel },
                    { k: I18n.t("ÇÖZÜNÜRLÜK", "DISPLAY"),       v: (SettingsState.monitors.length > 0) ? (SettingsState.monitors[0].name + " · " + SettingsState.monitors[0].width + "×" + SettingsState.monitors[0].height + " @ " + Math.round(SettingsState.monitors[0].refreshRate) + "Hz · " + Number(SettingsState.monitors[0].scale).toFixed(2) + "x") : "—" },
                    { k: I18n.t("KOMPOZİTÖR", "COMPOSITOR"),    v: Quickshell.env("XDG_CURRENT_DESKTOP") || "Hyprland" },
                    { k: I18n.t("ÇEKİRDEK", "KERNEL"),          v: SettingsState.nixosKernel },
                    { k: I18n.t("AĞ", "NETWORK"),               v: NetworkState.isConnected ? ((NetworkState.ssid || NetworkState.connectionName || I18n.t("Bağlı", "Connected")) + " · " + NetworkState.ipAddress) : I18n.t("Çevrimdışı", "Offline") },
                    { k: I18n.t("SİSTEM AÇIK SÜRESİ", "UPTIME"), v: ScreenTimeState.uptimeSeconds > 0 ? ScreenTimeState.fmtCompact(ScreenTimeState.uptimeSeconds) : "—" }
                ]
                delegate: Item {
                    required property var modelData
                    width: parent.width
                    height: 34

                    RowLayout {
                        anchors.fill: parent
                        Text { text: modelData.k; color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true; Layout.preferredWidth: 160 }
                        Text { text: modelData.v; color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; Layout.fillWidth: true; horizontalAlignment: Text.AlignRight; elide: Text.ElideRight }
                    }

                    Rectangle {
                        anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
                        height: 1; color: Theme.borderSubtle; opacity: 0.18
                    }
                }
            }
        }

        // ── 4. Canli Tema Renk Paleti Seridi ─────────────────────────
        Column {
            width: parent.width
            spacing: 6

            Text {
                text: I18n.t("AKTİF TEMA PALETİ", "ACTIVE THEME PALETTE")
                color: Theme.textMuted
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeXS
                font.bold: true
                font.letterSpacing: 0.8
            }

            Row {
                spacing: 4
                Repeater {
                    model: [Theme.bgDark, Theme.surface1, Theme.surfaceActive, Theme.textSecondary, Theme.textPrimary].concat(Theme.chartPalette)
                    delegate: Rectangle {
                        required property color modelData
                        width: 28
                        height: 12
                        radius: StyleTokens.isSolid ? 0 : 3
                        color: modelData
                        border.color: Qt.rgba(Theme.borderSubtle.r, Theme.borderSubtle.g, Theme.borderSubtle.b, 0.5)
                        border.width: 1
                    }
                }
            }
        }
    }
}
