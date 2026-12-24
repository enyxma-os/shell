import Quickshell
import QtQuick
import QtQuick.Layouts
import "../../services"
import "../../widgets"
import "."

/**
 * PerformancePanel — Tek Dosyalı Sistem Performans ve Depolama Paneli.
 */
EnyxmaOverlayWindow {
    id: root

    panelNamespace: "enyxma-performance"
    isOpen: PerformanceState.isOpen
    onCloseRequested: PerformanceState.close()

    contentComponent: Component {
        Item {
            anchors.fill: parent

            EnyxmaPopupCard {
                isOpen: PerformanceState.isOpen
                anchorSide: "right"
                cardWidth: StyleTokens.panelWidthWide
                contentHeight: contentCol.implicitHeight
                maxCardHeight: Math.max(280, parent.height - Theme.barHeight - 28)

                ColumnLayout {
                    id: contentCol
                    anchors {
                        top: parent.top
                        left: parent.left
                        right: parent.right
                    }
                    spacing: Theme.spacingSmall

                    EnyxmaPanelHeader {
                        icon: "󰍛"
                        title: I18n.t("Sistem", "System")
                        subtitle: PerformanceState.kernel || ""
                        onCloseClicked: PerformanceState.close()
                    }

                    // Sekmeler: Performans | Depolama
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        Repeater {
                            model: {
                                var _l = I18n.lang
                                return [
                                    { key: "performance", label: I18n.t("Performans", "Performance") },
                                    { key: "storage",     label: I18n.t("Depolama", "Storage") }
                                ]
                            }

                            delegate: Rectangle {
                                id: perfTab
                                required property var modelData
                                readonly property bool active: PerformanceState.activeTab === modelData.key
                                Layout.fillWidth: true
                                implicitHeight: 28
                                radius: Theme.radiusButton
                                color: active ? Theme.surfaceActive : (tabMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                                border.color: active ? Theme.accent : Theme.borderSubtle
                                border.width: Theme.borderWidth

                                Text {
                                    anchors.centerIn: parent
                                    text: Theme.uppercaseLabels ? I18n.upper(perfTab.modelData.label) : perfTab.modelData.label
                                    color: perfTab.active ? Theme.accent : Theme.textSecondary
                                    font.family: Theme.fontPanelBody
                                    font.pixelSize: Theme.fontSizeXS
                                    font.bold: perfTab.active
                                }

                                MouseArea {
                                    id: tabMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: PerformanceState.openTab(perfTab.modelData.key)
                                }
                            }
                        }
                    }

                    // ── SEKME 1: PERFORMANS ──────────────────────────
                    ColumnLayout {
                        Layout.fillWidth: true
                        visible: PerformanceState.activeTab === "performance"
                        spacing: 7

                        // İşlemci
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 6
                            Text {
                                text: PerformanceState.cpuModel
                                color: Theme.textPrimary
                                font.family: Theme.fontPanelBody
                                font.pixelSize: Theme.fontSizeXS
                                font.bold: true
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                            Text {
                                visible: PerformanceState.cpuTempC > 0
                                text: PerformanceState.cpuTempC + "°C"
                                color: PerformanceState.cpuTempC > 80 ? Theme.danger : Theme.textSecondary
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeXS
                            }
                            Text {
                                text: PerformanceState.cpuPercent + "%"
                                color: PerformanceState.cpuPercent > 80 ? Theme.danger : Theme.accent
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeXS
                                font.bold: true
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: StyleTokens.isSolid ? 4 : 6
                            radius: StyleTokens.isSolid ? 0 : 3
                            color: Theme.surfaceActive
                            Rectangle {
                                height: parent.height
                                radius: parent.radius
                                color: PerformanceState.cpuPercent > 80 ? Theme.danger : Theme.accent
                                width: parent.width * Math.max(0, Math.min(100, PerformanceState.cpuPercent)) / 100
                            }
                        }

                        Sparkline {
                            Layout.fillWidth: true
                            implicitHeight: 20
                            value: PerformanceState.cpuPercent
                            active: PerformanceState.isOpen && PerformanceState.activeTab === "performance"
                        }

                        Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Theme.borderSubtle; opacity: 0.5 }

                        // Bellek
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 6
                            Text {
                                text: Theme.uppercaseLabels ? I18n.upper(I18n.t("Bellek", "Memory")) : I18n.t("Bellek", "Memory")
                                color: Theme.textPrimary
                                font.family: Theme.fontPanelBody
                                font.pixelSize: Theme.fontSizeXS
                                font.bold: true
                                Layout.fillWidth: true
                            }
                            Text {
                                text: PerformanceState.memUsedGiB.toFixed(1) + " / " + PerformanceState.memTotalGiB.toFixed(1) + " GiB"
                                color: Theme.textSecondary
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeXS
                            }
                            Text {
                                text: PerformanceState.memPercent + "%"
                                color: PerformanceState.memPercent > 85 ? Theme.danger : Theme.accent
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeXS
                                font.bold: true
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: StyleTokens.isSolid ? 4 : 6
                            radius: StyleTokens.isSolid ? 0 : 3
                            color: Theme.surfaceActive
                            Rectangle {
                                height: parent.height
                                radius: parent.radius
                                color: PerformanceState.memPercent > 85 ? Theme.danger : Theme.accent
                                width: parent.width * Math.max(0, Math.min(100, PerformanceState.memPercent)) / 100
                            }
                        }

                        Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Theme.borderSubtle; opacity: 0.5 }

                        // Ekran Kartı
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 6
                            Text {
                                text: PerformanceState.gpuModel
                                color: Theme.textPrimary
                                font.family: Theme.fontPanelBody
                                font.pixelSize: Theme.fontSizeXS
                                font.bold: true
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                            Text {
                                visible: PerformanceState.gpuTempC > 0
                                text: PerformanceState.gpuTempC + "°C"
                                color: PerformanceState.gpuTempC > 82 ? Theme.danger : Theme.textSecondary
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeXS
                            }
                            Text {
                                text: PerformanceState.gpuPercent + "%"
                                color: PerformanceState.gpuPercent > 80 ? Theme.danger : Theme.accent
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeXS
                                font.bold: true
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: StyleTokens.isSolid ? 4 : 6
                            radius: StyleTokens.isSolid ? 0 : 3
                            color: Theme.surfaceActive
                            Rectangle {
                                height: parent.height
                                radius: parent.radius
                                color: PerformanceState.gpuPercent > 80 ? Theme.danger : Theme.accent
                                width: parent.width * Math.max(0, Math.min(100, PerformanceState.gpuPercent)) / 100
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 6
                            Text { text: "VRAM"; color: Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; Layout.fillWidth: true }
                            Text {
                                text: PerformanceState.vramTotalGiB > 0
                                    ? (PerformanceState.vramUsedGiB.toFixed(1) + " / " + PerformanceState.vramTotalGiB.toFixed(1) + " GiB")
                                    : "—"
                                color: Theme.textSecondary
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeXS
                            }
                            Text {
                                text: PerformanceState.vramPercent + "%"
                                color: PerformanceState.vramPercent > 85 ? Theme.danger : Theme.textPrimary
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeXS
                                font.bold: true
                            }
                        }

                        Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Theme.borderSubtle; opacity: 0.5 }

                        // Uygulamalar
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 4

                            Text {
                                text: Theme.uppercaseLabels ? I18n.upper(I18n.t("Uygulamalar", "Applications")) : I18n.t("Uygulamalar", "Applications")
                                color: Theme.textPrimary
                                font.family: Theme.fontPanelBody
                                font.pixelSize: Theme.fontSizeXS
                                font.bold: true
                                Layout.fillWidth: true
                            }

                            Repeater {
                                model: [
                                    { key: "cpu", label: "CPU" },
                                    { key: "mem", label: "RAM" }
                                ]
                                delegate: Rectangle {
                                    id: sortBtn
                                    required property var modelData
                                    readonly property bool active: PerformanceState.sortBy === modelData.key
                                    implicitWidth: Theme.scaled(48)
                                    implicitHeight: Theme.scaled(24)
                                    radius: Theme.radiusSmall
                                    color: active ? Theme.surfaceActive : Theme.surface1
                                    border.color: active ? Theme.accent : Theme.borderSubtle
                                    border.width: Theme.borderWidth
                                    Text {
                                        anchors.centerIn: parent
                                        text: sortBtn.modelData.label
                                        color: sortBtn.active ? Theme.accent : Theme.textSecondary
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                        font.bold: sortBtn.active
                                    }
                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: PerformanceState.setSortBy(sortBtn.modelData.key)
                                    }
                                }
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 6
                            Text {
                                text: Theme.uppercaseLabels ? I18n.upper(I18n.t("Uygulama", "Process")) : I18n.t("Uygulama", "Process")
                                color: Theme.textMuted
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeXS
                                Layout.fillWidth: true
                            }
                            Text { text: "CPU"; color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; horizontalAlignment: Text.AlignRight; Layout.preferredWidth: Theme.scaled(52) }
                            Text { text: "RAM"; color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; horizontalAlignment: Text.AlignRight; Layout.preferredWidth: Theme.scaled(68) }
                            Item { Layout.preferredWidth: Theme.scaled(22) }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4

                            Repeater {
                                model: PerformanceState.topProcesses
                                delegate: Rectangle {
                                    id: procRow
                                    required property var modelData
                                    Layout.fillWidth: true
                                    implicitHeight: Theme.scaled(28)
                                    radius: Theme.radiusSmall
                                    color: Theme.surface1
                                    border.color: Theme.borderSubtle
                                    border.width: Theme.borderWidth

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 8
                                        anchors.rightMargin: 6
                                        spacing: 6

                                        Text {
                                            text: procRow.modelData.name
                                            color: Theme.textPrimary
                                            font.family: Theme.fontPanelBody
                                            font.pixelSize: Theme.fontSizeXS
                                            elide: Text.ElideRight
                                            Layout.fillWidth: true
                                        }

                                        Text {
                                            text: procRow.modelData.cpuText
                                            color: PerformanceState.sortBy === "cpu" ? Theme.accent : Theme.textSecondary
                                            font.family: Theme.fontMono
                                            font.pixelSize: Theme.fontSizeXS
                                            horizontalAlignment: Text.AlignRight
                                            Layout.preferredWidth: Theme.scaled(52)
                                        }

                                        Text {
                                            text: procRow.modelData.memText
                                            color: PerformanceState.sortBy === "mem" ? Theme.accent : Theme.textSecondary
                                            font.family: Theme.fontMono
                                            font.pixelSize: Theme.fontSizeXS
                                            horizontalAlignment: Text.AlignRight
                                            Layout.preferredWidth: Theme.scaled(68)
                                        }

                                        Rectangle {
                                            implicitWidth: Theme.scaled(22)
                                            implicitHeight: Theme.scaled(20)
                                            radius: Theme.radiusSmall
                                            visible: procRow.modelData.canKill
                                            color: killMa.containsMouse ? Theme.surfaceHover : "transparent"
                                            border.color: killMa.containsMouse ? Theme.danger : Theme.borderSubtle
                                            border.width: Theme.borderWidth
                                            Text {
                                                anchors.centerIn: parent
                                                text: Theme.closeGlyph
                                                color: killMa.containsMouse ? Theme.danger : Theme.textMuted
                                                font.family: Theme.fontMono
                                                font.pixelSize: Theme.fontSizeXS
                                            }
                                            MouseArea {
                                                id: killMa
                                                anchors.fill: parent
                                                hoverEnabled: true
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: PerformanceState.killApp(procRow.modelData.pids)
                                            }
                                        }

                                        Item {
                                            visible: !procRow.modelData.canKill
                                            Layout.preferredWidth: Theme.scaled(22)
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // ── SEKME 2: DEPOLAMA ────────────────────────────
                    ColumnLayout {
                        Layout.fillWidth: true
                        visible: PerformanceState.activeTab === "storage"
                        spacing: 7

                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: rootSumCol.implicitHeight + 14
                            radius: Theme.radiusCard
                            color: Theme.surface1
                            border.color: Theme.borderSubtle
                            border.width: Theme.borderWidth

                            ColumnLayout {
                                id: rootSumCol
                                anchors.fill: parent
                                anchors.margins: 7
                                spacing: 4

                                RowLayout {
                                    Layout.fillWidth: true
                                    Text {
                                        text: (Theme.uppercaseLabels ? I18n.upper(I18n.t("Ana Disk", "Root Disk")) : I18n.t("Ana Disk", "Root Disk")) + " · " + StorageState.rootMount
                                        color: Theme.textPrimary
                                        font.family: Theme.fontPanelBody
                                        font.pixelSize: Theme.fontSizeXS
                                        font.bold: true
                                        Layout.fillWidth: true
                                    }
                                    Text {
                                        text: StorageState.rootPercent + "%"
                                        color: StorageState.rootPercent > 85 ? Theme.danger : Theme.accent
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                        font.bold: true
                                    }
                                }

                                Rectangle {
                                    Layout.fillWidth: true
                                    implicitHeight: StyleTokens.isSolid ? 4 : 6
                                    radius: StyleTokens.isSolid ? 0 : 3
                                    color: Theme.surfaceActive
                                    Rectangle {
                                        height: parent.height
                                        radius: parent.radius
                                        color: StorageState.rootPercent > 85 ? Theme.danger : Theme.accent
                                        width: parent.width * Math.max(0, Math.min(100, StorageState.rootPercent)) / 100
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    Text {
                                        text: I18n.t("Kullanılan: ", "Used: ") + StorageState.rootUsedGiB.toFixed(1) + " GiB"
                                        color: Theme.textSecondary
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                        Layout.fillWidth: true
                                    }
                                    Text {
                                        text: I18n.t("Boş: ", "Free: ") + StorageState.rootFreeGiB.toFixed(1) + " GiB"
                                        color: Theme.textSecondary
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                    }
                                    Text {
                                        text: "/ " + StorageState.rootTotalGiB.toFixed(1) + " GiB"
                                        color: Theme.textMuted
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                    }
                                }
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: (Theme.uppercaseLabels ? I18n.upper(I18n.t("Sürücüler", "Drives")) : I18n.t("Sürücüler", "Drives")) + " · " + StorageState.driveCount
                                color: Theme.textSecondary
                                font.family: Theme.fontPanelBody
                                font.pixelSize: Theme.fontSizeXS
                                font.bold: true
                                Layout.fillWidth: true
                            }
                            Rectangle {
                                implicitWidth: refLbl.implicitWidth + 14
                                implicitHeight: 22
                                radius: Theme.radiusSmall
                                color: refMa.containsMouse ? Theme.surfaceHover : Theme.surface2
                                border.color: refMa.containsMouse ? Theme.accent : Theme.borderSubtle
                                border.width: Theme.borderWidth
                                Text {
                                    id: refLbl
                                    anchors.centerIn: parent
                                    text: Theme.uppercaseLabels ? I18n.upper(I18n.t("Yenile", "Refresh")) : I18n.t("Yenile", "Refresh")
                                    color: Theme.accent
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.fontSizeXS
                                    font.bold: true
                                }
                                MouseArea { id: refMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: StorageState.refresh() }
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            visible: StorageState.actionError.length > 0
                            text: "! " + StorageState.actionError
                            color: Theme.danger
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            wrapMode: Text.WordWrap
                        }

                        ListView {
                            id: driveList
                            Layout.fillWidth: true
                            Layout.preferredHeight: Math.min(260, Math.max(44, contentHeight))
                            clip: true
                            spacing: 4
                            model: StorageState.drives

                            delegate: Rectangle {
                                id: drvRow
                                required property var modelData
                                width: driveList.width
                                implicitHeight: drvCol.implicitHeight + 12
                                radius: Theme.radiusButton
                                color: drvMa.containsMouse && modelData.mounted ? Theme.surfaceHover : Theme.surface1
                                border.color: Theme.borderSubtle
                                border.width: Theme.borderWidth

                                MouseArea {
                                    id: drvMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: drvRow.modelData.mounted ? Qt.PointingHandCursor : Qt.ArrowCursor
                                    onClicked: if (drvRow.modelData.mounted) StorageState.openMount(drvRow.modelData.mountPoint)
                                }

                                ColumnLayout {
                                    id: drvCol
                                    anchors.fill: parent
                                    anchors.margins: 6
                                    spacing: 3

                                    RowLayout {
                                        Layout.fillWidth: true
                                        Text {
                                            text: StorageState.driveTypeIcon(drvRow.modelData.driveType) + " " + drvRow.modelData.model
                                            color: Theme.textPrimary
                                            font.family: Theme.fontPanelBody
                                            font.pixelSize: Theme.fontSizeXS
                                            font.bold: true
                                            elide: Text.ElideRight
                                            Layout.fillWidth: true
                                        }
                                        Text {
                                            text: StorageState.formatCapacity(drvRow.modelData.size)
                                            color: Theme.accent
                                            font.family: Theme.fontMono
                                            font.pixelSize: Theme.fontSizeXS
                                        }
                                    }

                                    RowLayout {
                                        Layout.fillWidth: true
                                        Text {
                                            text: drvRow.modelData.media
                                                + (drvRow.modelData.fileSystems ? (" · " + drvRow.modelData.fileSystems) : "")
                                                + " · " + drvRow.modelData.state
                                                + (drvRow.modelData.mounted && drvRow.modelData.percent >= 0 ? (" · " + I18n.pct(drvRow.modelData.percent)) : "")
                                            color: Theme.textSecondary
                                            font.family: Theme.fontMono
                                            font.pixelSize: Theme.fontSizeXS
                                            elide: Text.ElideRight
                                            Layout.fillWidth: true
                                        }
                                        Text {
                                            visible: drvRow.modelData.mounted && drvRow.modelData.freeBytes >= 0
                                            text: StorageState.formatFree(drvRow.modelData.freeBytes)
                                            color: Theme.textMuted
                                            font.family: Theme.fontMono
                                            font.pixelSize: Theme.fontSizeXS
                                        }
                                    }

                                    RowLayout {
                                        Layout.fillWidth: true
                                        visible: drvRow.modelData.removable && drvRow.modelData.partPath !== ""
                                        spacing: 4

                                        Rectangle {
                                            implicitWidth: mntTxt.implicitWidth + 14
                                            implicitHeight: 20
                                            radius: Theme.radiusSmall
                                            color: Theme.surfaceActive
                                            border.color: Theme.accent
                                            border.width: Theme.borderWidth
                                            Text {
                                                id: mntTxt
                                                anchors.centerIn: parent
                                                text: drvRow.modelData.mounted ? I18n.t("Ayır", "Unmount") : I18n.t("Bağla", "Mount")
                                                color: Theme.accent
                                                font.family: Theme.fontMono
                                                font.pixelSize: Theme.fontSizeXS
                                                font.bold: true
                                            }
                                            MouseArea {
                                                anchors.fill: parent
                                                cursorShape: Qt.PointingHandCursor
                                                enabled: !StorageState.actionBusy
                                                onClicked: {
                                                    if (drvRow.modelData.mounted) StorageState.unmountDrive(drvRow.modelData.partPath)
                                                    else StorageState.mountDrive(drvRow.modelData.partPath)
                                                }
                                            }
                                        }

                                        Rectangle {
                                            visible: drvRow.modelData.diskPath !== ""
                                            implicitWidth: ejTxt.implicitWidth + 14
                                            implicitHeight: 20
                                            radius: Theme.radiusSmall
                                            color: Theme.surfaceActive
                                            border.color: Theme.borderSubtle
                                            border.width: Theme.borderWidth
                                            Text {
                                                id: ejTxt
                                                anchors.centerIn: parent
                                                text: I18n.t("Çıkar", "Eject")
                                                color: Theme.textSecondary
                                                font.family: Theme.fontMono
                                                font.pixelSize: Theme.fontSizeXS
                                                font.bold: true
                                            }
                                            MouseArea {
                                                anchors.fill: parent
                                                cursorShape: Qt.PointingHandCursor
                                                enabled: !StorageState.actionBusy
                                                onClicked: StorageState.ejectDrive(drvRow.modelData.diskPath, drvRow.modelData.mounted ? drvRow.modelData.partPath : "")
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
