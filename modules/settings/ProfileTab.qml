import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../services"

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

    readonly property int r: Theme.isGotham ? 0 : Theme.radiusSmall
    readonly property string userName: Quickshell.env("USER") || "user"
    readonly property string facePath: (Quickshell.env("HOME") || "") + "/.face"

    Column {
        id: outerCol
        width: Math.min(root.width, 960)
        x: Math.max(0, Math.floor((root.width - width) / 2))
        spacing: 20

        // ── 1. Ust Kimlik ve Hizli Eylemler ──────────────────────────
        RowLayout {
            width: parent.width
            spacing: 16

            Column {
                Layout.fillWidth: true
                spacing: 4

                Text {
                    text: "ENYXMA OS // " + (Theme.isGotham ? "GOTHAM 2.0" : I18n.t("DİNAMİK MATUGEN", "DYNAMIC MATUGEN"))
                    color: Theme.accent
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                    font.bold: true
                    font.letterSpacing: 1.4
                }

                Text {
                    text: root.userName
                    color: Theme.textPrimary
                    font.family: Theme.fontDisplay
                    font.pixelSize: 34
                    font.bold: true
                    elide: Text.ElideRight
                    width: parent.width
                }

                Text {
                    text: "@" + SettingsState.nixosHost + "  ·  " + SettingsState.nixosVersion + (SettingsState.isNixos ? (" · #" + SettingsState.nixosGeneration) : "")
                    color: Theme.textSecondary
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    elide: Text.ElideRight
                    width: parent.width
                }
            }

            // Profil avatari (~/.face varsa onu, yoksa saf QML Enyxma amblemini gosterir)
            Rectangle {
                width: 84
                height: 84
                radius: Theme.isGotham ? 0 : 14
                color: Theme.surface1
                border.color: Theme.accent
                border.width: 1
                clip: true

                Image {
                    id: faceImg
                    anchors.fill: parent
                    source: "file://" + root.facePath
                    fillMode: Image.PreserveAspectCrop
                    visible: status === Image.Ready
                }

                Column {
                    anchors.centerIn: parent
                    visible: faceImg.status !== Image.Ready
                    spacing: 2

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "󰈈"
                        color: Theme.accent
                        font.family: Theme.fontMono
                        font.pixelSize: 28
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "ENYXMA"
                        color: Theme.textSecondary
                        font.family: Theme.fontDisplay
                        font.pixelSize: 8
                        font.bold: true
                        font.letterSpacing: 1.2
                    }
                }
            }
        }

        // Hizli Eylem Seridi
        RowLayout {
            width: parent.width
            spacing: 8

            Repeater {
                model: [
                    { icon: "󰉋", label: I18n.t("DOSYALAR", "FILES"),       act: "files" },
                    { icon: "󰸉", label: I18n.t("DUVAR KAĞIDI", "WALLPAPER"), act: "wallpaper" },
                    { icon: "󰔟", label: "ENYXMA TIME",                     act: "time" },
                    { icon: "󰚰", label: UpdateState.staleCount > 0 ? (I18n.t("GÜNCELLİK · ", "UPDATES · ") + UpdateState.staleCount) : I18n.t("GÜNCELLİK", "UPDATES"), act: "updates" }
                ]
                delegate: Rectangle {
                    id: qaChip
                    required property var modelData
                    Layout.fillWidth: true
                    implicitHeight: 34
                    radius: root.r
                    color: qaMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                    border.color: (qaChip.modelData.act === "updates" && UpdateState.staleCount > 0) ? Theme.accent : Qt.rgba(Theme.borderSubtle.r, Theme.borderSubtle.g, Theme.borderSubtle.b, 0.55)
                    border.width: 1

                    Row {
                        anchors.centerIn: parent
                        spacing: 6
                        Text { text: qaChip.modelData.icon; color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: 13 }
                        Text { text: qaChip.modelData.label; color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: 10; font.bold: true }
                    }

                    MouseArea {
                        id: qaMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (qaChip.modelData.act === "files") {
                                Quickshell.execDetached(["xdg-open", Quickshell.env("HOME") || "/"])
                            } else if (qaChip.modelData.act === "wallpaper") {
                                SettingsState.close()
                                WallpaperState.openPicker()
                            } else if (qaChip.modelData.act === "time") {
                                SettingsState.close()
                                ScreenTimeState.open()
                            } else if (qaChip.modelData.act === "updates") {
                                UpdateState.refresh()
                                SettingsState.setActiveTab("system")
                            }
                        }
                    }
                }
            }
        }

        Rectangle { width: parent.width; height: 1; color: Theme.borderSubtle; opacity: 0.4 }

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

                    Text { text: modelData.label; color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: 9; font.bold: true; font.letterSpacing: 0.8 }
                    Text { text: modelData.value; color: Theme.textPrimary; font.family: Theme.fontDisplay; font.pixelSize: 24; font.bold: true }
                    Text { width: parent.width; text: modelData.sub; color: Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: 10; elide: Text.ElideRight }
                }
            }
        }

        Rectangle { width: parent.width; height: 1; color: Theme.borderSubtle; opacity: 0.4 }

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
                        Text { text: modelData.k; color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: 10; font.bold: true; Layout.preferredWidth: 160 }
                        Text { text: modelData.v; color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: 11; Layout.fillWidth: true; horizontalAlignment: Text.AlignRight; elide: Text.ElideRight }
                    }

                    Rectangle {
                        anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
                        height: 1; color: Theme.borderSubtle; opacity: 0.25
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
                font.pixelSize: 9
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
                        radius: Theme.isGotham ? 0 : 3
                        color: modelData
                        border.color: Qt.rgba(Theme.borderSubtle.r, Theme.borderSubtle.g, Theme.borderSubtle.b, 0.5)
                        border.width: 1
                    }
                }
            }
        }
    }
}
