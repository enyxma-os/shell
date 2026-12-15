import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../services"

/**
 * SystemTab — Donanim/sistem kimligi, dil, varsayilan uygulamalar ve bakim.
 */
Flickable {
    id: root
    contentWidth: width
    contentHeight: grid.implicitHeight + 16
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    readonly property int r: Theme.isGotham ? 0 : Theme.radiusSmall

    SettingsGrid {
        id: grid

        // Kart 1: Donanim ve Sistem Kimligi
        SettingsCard {
            title: I18n.t("Donanım ve Sistem Kimliği", "Hardware & System Identity")
            subtitle: I18n.t("Canlı donanım özeti ve sistem güncelliği", "Live hardware summary and system freshness")

            GridLayout {
                width: parent.width
                columns: 2
                rowSpacing: 8
                columnSpacing: 8

                Repeater {
                    model: {
                        var _l = I18n.lang
                        return [
                            { label: SettingsState.isNixos ? "NIXOS" : I18n.t("SİSTEM", "OS"), value: SettingsState.nixosVersion + (SettingsState.isNixos ? (" · #" + SettingsState.nixosGeneration) : "") },
                            { label: "KERNEL · HOST", value: SettingsState.nixosKernel + " · " + SettingsState.nixosHost },
                            { label: I18n.t("İŞLEMCİ", "PROCESSOR"), value: PerformanceState.cpuModel + " · " + I18n.pct(PerformanceState.cpuPercent) },
                            { label: I18n.t("EKRAN KARTI", "GPU"), value: PerformanceState.gpuModel },
                            { label: I18n.t("BELLEK", "MEMORY"), value: PerformanceState.memUsedGiB.toFixed(1) + " / " + PerformanceState.memTotalGiB.toFixed(1) + " GiB" },
                            { label: I18n.t("DEPOLAMA", "STORAGE"), value: StorageState.rootMount + " · " + I18n.pct(StorageState.rootPercent) + " · " + StorageState.rootUsedGiB.toFixed(0) + " GiB" }
                        ]
                    }
                    delegate: Rectangle {
                        required property var modelData
                        Layout.fillWidth: true
                        implicitHeight: 48
                        radius: root.r
                        color: Theme.surface2
                        border.color: Theme.borderSubtle
                        border.width: 1

                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left; anchors.right: parent.right; anchors.margins: 10
                            spacing: 2
                            Text { text: modelData.label; color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: 9; font.bold: true }
                            Text { width: parent.width; text: modelData.value; color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: 11; font.bold: true; elide: Text.ElideRight }
                        }
                    }
                }
            }

            Rectangle {
                visible: SettingsState.isNixos
                width: parent.width
                implicitHeight: 52
                radius: root.r
                color: Theme.surface2
                border.color: UpdateState.staleCount > 0 ? Theme.accent : Theme.borderSubtle
                border.width: 1

                RowLayout {
                    anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10; spacing: 8
                    Rectangle {
                        width: 7; height: 7; radius: Theme.isGotham ? 0 : 4
                        color: !UpdateState.hasData ? Theme.textMuted : (UpdateState.staleCount > 0 ? Theme.accent : Theme.success)
                    }
                    Column {
                        Layout.fillWidth: true; spacing: 2
                        Text { text: I18n.t("SİSTEM GÜNCELLİĞİ", "SYSTEM FRESHNESS"); color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: 9; font.bold: true }
                        Text {
                            width: parent.width
                            text: UpdateState.refreshing
                                ? I18n.t("DENETLENİYOR...", "CHECKING...")
                                : (UpdateState.toolMissing
                                    ? I18n.t("enyxma-update kurulu değil", "enyxma-update missing")
                                    : (UpdateState.hasData
                                        ? (I18n.t(UpdateState.summaryTr, UpdateState.summaryEn) + (UpdateState.staleNames !== "" ? (" · " + UpdateState.staleNames) : ""))
                                        : I18n.t("Henüz denetlenmedi", "Not checked yet")))
                            color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: 11; font.bold: true; elide: Text.ElideRight
                        }
                    }
                    Rectangle {
                        implicitWidth: updBtnTxt.implicitWidth + 14; implicitHeight: 26; radius: Theme.isGotham ? 0 : 6
                        color: UpdateState.justChecked ? Theme.surfaceActive : (updMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                        border.color: UpdateState.justChecked ? Theme.success : (updMa.containsMouse ? Theme.accent : Theme.borderSubtle); border.width: 1
                        Text {
                            id: updBtnTxt; anchors.centerIn: parent
                            text: UpdateState.refreshing ? "…" : (UpdateState.justChecked ? I18n.t("✓ GÜNCEL", "✓ OK") : I18n.t("DENETLE", "CHECK"))
                            color: UpdateState.justChecked ? Theme.success : Theme.textPrimary
                            font.family: Theme.fontMono; font.pixelSize: 10; font.bold: true
                        }
                        MouseArea { id: updMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: UpdateState.refresh() }
                    }
                }
            }
        }

        // Kart 2: Dil, Varsayilan Uygulamalar ve Yapilandirma
        SettingsCard {
            title: I18n.t("Dil ve Varsayılan Uygulamalar", "Language & Default Apps")
            subtitle: I18n.t("Arayüz dili, varsayılan uygulamalar ve ayar dosyası", "Interface language, default apps, and config file")

            Column {
                width: parent.width; spacing: 5
                Text { text: I18n.t("ARAYÜZ DİLİ", "LANGUAGE"); color: Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: 10; font.bold: true }
                RowLayout {
                    width: parent.width; spacing: 6
                    Repeater {
                        model: [ { code: "tr", label: "TÜRKÇE" }, { code: "en", label: "ENGLISH" } ]
                        delegate: Rectangle {
                            id: langChip
                            required property var modelData
                            readonly property bool active: SettingsState.language === modelData.code
                            Layout.fillWidth: true; implicitHeight: 30; radius: root.r
                            color: active ? Theme.surfaceActive : (langMa.containsMouse ? Theme.surfaceHover : Theme.surface2)
                            border.color: active ? Theme.accent : Theme.borderSubtle; border.width: 1
                            Text { anchors.centerIn: parent; text: langChip.modelData.label; color: langChip.active ? Theme.accent : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: 10; font.bold: langChip.active }
                            MouseArea { id: langMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.setLanguage(langChip.modelData.code) }
                        }
                    }
                }
            }

            Column {
                width: parent.width; spacing: 5
                Text { text: I18n.t("TERMİNAL", "TERMINAL"); color: Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: 10; font.bold: true }
                RowLayout {
                    width: parent.width; spacing: 6
                    Repeater {
                        model: [ "kitty", "foot" ]
                        delegate: Rectangle {
                            id: termChip
                            required property string modelData
                            readonly property bool active: SettingsState.defaultTerminal === modelData
                            Layout.fillWidth: true; implicitHeight: 30; radius: root.r
                            color: active ? Theme.surfaceActive : (termMa.containsMouse ? Theme.surfaceHover : Theme.surface2)
                            border.color: active ? Theme.accent : Theme.borderSubtle; border.width: 1
                            Text { anchors.centerIn: parent; text: termChip.modelData.toUpperCase(); color: termChip.active ? Theme.accent : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: 10; font.bold: termChip.active }
                            MouseArea { id: termMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.setDefaultApp("defaultTerminal", termChip.modelData, I18n.t("Varsayılan terminal güncellendi", "Default terminal updated")) }
                        }
                    }
                }
            }

            Column {
                width: parent.width; spacing: 5
                Text { text: I18n.t("DOSYA YÖNETİCİSİ", "FILE MANAGER"); color: Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: 10; font.bold: true }
                RowLayout {
                    width: parent.width; spacing: 6
                    Repeater {
                        model: [ "nautilus", "yazi", "thunar" ]
                        delegate: Rectangle {
                            id: fmChip
                            required property string modelData
                            readonly property bool active: SettingsState.defaultFileManager === modelData
                            Layout.fillWidth: true; implicitHeight: 30; radius: root.r
                            color: active ? Theme.surfaceActive : (fmMa.containsMouse ? Theme.surfaceHover : Theme.surface2)
                            border.color: active ? Theme.accent : Theme.borderSubtle; border.width: 1
                            Text { anchors.centerIn: parent; text: fmChip.modelData.toUpperCase(); color: fmChip.active ? Theme.accent : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: 10; font.bold: fmChip.active }
                            MouseArea { id: fmMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.setDefaultApp("defaultFileManager", fmChip.modelData, I18n.t("Varsayılan dosya yöneticisi güncellendi", "Default file manager updated")) }
                        }
                    }
                }
            }

            Rectangle { width: parent.width; height: 1; color: Theme.borderSubtle }

            Rectangle {
                width: parent.width; height: 36; radius: root.r; color: Theme.surface2; border.color: Theme.borderSubtle; border.width: 1
                RowLayout {
                    anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10; spacing: 8
                    Text { text: "󰈔"; color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: 14 }
                    Text { Layout.fillWidth: true; text: SettingsState.configPath; color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: 11; elide: Text.ElideMiddle }
                }
            }

            RowLayout {
                width: parent.width; spacing: 8
                Rectangle {
                    Layout.fillWidth: true; implicitHeight: 34; radius: root.r
                    color: openCfgMa.containsMouse ? Theme.surfaceHover : Theme.surfaceActive
                    border.color: Theme.accent; border.width: 1
                    Text { anchors.centerIn: parent; text: I18n.t("AYAR DOSYASINI AÇ", "OPEN CONFIG"); color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: 10; font.bold: true }
                    MouseArea { id: openCfgMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.openConfigFile() }
                }
                Rectangle {
                    Layout.fillWidth: true; implicitHeight: 34; radius: root.r
                    color: resetMa.containsMouse ? Theme.surfaceHover : Theme.surface2
                    border.color: resetMa.containsMouse ? Theme.danger : Theme.borderSubtle; border.width: 1
                    Text { anchors.centerIn: parent; text: I18n.t("TÜMÜNÜ SIFIRLA", "RESET ALL"); color: resetMa.containsMouse ? Theme.danger : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: 10; font.bold: resetMa.containsMouse }
                    MouseArea { id: resetMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.resetDefaults() }
                }
            }
        }

        // Kart 3: Bakim Komutlari
        SettingsCard {
            title: SettingsState.isNixos ? I18n.t("NixOS Bakım Komutları", "NixOS Maintenance") : I18n.t("Sistem Bakım Komutları", "System Maintenance")
            subtitle: I18n.t("Tek tıkla panoya kopyalanabilir günlük komutlar", "One-click copyable maintenance commands")

            headerRight: Text {
                visible: SettingsState.copyFeedback !== ""
                text: "✓ " + SettingsState.copyFeedback
                color: Theme.success; font.family: Theme.fontMono; font.pixelSize: 10; font.bold: true
            }

            Repeater {
                model: SettingsState.maintenanceCommands
                delegate: Rectangle {
                    id: cmdRow
                    required property var modelData
                    width: parent.width; height: 44; radius: root.r
                    color: cmdMa.containsMouse ? Theme.surfaceHover : Theme.surface2
                    border.color: Theme.borderSubtle; border.width: 1
                    RowLayout {
                        anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10; spacing: 8
                        Column {
                            Layout.fillWidth: true; spacing: 1
                            Text { text: cmdRow.modelData.label; color: Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true; elide: Text.ElideRight; width: parent.width }
                            Text { text: cmdRow.modelData.cmd; color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: 10; elide: Text.ElideMiddle; width: parent.width }
                        }
                        Rectangle {
                            width: 62; height: 24; radius: Theme.isGotham ? 0 : 6
                            color: cmdMa.containsMouse ? Theme.accent : Theme.surface1
                            border.color: Theme.borderSubtle; border.width: 1
                            Text { anchors.centerIn: parent; text: I18n.t("KOPYALA", "COPY"); color: cmdMa.containsMouse ? Theme.accentOn : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: 9; font.bold: true }
                        }
                    }
                    MouseArea { id: cmdMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.copyCommand(cmdRow.modelData.cmd) }
                }
            }

            Rectangle {
                width: parent.width; height: 34; radius: root.r
                color: kitBtnMa.containsMouse ? Theme.surfaceHover : Theme.surfaceActive
                border.color: Theme.accent; border.width: 1
                Text { anchors.centerIn: parent; text: I18n.t("ENYXMA KIT AÇ (SUPER + K)", "OPEN ENYXMA KIT (SUPER + K)"); color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: 10; font.bold: true }
                MouseArea { id: kitBtnMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { SettingsState.close(); KitState.open("commands") } }
            }
        }
    }
}
