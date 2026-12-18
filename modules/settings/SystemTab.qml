import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../services"

/**
 * SystemTab — Dil, varsayilan uygulamalar, yapilandirma ve bakim (alt sekmeli).
 */
Flickable {
    id: root
    contentWidth: width
    contentHeight: grid.implicitHeight + 16
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    property int subTab: 0
    readonly property int r: Theme.isGotham ? 0 : Theme.radiusSmall

    SettingsGrid {
        id: grid

        SettingsSubTabs {
            width: grid.colWidth
            tabs: [I18n.t("Genel", "General"), I18n.t("Güncelleme ve Komutlar", "Updates & Commands")]
            currentIndex: root.subTab
            onCurrentIndexChanged: root.subTab = currentIndex
        }

        // Alt sekme 0: Dil ve Varsayilan Uygulamalar
        SettingsCard {
            visible: root.subTab === 0
            title: I18n.t("Dil ve Varsayılan Uygulamalar", "Language & Default Apps")
            subtitle: I18n.t("Arayüz dili ve sistemde kurulu varsayılan uygulamalar", "Interface language and installed default apps")

            Column {
                width: parent.width; spacing: 6
                Text { text: I18n.t("ARAYÜZ DİLİ", "LANGUAGE"); color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: 9; font.bold: true }
                RowLayout {
                    width: parent.width; spacing: 6
                    Repeater {
                        model: [ { code: "tr", label: "TÜRKÇE" }, { code: "en", label: "ENGLISH" } ]
                        delegate: Rectangle {
                            id: langChip
                            required property var modelData
                            readonly property bool active: SettingsState.language === modelData.code
                            Layout.fillWidth: true; implicitHeight: 30; radius: root.r
                            color: active ? Theme.surfaceActive : (langMa.containsMouse ? Theme.surfaceHover : Theme.bgDark)
                            border.color: active ? Theme.accent : Qt.rgba(Theme.borderSubtle.r, Theme.borderSubtle.g, Theme.borderSubtle.b, 0.35); border.width: 1
                            Text { anchors.centerIn: parent; text: langChip.modelData.label; color: langChip.active ? Theme.accent : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: 10; font.bold: langChip.active }
                            MouseArea { id: langMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.setLanguage(langChip.modelData.code) }
                        }
                    }
                }
            }

            Column {
                width: parent.width; spacing: 6; topPadding: 6
                Text { text: I18n.t("TERMİNAL", "TERMINAL"); color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: 9; font.bold: true }
                RowLayout {
                    visible: SettingsState.availableTerminals.length > 1
                    width: parent.width; spacing: 6
                    Repeater {
                        model: SettingsState.availableTerminals
                        delegate: Rectangle {
                            id: termChip
                            required property string modelData
                            readonly property bool active: SettingsState.defaultTerminal === modelData
                            Layout.fillWidth: true; implicitHeight: 30; radius: root.r
                            color: active ? Theme.surfaceActive : (termMa.containsMouse ? Theme.surfaceHover : Theme.bgDark)
                            border.color: active ? Theme.accent : Qt.rgba(Theme.borderSubtle.r, Theme.borderSubtle.g, Theme.borderSubtle.b, 0.35); border.width: 1
                            Text { anchors.centerIn: parent; text: termChip.modelData.toLocaleUpperCase("tr-TR"); color: termChip.active ? Theme.accent : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: 10; font.bold: termChip.active }
                            MouseArea { id: termMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.setDefaultApp("defaultTerminal", termChip.modelData, I18n.t("Varsayılan terminal güncellendi", "Default terminal updated")) }
                        }
                    }
                }
                RowLayout {
                    visible: SettingsState.availableTerminals.length <= 1
                    width: parent.width; height: 30; spacing: 8
                    Text { text: "󰆍"; color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: 14 }
                    Text {
                        text: (SettingsState.availableTerminals.length === 1 ? SettingsState.availableTerminals[0] : SettingsState.defaultTerminal)
                        color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: 11; font.bold: true
                    }
                    Text {
                        text: I18n.t("· Sistemde kurulu tek terminal", "· Only installed terminal")
                        color: Theme.textMuted; font.family: Theme.fontFamily; font.pixelSize: 11
                        Layout.fillWidth: true; elide: Text.ElideRight
                    }
                }
            }

            Column {
                width: parent.width; spacing: 6; topPadding: 6
                Text { text: I18n.t("DOSYA YÖNETİCİSİ", "FILE MANAGER"); color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: 9; font.bold: true }
                RowLayout {
                    visible: SettingsState.availableFileManagers.length > 1
                    width: parent.width; spacing: 6
                    Repeater {
                        model: SettingsState.availableFileManagers
                        delegate: Rectangle {
                            id: fmChip
                            required property string modelData
                            readonly property bool active: SettingsState.defaultFileManager === modelData
                            Layout.fillWidth: true; implicitHeight: 30; radius: root.r
                            color: active ? Theme.surfaceActive : (fmMa.containsMouse ? Theme.surfaceHover : Theme.bgDark)
                            border.color: active ? Theme.accent : Qt.rgba(Theme.borderSubtle.r, Theme.borderSubtle.g, Theme.borderSubtle.b, 0.35); border.width: 1
                            Text { anchors.centerIn: parent; text: fmChip.modelData.toLocaleUpperCase("tr-TR"); color: fmChip.active ? Theme.accent : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: 10; font.bold: fmChip.active }
                            MouseArea { id: fmMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.setDefaultApp("defaultFileManager", fmChip.modelData, I18n.t("Varsayılan dosya yöneticisi güncellendi", "Default file manager updated")) }
                        }
                    }
                }
                RowLayout {
                    visible: SettingsState.availableFileManagers.length <= 1
                    width: parent.width; height: 30; spacing: 8
                    Text { text: "󰉋"; color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: 14 }
                    Text {
                        text: (SettingsState.availableFileManagers.length === 1 ? SettingsState.availableFileManagers[0] : SettingsState.defaultFileManager)
                        color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: 11; font.bold: true
                    }
                    Text {
                        text: I18n.t("· Sistemde kurulu tek dosya yöneticisi", "· Only installed file manager")
                        color: Theme.textMuted; font.family: Theme.fontFamily; font.pixelSize: 11
                        Layout.fillWidth: true; elide: Text.ElideRight
                    }
                }
            }

            Rectangle { width: parent.width; height: 1; color: Theme.borderSubtle; opacity: 0.18 }

            RowLayout {
                width: parent.width; height: 30; spacing: 8
                Text { text: "󰈔"; color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: 13 }
                Text { Layout.fillWidth: true; text: SettingsState.configPath; color: Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: 11; elide: Text.ElideMiddle }
            }
        }

        // Alt sekme 1: Guncelleme ve Komutlar
        SettingsCard {
            visible: root.subTab === 1
            title: SettingsState.isNixos ? I18n.t("NixOS Güncelleme ve Komutlar", "NixOS Updates & Commands") : I18n.t("Sistem Komutları", "System Commands")
            subtitle: I18n.t("Flake güncelliği ve tek tıkla kopyalanabilir komutlar", "Flake status and one-click copyable commands")

            headerRight: Text {
                visible: SettingsState.copyFeedback !== ""
                text: "✓ " + SettingsState.copyFeedback
                color: Theme.success; font.family: Theme.fontMono; font.pixelSize: 10; font.bold: true
            }

            // Sistem Guncelligi satiri
            RowLayout {
                visible: SettingsState.isNixos
                width: parent.width; height: 48; spacing: 10
                Rectangle {
                    width: 7; height: 7; radius: Theme.isGotham ? 0 : 4
                    color: !UpdateState.hasData ? Theme.textMuted : (UpdateState.staleCount > 0 ? Theme.accent : Theme.success)
                }
                Column {
                    Layout.fillWidth: true; spacing: 2
                    Text { text: I18n.t("FLAKE DURUMU", "FLAKE STATUS"); color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: 9; font.bold: true }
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
                    color: UpdateState.justChecked ? Theme.surfaceActive : (updMa.containsMouse ? Theme.surfaceHover : Theme.bgDark)
                    border.color: UpdateState.justChecked ? Theme.success : (updMa.containsMouse ? Theme.accent : Qt.rgba(Theme.borderSubtle.r, Theme.borderSubtle.g, Theme.borderSubtle.b, 0.4)); border.width: 1
                    Text {
                        id: updBtnTxt; anchors.centerIn: parent
                        text: UpdateState.refreshing ? "…" : (UpdateState.justChecked ? I18n.t("✓ GÜNCEL", "✓ OK") : I18n.t("DENETLE", "CHECK"))
                        color: UpdateState.justChecked ? Theme.success : Theme.textPrimary
                        font.family: Theme.fontMono; font.pixelSize: 10; font.bold: true
                    }
                    MouseArea { id: updMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: UpdateState.refresh() }
                }
            }

            Rectangle { visible: SettingsState.isNixos; width: parent.width; height: 1; color: Theme.borderSubtle; opacity: 0.18 }

            Repeater {
                model: SettingsState.maintenanceCommands
                delegate: Rectangle {
                    id: cmdRow
                    required property var modelData
                    required property int index
                    width: parent.width; height: 46; radius: root.r
                    color: cmdMa.containsMouse ? Theme.surfaceHover : "transparent"

                    Rectangle {
                        visible: cmdRow.index < SettingsState.maintenanceCommands.length - 1
                        anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
                        height: 1; color: Theme.borderSubtle; opacity: 0.18
                    }

                    RowLayout {
                        anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; spacing: 8
                        Column {
                            Layout.fillWidth: true; spacing: 1
                            Text { text: cmdRow.modelData.label; color: Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 12; font.bold: true; elide: Text.ElideRight; width: parent.width }
                            Text { text: cmdRow.modelData.cmd; color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: 10; elide: Text.ElideMiddle; width: parent.width }
                        }
                        Rectangle {
                            width: 62; height: 24; radius: Theme.isGotham ? 0 : 6
                            color: cmdMa.containsMouse ? Theme.accent : Theme.bgDark
                            border.color: Qt.rgba(Theme.borderSubtle.r, Theme.borderSubtle.g, Theme.borderSubtle.b, 0.35); border.width: 1
                            Text { anchors.centerIn: parent; text: I18n.t("KOPYALA", "COPY"); color: cmdMa.containsMouse ? Theme.accentOn : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: 9; font.bold: true }
                        }
                    }
                    MouseArea { id: cmdMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.copyCommand(cmdRow.modelData.cmd) }
                }
            }
        }
    }
}
