import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../services"

/**
 * SystemTab — Dil, varsayılan uygulamalar, canlı sistem sağlığı (enyxma doctor),
 * flake girdi güncelliği ve NixOS nesil / temizlik merkezi.
 */
Flickable {
    id: root
    contentWidth: width
    contentHeight: grid.implicitHeight + 20
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    property int subTab: 0
    readonly property int r: StyleTokens.isSolid ? 0 : Theme.radiusSmall

    function _applyRequestedSubTab() {
        var req = SettingsState.requestedSystemSubTab
        if (req >= 0) {
            SettingsState.requestedSystemSubTab = -1
            if (req === 2 && !SettingsState.isNixos) return
            root.subTab = req
            if (req === 2 && SettingsState.isNixos) {
                MaintenanceState.refreshGenerations()
            }
        }
    }

    Component.onCompleted: root._applyRequestedSubTab()

    Connections {
        target: SettingsState
        function onRequestedSystemSubTabChanged() { root._applyRequestedSubTab() }
    }

    onSubTabChanged: {
        if (root.subTab === 1) {
            if (!MaintenanceState.doctorLoaded) MaintenanceState.refreshDoctor()
            if (SettingsState.isNixos && !UpdateState.hasData) UpdateState.refresh()
            HealthState.refresh()
        } else if (root.subTab === 2 && SettingsState.isNixos) {
            if (!MaintenanceState.genLoaded) MaintenanceState.refreshGenerations()
        }
    }

    SettingsGrid {
        id: grid

        SettingsSubTabs {
            width: grid.colWidth
            tabs: SettingsState.isNixos
                ? [
                    I18n.t("Genel", "General"),
                    I18n.t("Sağlık ve Güncellik", "Health & Updates"),
                    I18n.t("Zaman Makinesi", "Time Machine")
                ]
                : [
                    I18n.t("Genel", "General"),
                    I18n.t("Sağlık ve Komutlar", "Health & Commands")
                ]
            currentIndex: root.subTab
            onCurrentIndexChanged: root.subTab = currentIndex
        }

        // ══════════════════════════════════════════════════════════════
        // ALT SEKME 0: GENEL (Dil, Uygulamalar, Hoş Geldin Sihirbazı)
        // ══════════════════════════════════════════════════════════════
        SettingsCard {
            visible: root.subTab === 0
            title: I18n.t("Dil ve Varsayılan Uygulamalar", "Language & Default Apps")
            subtitle: I18n.t("Arayüz dili ve sistemde kurulu varsayılan uygulamalar", "Interface language and installed default apps")

            Column {
                width: parent.width; spacing: 6
                Text { text: I18n.t("ARAYÜZ DİLİ", "LANGUAGE"); color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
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
                            Text { anchors.centerIn: parent; text: langChip.modelData.label; color: langChip.active ? Theme.accent : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: langChip.active }
                            MouseArea { id: langMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.setLanguage(langChip.modelData.code) }
                        }
                    }
                }
            }

            Column {
                width: parent.width; spacing: 6; topPadding: 6
                Text { text: I18n.t("TERMİNAL", "TERMINAL"); color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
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
                            Text { anchors.centerIn: parent; text: I18n.upper(termChip.modelData); color: termChip.active ? Theme.accent : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: termChip.active }
                            MouseArea { id: termMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.setDefaultApp("defaultTerminal", termChip.modelData, I18n.t("Varsayılan terminal güncellendi", "Default terminal updated")) }
                        }
                    }
                }
                RowLayout {
                    visible: SettingsState.availableTerminals.length <= 1
                    width: parent.width; height: 30; spacing: 8
                    Text { text: "󰆍"; color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: Theme.fontPx(14) }
                    Text {
                        text: (SettingsState.availableTerminals.length === 1 ? SettingsState.availableTerminals[0] : SettingsState.defaultTerminal)
                        color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true
                    }
                    Text {
                        text: I18n.t("· Sistemde kurulu tek terminal", "· Only installed terminal")
                        color: Theme.textMuted; font.family: Theme.fontFamily; font.pixelSize: Theme.fontSizeXS
                        Layout.fillWidth: true; elide: Text.ElideRight
                    }
                }
            }

            Column {
                width: parent.width; spacing: 6; topPadding: 6
                Text { text: I18n.t("DOSYA YÖNETİCİSİ", "FILE MANAGER"); color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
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
                            Text { anchors.centerIn: parent; text: I18n.upper(fmChip.modelData); color: fmChip.active ? Theme.accent : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: fmChip.active }
                            MouseArea { id: fmMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.setDefaultApp("defaultFileManager", fmChip.modelData, I18n.t("Varsayılan dosya yöneticisi güncellendi", "Default file manager updated")) }
                        }
                    }
                }
                RowLayout {
                    visible: SettingsState.availableFileManagers.length <= 1
                    width: parent.width; height: 30; spacing: 8
                    Text { text: "󰉋"; color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: Theme.fontPx(14) }
                    Text {
                        text: (SettingsState.availableFileManagers.length === 1 ? SettingsState.availableFileManagers[0] : SettingsState.defaultFileManager)
                        color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true
                    }
                    Text {
                        text: I18n.t("· Sistemde kurulu tek dosya yöneticisi", "· Only installed file manager")
                        color: Theme.textMuted; font.family: Theme.fontFamily; font.pixelSize: Theme.fontSizeXS
                        Layout.fillWidth: true; elide: Text.ElideRight
                    }
                }
            }

            Rectangle { width: parent.width; height: 1; color: Theme.borderSubtle; opacity: 0.18 }

            RowLayout {
                width: parent.width; height: 30; spacing: 8
                Text { text: "󰈔"; color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeNormal }
                Text { Layout.fillWidth: true; text: SettingsState.configPath; color: Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; elide: Text.ElideMiddle }
            }
        }

        // İlk Açılış ve Kurulum Rehberi kartı
        SettingsCard {
            visible: root.subTab === 0
            title: I18n.t("İlk Açılış Sihirbazı", "Welcome & Setup Wizard")
            subtitle: I18n.t("Dil, klavye, Solid/Glass görünüm, ekran ölçeği ve temel kısayollar rehberi", "Guided setup for language, keyboard, Solid/Glass look, display scale, and shortcuts")

            RowLayout {
                width: parent.width; height: 38; spacing: 10

                Text {
                    text: "✦"
                    color: Theme.accent
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeLarge
                }

                Column {
                    Layout.fillWidth: true; spacing: 2
                    Text {
                        text: I18n.t("Enyxma Hoş Geldin Sihirbazı", "Enyxma Welcome Wizard")
                        color: Theme.textPrimary
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeSmall
                        font.bold: true
                    }
                    Text {
                        width: parent.width
                        text: I18n.t("4 adımda temel masaüstü tercihlerini canlı önizleme ile düzenle", "Configure core desktop preferences in 4 live-preview steps")
                        color: Theme.textSecondary
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeXS
                        elide: Text.ElideRight
                    }
                }

                Rectangle {
                    implicitWidth: wizBtnTxt.implicitWidth + 18
                    implicitHeight: 30
                    radius: root.r
                    color: wizMa.containsMouse ? Theme.accent : Theme.bgDark
                    border.color: Theme.accent
                    border.width: 1

                    Text {
                        id: wizBtnTxt
                        anchors.centerIn: parent
                        text: I18n.t("SİHİRBAZI AÇ", "OPEN WIZARD")
                        color: wizMa.containsMouse ? Theme.accentOn : Theme.accent
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                        font.bold: true
                    }

                    MouseArea {
                        id: wizMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            SettingsState.close()
                            WelcomeState.open()
                        }
                    }
                }
            }
        }

        // ══════════════════════════════════════════════════════════════
        // ALT SEKME 1: DONANIM / SERVİS GÖZETİMİ, SAĞLIK VE GÜNCELLİK
        // ══════════════════════════════════════════════════════════════
        SettingsCard {
            visible: root.subTab === 1
            title: I18n.t("Donanım ve Servis Gözetimi", "Hardware & Service Watchdog")
            subtitle: I18n.t("NVMe SMART, termal sensörler, gerçek disk doluluğu ve başarısız systemd servisleri", "NVMe SMART, thermal sensors, real disk pressure, and failed systemd units")

            headerRight: Row {
                spacing: 8

                Text {
                    visible: HealthState.lastChecked.length > 0
                    anchors.verticalCenter: parent.verticalCenter
                    text: I18n.t("Son: ", "Last: ") + HealthState.lastChecked
                    color: Theme.textMuted
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                }

                Rectangle {
                    implicitWidth: hlthBtnTxt.implicitWidth + 14
                    implicitHeight: Theme.scaled(26)
                    radius: root.r
                    color: hlthMa.containsMouse ? Theme.accent : Theme.bgDark
                    border.color: hlthMa.containsMouse ? Theme.accent : Theme.borderSubtle
                    border.width: 1

                    Text {
                        id: hlthBtnTxt
                        anchors.centerIn: parent
                        text: HealthState.loading ? "…" : I18n.t("ŞİMDİ TARA", "SCAN NOW")
                        color: hlthMa.containsMouse ? Theme.accentOn : Theme.textPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                        font.bold: true
                    }

                    MouseArea {
                        id: hlthMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: HealthState.refresh()
                    }
                }
            }

            // 3 gercek telemetri kutusu
            RowLayout {
                width: parent.width
                spacing: 8

                // 1. NVMe / Disk SMART
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: Theme.scaled(68)
                    radius: root.r
                    color: Theme.bgDark
                    border.width: 1
                    border.color: (!HealthState.telemetry.nvmeSmartOk) ? Theme.danger : Theme.borderSubtle

                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left; anchors.right: parent.right; anchors.margins: 10
                        spacing: 3

                        Text {
                            width: parent.width
                            text: I18n.t("DISK SMART", "DISK SMART")
                            color: Theme.textMuted
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            font.bold: true
                        }
                        Text {
                            width: parent.width
                            text: !HealthState.loaded
                                ? "…"
                                : (HealthState.telemetry.nvmeSupported
                                    ? (HealthState.telemetry.nvmeSmartOk ? I18n.t("✓ Sağlıklı", "✓ Healthy") : I18n.t("✕ Kritik Uyarı", "✕ Critical"))
                                    : I18n.t("SMART Yok", "No SMART"))
                            color: !HealthState.loaded
                                ? Theme.textSecondary
                                : (HealthState.telemetry.nvmeSmartOk ? Theme.success : Theme.danger)
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeNormal
                            font.bold: true
                            elide: Text.ElideRight
                        }
                        Text {
                            width: parent.width
                            text: {
                                var m = HealthState.telemetry.nvmeModel || ""
                                var h = HealthState.telemetry.nvmePowerOnHours || 0
                                if (m && h > 0) return m + " · " + h + I18n.t(" sa", "h")
                                return m || "—"
                            }
                            color: Theme.textSecondary
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            elide: Text.ElideRight
                        }
                    }
                }

                // 2. Termal Sensorler
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: Theme.scaled(68)
                    radius: root.r
                    color: Theme.bgDark
                    border.width: 1
                    border.color: (HealthState.telemetry.nvmeTempC >= 70 || HealthState.telemetry.cpuTempC >= 90 || HealthState.telemetry.gpuTempC >= 90)
                        ? Theme.warning : Theme.borderSubtle

                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left; anchors.right: parent.right; anchors.margins: 10
                        spacing: 3

                        Text {
                            width: parent.width
                            text: I18n.t("TERMAL", "THERMALS")
                            color: Theme.textMuted
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            font.bold: true
                        }
                        Text {
                            width: parent.width
                            text: "CPU " + (HealthState.telemetry.cpuTempC || "—") + "°C  ·  GPU " + (HealthState.telemetry.gpuTempC || "—") + "°C"
                            color: Theme.textPrimary
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeSmall
                            font.bold: true
                            elide: Text.ElideRight
                        }
                        Text {
                            width: parent.width
                            text: "NVMe " + (HealthState.telemetry.nvmeTempC > 0 ? (HealthState.telemetry.nvmeTempC + "°C") : "—")
                            color: HealthState.telemetry.nvmeTempC >= 70 ? Theme.warning : Theme.textSecondary
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            elide: Text.ElideRight
                        }
                    }
                }

                // 3. Systemd & Diskler
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: Theme.scaled(68)
                    radius: root.r
                    color: Theme.bgDark
                    border.width: 1
                    border.color: ((HealthState.telemetry.failedSystem ? HealthState.telemetry.failedSystem.length : 0)
                        + (HealthState.telemetry.failedUser ? HealthState.telemetry.failedUser.length : 0)) > 0
                        ? Theme.danger : Theme.borderSubtle

                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left; anchors.right: parent.right; anchors.margins: 10
                        spacing: 3

                        readonly property int failCount: (HealthState.telemetry.failedSystem ? HealthState.telemetry.failedSystem.length : 0)
                            + (HealthState.telemetry.failedUser ? HealthState.telemetry.failedUser.length : 0)

                        Text {
                            width: parent.width
                            text: I18n.t("SERVİS VE DİSK", "SERVICES & DISKS")
                            color: Theme.textMuted
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            font.bold: true
                        }
                        Text {
                            width: parent.width
                            text: parent.failCount === 0
                                ? I18n.t("✓ 0 hatalı servis", "✓ 0 failed units")
                                : (parent.failCount + I18n.t(" hatalı servis", " failed units"))
                            color: parent.failCount === 0 ? Theme.success : Theme.danger
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeNormal
                            font.bold: true
                            elide: Text.ElideRight
                        }
                        Text {
                            width: parent.width
                            text: {
                                var ds = HealthState.telemetry.disks || []
                                var parts = []
                                for (var i = 0; i < ds.length && i < 3; i++) {
                                    parts.push(ds[i].mount + " %" + ds[i].percent)
                                }
                                return parts.length > 0 ? parts.join(" · ") : "—"
                            }
                            color: Theme.textSecondary
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            elide: Text.ElideRight
                        }
                    }
                }
            }

            // Aktif uyari satirlari (yalnizca gercek uyari/kritik varken gorunur)
            Column {
                visible: HealthState.hasAlerts
                width: parent.width
                spacing: 6
                topPadding: 6

                Repeater {
                    model: HealthState.alerts
                    delegate: Rectangle {
                        id: alertCard
                        required property var modelData
                        readonly property bool isCrit: modelData.severity === "critical"
                        width: parent.width
                        implicitHeight: alertRow.implicitHeight + 14
                        radius: root.r
                        color: isCrit
                            ? Qt.rgba(Theme.danger.r, Theme.danger.g, Theme.danger.b, 0.14)
                            : Qt.rgba(Theme.warning.r, Theme.warning.g, Theme.warning.b, 0.14)
                        border.width: 1
                        border.color: isCrit ? Theme.danger : Theme.warning

                        RowLayout {
                            id: alertRow
                            anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; leftMargin: 12; rightMargin: 12 }
                            spacing: 10

                            Text {
                                text: alertCard.isCrit ? "󰅚" : "󰀦"
                                color: alertCard.isCrit ? Theme.danger : Theme.warning
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.iconSm
                            }

                            Column {
                                Layout.fillWidth: true
                                spacing: 2
                                Text {
                                    width: parent.width
                                    text: I18n.isEn ? (alertCard.modelData.titleEn || alertCard.modelData.titleTr) : (alertCard.modelData.titleTr || alertCard.modelData.titleEn)
                                    color: Theme.textPrimary
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSizeSmall
                                    font.bold: true
                                    elide: Text.ElideRight
                                }
                                Text {
                                    width: parent.width
                                    text: I18n.isEn ? (alertCard.modelData.detailEn || alertCard.modelData.detailTr) : (alertCard.modelData.detailTr || alertCard.modelData.detailEn)
                                    color: Theme.textSecondary
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.fontSizeXS
                                    elide: Text.ElideRight
                                }
                            }
                        }
                    }
                }
            }
        }

        SettingsCard {
            visible: root.subTab === 1 && !MaintenanceState.doctorMissing
            title: I18n.t("Canlı Sistem Sağlığı", "Live System Health")
            subtitle: I18n.t("Oturum, Hyprland, Kabuk, Servisler ve Kayıt bileşenlerinin anlık tanısı", "Live diagnostics across Session, Hyprland, Shell, Services, and Record")

            headerRight: Row {
                spacing: 6

                Rectangle {
                    visible: MaintenanceState.doctorLoaded
                    implicitWidth: docLogTxt.implicitWidth + 14
                    implicitHeight: 26
                    radius: root.r
                    color: docLogMa.containsMouse ? Theme.surfaceHover : Theme.bgDark
                    border.color: Theme.borderSubtle
                    border.width: 1

                    Text {
                        id: docLogTxt
                        anchors.centerIn: parent
                        text: I18n.t("GÜNLÜK", "LOGS")
                        color: Theme.textSecondary
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                        font.bold: true
                    }

                    MouseArea {
                        id: docLogMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: MaintenanceState.exportDoctorLogs()
                    }
                }

                Rectangle {
                    implicitWidth: docRefTxt.implicitWidth + 14
                    implicitHeight: 26
                    radius: root.r
                    color: docRefMa.containsMouse ? Theme.accent : Theme.bgDark
                    border.color: docRefMa.containsMouse ? Theme.accent : Theme.borderSubtle
                    border.width: 1

                    Text {
                        id: docRefTxt
                        anchors.centerIn: parent
                        text: MaintenanceState.doctorLoading ? "…" : I18n.t("DENETLE", "CHECK")
                        color: docRefMa.containsMouse ? Theme.accentOn : Theme.textPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                        font.bold: true
                    }

                    MouseArea {
                        id: docRefMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: MaintenanceState.refreshDoctor()
                    }
                }
            }

            // Özet sağlık şeridi
            RowLayout {
                width: parent.width
                height: 36
                spacing: 10

                Rectangle {
                    width: 8; height: 8; radius: StyleTokens.isSolid ? 0 : 4
                    color: !MaintenanceState.doctorLoaded
                        ? Theme.textMuted
                        : (MaintenanceState.doctorFail > 0 ? Theme.danger : (MaintenanceState.doctorWarn > 0 ? Theme.accent : Theme.success))
                }

                Text {
                    Layout.fillWidth: true
                    text: MaintenanceState.doctorLoading
                        ? I18n.t("enyxma doctor çalışıyor...", "Running enyxma doctor...")
                        : (MaintenanceState.doctorMissing
                            ? I18n.t("enyxma doctor komutu bulunamadı", "enyxma doctor not found")
                            : (MaintenanceState.doctorLoaded
                                ? (MaintenanceState.doctorOk + " OK  ·  " + MaintenanceState.doctorWarn + " WARN  ·  " + MaintenanceState.doctorFail + " FAIL")
                                : I18n.t("Henüz denetlenmedi", "Not checked yet")))
                    color: Theme.textPrimary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                    font.bold: true
                }

                Text {
                    visible: MaintenanceState.doctorExportMessage !== ""
                    text: MaintenanceState.doctorExportMessage
                    color: Theme.success
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                }
            }

            Rectangle { visible: MaintenanceState.doctorChecks.length > 0; width: parent.width; height: 1; color: Theme.borderSubtle; opacity: 0.18 }

            // Tüm doctor kontrolleri (2 sütunlu ferah ızgara — 1x ekranda okunaklı ve kompakt)
            GridLayout {
                visible: MaintenanceState.doctorChecks.length > 0
                width: parent.width
                columns: width >= 620 ? 2 : 1
                columnSpacing: 10
                rowSpacing: 6

                Repeater {
                    model: MaintenanceState.doctorChecks
                    delegate: Rectangle {
                        id: chkRow
                        required property var modelData
                        readonly property bool isOk: modelData.status === "OK"
                        readonly property bool isFail: modelData.status === "FAIL"
                        readonly property bool hasHint: !!(modelData.hint && String(modelData.hint).length > 0)
                        Layout.fillWidth: true
                        implicitHeight: hasHint ? 54 : 38
                        radius: root.r
                        color: chkRow.isFail
                            ? Qt.rgba(Theme.danger.r, Theme.danger.g, Theme.danger.b, 0.10)
                            : Theme.bgDark
                        border.width: 1
                        border.color: chkRow.isFail
                            ? Theme.danger
                            : Qt.rgba(Theme.borderSubtle.r, Theme.borderSubtle.g, Theme.borderSubtle.b, 0.35)

                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            spacing: 2

                            RowLayout {
                                width: parent.width
                                spacing: 7

                                Rectangle {
                                    width: 7; height: 7; radius: StyleTokens.isSolid ? 0 : 4
                                    color: chkRow.isOk ? Theme.success : (chkRow.isFail ? Theme.danger : Theme.accent)
                                }

                                Text {
                                    text: chkRow.modelData.name || ""
                                    color: Theme.textPrimary
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.fontSizeXS
                                    font.bold: true
                                    Layout.preferredWidth: 165
                                    elide: Text.ElideRight
                                }

                                Text {
                                    Layout.fillWidth: true
                                    horizontalAlignment: Text.AlignRight
                                    text: chkRow.modelData.detail || ""
                                    color: chkRow.isFail ? Theme.danger : Theme.textSecondary
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.fontSizeXS
                                    elide: Text.ElideMiddle
                                }
                            }

                            Text {
                                visible: chkRow.hasHint
                                width: parent.width
                                leftPadding: 14
                                text: "→ " + (chkRow.modelData.hint || "")
                                color: Theme.accent
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSizeXS
                                elide: Text.ElideRight
                            }
                        }
                    }
                }
            }
        }

        // Flake Girdi Tablosu ve Güncelleme
        SettingsCard {
            visible: root.subTab === 1 && SettingsState.isNixos && !UpdateState.toolMissing
            title: I18n.t("Flake Girdileri ve Güncelleme", "Flake Inputs & Updates")
            subtitle: I18n.t("Kilitli depo yaşları ve terminalde güvenli modüler güncelleme", "Locked input ages and safe modular updates in terminal")

            headerRight: Rectangle {
                implicitWidth: updBtnTxt.implicitWidth + 14
                implicitHeight: 26
                radius: root.r
                color: UpdateState.justChecked ? Theme.surfaceActive : (updMa.containsMouse ? Theme.surfaceHover : Theme.bgDark)
                border.color: UpdateState.justChecked ? Theme.success : (updMa.containsMouse ? Theme.accent : Theme.borderSubtle)
                border.width: 1

                Text {
                    id: updBtnTxt
                    anchors.centerIn: parent
                    text: UpdateState.refreshing ? "…" : (UpdateState.justChecked ? I18n.t("✓ GÜNCEL", "✓ OK") : I18n.t("DENETLE", "CHECK"))
                    color: UpdateState.justChecked ? Theme.success : Theme.textPrimary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                    font.bold: true
                }

                MouseArea {
                    id: updMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: UpdateState.refresh()
                }
            }

            // Özet ve hızlı güncelleme düğmeleri
            RowLayout {
                width: parent.width
                spacing: 8

                Column {
                    Layout.fillWidth: true; spacing: 2
                    Text {
                        width: parent.width
                        text: UpdateState.refreshing
                            ? I18n.t("Flake kilidi denetleniyor...", "Checking flake lock...")
                            : (UpdateState.toolMissing
                                ? I18n.t("enyxma-update kurulu değil", "enyxma-update missing")
                                : (UpdateState.hasData
                                    ? I18n.t(UpdateState.summaryTr, UpdateState.summaryEn)
                                    : I18n.t("Henüz denetlenmedi", "Not checked yet")))
                        color: Theme.textPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                        font.bold: true
                        elide: Text.ElideRight
                    }
                    Text {
                        visible: UpdateState.checkedAt !== ""
                        text: UpdateState.flakeDir + "  ·  " + UpdateState.checkedAt
                        color: Theme.textMuted
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                        elide: Text.ElideMiddle
                        width: parent.width
                    }
                }

                Rectangle {
                    implicitWidth: upEnyxTxt.implicitWidth + 14
                    implicitHeight: 28
                    radius: root.r
                    color: upEnyxMa.containsMouse ? Theme.accent : Theme.bgDark
                    border.color: Theme.accent
                    border.width: 1
                    Text {
                        id: upEnyxTxt; anchors.centerIn: parent
                        text: I18n.t("ENYXMA GÜNCELLE", "UPDATE ENYXMA")
                        color: upEnyxMa.containsMouse ? Theme.accentOn : Theme.accent
                        font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true
                    }
                    MouseArea {
                        id: upEnyxMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: UpdateState.launchGroupUpdate("enyxma")
                    }
                }

                Rectangle {
                    implicitWidth: upAllTxt.implicitWidth + 14
                    implicitHeight: 28
                    radius: root.r
                    color: upAllMa.containsMouse ? Theme.surfaceHover : Theme.bgDark
                    border.color: Theme.borderSubtle
                    border.width: 1
                    Text {
                        id: upAllTxt; anchors.centerIn: parent
                        text: I18n.t("TÜMÜNÜ GÜNCELLE", "UPDATE ALL")
                        color: Theme.textPrimary
                        font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true
                    }
                    MouseArea {
                        id: upAllMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: UpdateState.launchGroupUpdate("all")
                    }
                }
            }

            Rectangle { visible: UpdateState.inputs.length > 0; width: parent.width; height: 1; color: Theme.borderSubtle; opacity: 0.18 }

            // Her flake girdisinin satır tablosu
            Column {
                visible: UpdateState.inputs.length > 0
                width: parent.width
                spacing: 0

                Repeater {
                    model: UpdateState.inputs
                    delegate: Item {
                        id: inpRow
                        required property var modelData
                        required property int index
                        width: parent.width
                        height: 30

                        RowLayout {
                            anchors.fill: parent
                            spacing: 8

                            Rectangle {
                                width: 6; height: 6; radius: StyleTokens.isSolid ? 0 : 3
                                color: inpRow.modelData.pinned
                                    ? Theme.textMuted
                                    : (inpRow.modelData.stale ? Theme.accent : Theme.success)
                            }

                            Text {
                                Layout.preferredWidth: 146
                                text: inpRow.modelData.name
                                color: Theme.textPrimary
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeXS
                                font.bold: inpRow.modelData.name.indexOf("enyxma") === 0
                                elide: Text.ElideRight
                            }

                            Text {
                                Layout.fillWidth: true
                                text: inpRow.modelData.ref
                                color: Theme.textMuted
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeXS
                                elide: Text.ElideRight
                            }

                            Text {
                                Layout.preferredWidth: 58
                                horizontalAlignment: Text.AlignRight
                                text: inpRow.modelData.rev
                                color: Theme.accent
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeXS
                            }

                            Text {
                                Layout.preferredWidth: 54
                                horizontalAlignment: Text.AlignRight
                                text: inpRow.modelData.pinned
                                    ? I18n.t("sabitli", "pinned")
                                    : (inpRow.modelData.ageDays + (I18n.isEn ? "d" : "g"))
                                color: inpRow.modelData.stale ? Theme.accent : Theme.textSecondary
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeXS
                                font.bold: inpRow.modelData.stale
                            }
                        }

                        Rectangle {
                            visible: inpRow.index < UpdateState.inputs.length - 1
                            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                            height: 1; color: Theme.borderSubtle; opacity: 0.14
                        }
                    }
                }
            }
        }

        // Hızlı Kopyalanabilir Komutlar
        SettingsCard {
            visible: root.subTab === 1
            title: I18n.t("Hızlı Sistem Komutları", "Quick System Commands")
            subtitle: I18n.t("Tek tıkla panoya kopyalanabilir bakım komutları", "One-click copyable maintenance commands")

            headerRight: Text {
                visible: SettingsState.copyFeedback !== ""
                text: "✓ " + SettingsState.copyFeedback
                color: Theme.success; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true
            }

            Repeater {
                model: SettingsState.maintenanceCommands
                delegate: Rectangle {
                    id: cmdRow
                    required property var modelData
                    required property int index
                    readonly property bool wasCopied: SettingsState.lastCopiedCmd === modelData.cmd
                    width: parent.width; height: 50; radius: root.r
                    color: (cmdCopyMa.containsMouse || cmdRunMa.containsMouse) ? Theme.surfaceHover : "transparent"

                    Rectangle {
                        visible: cmdRow.index < SettingsState.maintenanceCommands.length - 1
                        anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
                        height: 1; color: Theme.borderSubtle; opacity: 0.18
                    }

                    RowLayout {
                        anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; spacing: 8
                        Column {
                            Layout.fillWidth: true; spacing: 2
                            Text { text: cmdRow.modelData.label; color: Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: Theme.fontSizeSmall; font.bold: true; elide: Text.ElideRight; width: parent.width }
                            Text { text: cmdRow.modelData.cmd; color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; elide: Text.ElideMiddle; width: parent.width }
                        }

                        Rectangle {
                            visible: Array.isArray(cmdRow.modelData.argv) && cmdRow.modelData.argv.length > 0
                            implicitWidth: runBtnTxt.implicitWidth + 16; height: 28; radius: root.r
                            color: cmdRunMa.containsMouse ? Theme.accent : Theme.bgDark
                            border.color: cmdRunMa.containsMouse ? Theme.accent : Theme.borderSubtle; border.width: 1
                            Text { id: runBtnTxt; anchors.centerIn: parent; text: I18n.t("ÇALIŞTIR", "RUN"); color: cmdRunMa.containsMouse ? Theme.accentOn : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
                            MouseArea { id: cmdRunMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.runMaintenanceArgv(cmdRow.modelData.argv) }
                        }

                        Rectangle {
                            implicitWidth: cpyBtnTxt.implicitWidth + 16; height: 28; radius: root.r
                            color: cmdRow.wasCopied ? Theme.success : (cmdCopyMa.containsMouse ? Theme.surfaceActive : Theme.bgDark)
                            border.color: cmdRow.wasCopied ? Theme.success : (cmdCopyMa.containsMouse ? Theme.accent : Theme.borderSubtle); border.width: 1
                            Text {
                                id: cpyBtnTxt; anchors.centerIn: parent
                                text: cmdRow.wasCopied ? I18n.t("✓ KOPYALANDI", "✓ COPIED") : I18n.t("KOPYALA", "COPY")
                                color: cmdRow.wasCopied ? Theme.accentOn : Theme.textPrimary
                                font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true
                            }
                            MouseArea { id: cmdCopyMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.copyCommand(cmdRow.modelData.cmd) }
                        }
                    }
                }
            }
        }

        // ══════════════════════════════════════════════════════════════
        // ALT SEKME 2: ENYXMA ZAMAN MAKİNESİ (NixOS Nesil, nvd Diff ve Rollback)
        // ══════════════════════════════════════════════════════════════
        TimeMachineTab {
            width: grid.colWidth
            visible: root.subTab === 2 && SettingsState.isNixos
        }
    }
}
