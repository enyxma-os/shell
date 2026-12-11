import QtQuick
import QtQuick.Layouts
import "../../services"

/**
 * UsageSettingsSection — Ayarlar > Kullanım (Ekran Süresi ve Sistem Çalışma Süresi).
 * Hem Gotham 2.0 (cardRadius: 0) hem Dinamik Matugen (cardRadius: Theme.radiusWidget) ile uyumludur.
 */
ColumnLayout {
    id: root

    property real cardRadius: Theme.radiusWidget
    spacing: 14

    // ── 1. Üst Özet Kartları (3 KPI) ─────────────────────────────────
    RowLayout {
        Layout.fillWidth: true
        spacing: 10

        // Seçili Gün / Bugün Etkin
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 78
            radius: root.cardRadius
            color: Theme.surface1
            border.width: 1
            border.color: Theme.borderSubtle

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 4

                Text {
                    text: ScreenTimeState.isViewingToday
                        ? I18n.t("BUGÜN ETKİN", "ACTIVE TODAY")
                        : ScreenTimeState.selectedDateLabel.toUpperCase()
                    color: Theme.textMuted
                    font.family: Theme.fontMono
                    font.pixelSize: 9
                    font.bold: true
                    font.letterSpacing: 1.2
                }

                Text {
                    text: ScreenTimeState.fmtDuration(ScreenTimeState.selectedTotal)
                    color: Theme.accent
                    font.family: Theme.fontMono
                    font.pixelSize: 22
                    font.bold: true
                }
            }
        }

        // Sistem Açık Kalma Süresi (/proc/uptime)
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 78
            radius: root.cardRadius
            color: Theme.surface1
            border.width: 1
            border.color: Theme.borderSubtle

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 4

                Text {
                    text: I18n.t("SİSTEM AÇIK SÜRESİ", "SYSTEM UPTIME")
                    color: Theme.textMuted
                    font.family: Theme.fontMono
                    font.pixelSize: 9
                    font.bold: true
                    font.letterSpacing: 1.2
                }

                Text {
                    text: ScreenTimeState.fmtDuration(ScreenTimeState.uptimeSeconds)
                    color: Theme.textPrimary
                    font.family: Theme.fontMono
                    font.pixelSize: 22
                    font.bold: true
                }
            }
        }

        // Son 7 Gün Toplam
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 78
            radius: root.cardRadius
            color: Theme.surface1
            border.width: 1
            border.color: Theme.borderSubtle

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 4

                Text {
                    text: I18n.t("SON 7 GÜN TOPLAM", "LAST 7 DAYS TOTAL")
                    color: Theme.textMuted
                    font.family: Theme.fontMono
                    font.pixelSize: 9
                    font.bold: true
                    font.letterSpacing: 1.2
                }

                Text {
                    text: ScreenTimeState.fmtDuration(ScreenTimeState.weeklyTotal)
                    color: Theme.textPrimary
                    font.family: Theme.fontMono
                    font.pixelSize: 22
                    font.bold: true
                }
            }
        }
    }

    // ── 2. Tıklanabilir 7 Günlük Grafik ──────────────────────────────
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: chartCol.implicitHeight + 24
        radius: root.cardRadius
        color: Theme.surface1
        border.width: 1
        border.color: Theme.borderSubtle

        ColumnLayout {
            id: chartCol
            anchors.fill: parent
            anchors.margins: 12
            spacing: 10

            RowLayout {
                Layout.fillWidth: true

                Text {
                    text: I18n.t("HAFTALIK DAĞILIM", "WEEKLY BREAKDOWN")
                    color: Theme.textSecondary
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                    font.bold: true
                    font.letterSpacing: 1.4
                    Layout.fillWidth: true
                }

                Text {
                    text: I18n.t("Detay için güne tıkla", "Click any day for details")
                    color: Theme.textMuted
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeXS
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: 136
                Layout.minimumHeight: 136
                spacing: 8

                Repeater {
                    model: ScreenTimeState.weekly

                    delegate: Rectangle {
                        id: dayCol
                        required property var modelData
                        readonly property bool sel: modelData.isSelected
                        readonly property real ratio: Math.min(1.0, modelData.total / Math.max(1, ScreenTimeState.weeklyMax))

                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: root.cardRadius > 0 ? Math.min(6, root.cardRadius) : 0
                        color: sel ? Theme.surfaceActive : (dayMa.containsMouse ? Theme.surfaceHover : "transparent")
                        border.width: sel ? 1 : 0
                        border.color: sel ? Theme.accent : "transparent"

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 6
                            spacing: 4

                            // Süre etiketi
                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: dayCol.modelData.total > 0 ? ScreenTimeState.fmtDuration(dayCol.modelData.total) : "—"
                                color: dayCol.sel ? Theme.accent : Theme.textMuted
                                font.family: Theme.fontMono
                                font.pixelSize: 9
                                font.bold: dayCol.sel
                            }

                            // Çubuk alanı
                            Item {
                                Layout.fillWidth: true
                                Layout.fillHeight: true

                                Rectangle {
                                    anchors.bottom: parent.bottom
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    width: Math.min(34, parent.width - 8)
                                    height: dayCol.modelData.total > 0 ? Math.max(8, Math.round(parent.height * dayCol.ratio)) : 4
                                    radius: root.cardRadius > 0 ? 4 : 0
                                    color: dayCol.sel ? Theme.accent
                                        : (dayCol.modelData.total > 0 ? Theme.textSecondary : Theme.surface2)
                                    opacity: dayCol.sel ? 1.0 : (dayCol.modelData.total > 0 ? 0.55 : 0.4)

                                    Behavior on height {
                                        enabled: !Theme.reduceMotion
                                        NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutQuint }
                                    }
                                }
                            }

                            // Gün + tarih
                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: dayCol.modelData.label + " " + dayCol.modelData.dayNum
                                color: dayCol.sel ? Theme.textPrimary : (dayCol.modelData.isToday ? Theme.accent : Theme.textMuted)
                                font.family: Theme.fontMono
                                font.pixelSize: 9
                                font.bold: dayCol.sel || dayCol.modelData.isToday
                            }
                        }

                        MouseArea {
                            id: dayMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: ScreenTimeState.selectDay(dayCol.modelData.key)
                        }
                    }
                }
            }
        }
    }

    // ── 3. En Çok Kullanılan Uygulamalar ─────────────────────────────
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: appsCol.implicitHeight + 24
        radius: root.cardRadius
        color: Theme.surface1
        border.width: 1
        border.color: Theme.borderSubtle

        ColumnLayout {
            id: appsCol
            anchors.fill: parent
            anchors.margins: 12
            spacing: 10

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: I18n.t("UYGULAMA DAĞILIMI", "APP BREAKDOWN") + "  ·  " + ScreenTimeState.selectedDateLabel.toUpperCase()
                    color: Theme.textSecondary
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                    font.bold: true
                    font.letterSpacing: 1.4
                    Layout.fillWidth: true
                }

                // Seçili günü sıfırla
                Rectangle {
                    implicitWidth: resetDayLbl.implicitWidth + 14
                    implicitHeight: 24
                    radius: root.cardRadius > 0 ? 4 : 0
                    color: resetDayMa.containsMouse ? Theme.surfaceHover : Theme.surface2
                    border.width: 1
                    border.color: Theme.borderSubtle

                    Text {
                        id: resetDayLbl
                        anchors.centerIn: parent
                        text: I18n.t("GÜNÜ SIFIRLA", "RESET DAY")
                        color: Theme.textSecondary
                        font.family: Theme.fontMono
                        font.pixelSize: 9
                        font.bold: true
                    }

                    MouseArea {
                        id: resetDayMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: ScreenTimeState.resetSelectedDay()
                    }
                }

                // Tüm geçmişi temizle
                Rectangle {
                    implicitWidth: clearAllLbl.implicitWidth + 14
                    implicitHeight: 24
                    radius: root.cardRadius > 0 ? 4 : 0
                    color: clearAllMa.containsMouse ? Theme.danger : Theme.surface2
                    border.width: 1
                    border.color: clearAllMa.containsMouse ? Theme.danger : Theme.borderSubtle

                    Text {
                        id: clearAllLbl
                        anchors.centerIn: parent
                        text: I18n.t("TÜMÜNÜ SİL", "CLEAR ALL")
                        color: clearAllMa.containsMouse ? Theme.accentOn : Theme.textSecondary
                        font.family: Theme.fontMono
                        font.pixelSize: 9
                        font.bold: true
                    }

                    MouseArea {
                        id: clearAllMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: ScreenTimeState.clearAll()
                    }
                }
            }

            Text {
                visible: ScreenTimeState.selectedApps.length === 0
                text: I18n.t("Bu gün için kaydedilmiş uygulama kullanımı yok.", "No recorded application usage for this day.")
                color: Theme.textMuted
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall
            }

            Repeater {
                model: ScreenTimeState.selectedApps

                delegate: ColumnLayout {
                    id: appRow
                    required property var modelData
                    Layout.fillWidth: true
                    spacing: 4

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Image {
                            visible: appRow.modelData.icon !== ""
                            source: appRow.modelData.icon
                            width: 16
                            height: 16
                            sourceSize: Qt.size(16, 16)
                            fillMode: Image.PreserveAspectFit
                        }

                        Text {
                            visible: appRow.modelData.icon === ""
                            text: "󰣆"
                            color: Theme.accent
                            font.family: Theme.fontMono
                            font.pixelSize: 13
                        }

                        Text {
                            text: appRow.modelData.name
                            color: Theme.textPrimary
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeSmall
                            font.bold: true
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }

                        Text {
                            text: "%" + appRow.modelData.pct
                            color: Theme.textMuted
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                        }

                        Text {
                            text: ScreenTimeState.fmtDuration(appRow.modelData.seconds)
                            color: Theme.textSecondary
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeSmall
                            font.bold: true
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 4
                        radius: root.cardRadius > 0 ? 2 : 0
                        color: Theme.surface2
                        clip: true

                        Rectangle {
                            height: parent.height
                            width: Math.max(6, parent.width * (appRow.modelData.seconds / ScreenTimeState.selectedTopSeconds))
                            radius: parent.radius
                            color: Theme.accent
                        }
                    }
                }
            }
        }
    }

    // Kalıcı dosya yolu notu
    Text {
        text: I18n.t("Kayıt dosyası: ", "State file: ") + ScreenTimeState.statePath
        color: Theme.textMuted
        font.family: Theme.fontMono
        font.pixelSize: 9
        elide: Text.ElideMiddle
        Layout.fillWidth: true
    }
}
