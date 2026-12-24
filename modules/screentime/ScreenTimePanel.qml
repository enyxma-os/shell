import QtQuick
import QtQuick.Layouts
import "../../services"
import "../../widgets"
import "."

/**
 * ScreenTimePanel — Enyxma Time (Ekran Süresi) bağımsız üst bar açılır paneli.
 *
 * Üç görünüm (tek hafif yüzey, sıfır spagetti):
 *   • today    — Halka grafik (Donut) + uygulama listesi + sayfalanabilir haftalık trend + 3 içgörü
 *   • year     — Yıllık toplam + ay bazında çubuklar + 4 özet kartı (aktif gün, seri, ortalama, uptime)
 *   • settings — Günlük hedef (Kapalı / 4s / 6s / 8s) + veri sıfırlama
 */
EnyxmaOverlayWindow {
    id: root
    panelNamespace: "enyxma-screentime"
    isOpen: ScreenTimeState.isOpen
    onCloseRequested: ScreenTimeState.close()

    contentComponent: timePanelContent

    Component {
        id: timePanelContent

        Item {
            id: contentRoot
            anchors.fill: parent
            readonly property real cardR: StyleTokens.isSolid ? 0 : Theme.radiusWidget
            readonly property real pillR: StyleTokens.isSolid ? 0 : Theme.radiusSmall

            Rectangle {
                id: panelCard
                anchors {
                    top: parent.top
                    topMargin: ScreenTimeState.isOpen ? Theme.panelTopMargin : Math.max(0, Theme.panelTopMargin - 14)
                    right: parent.right
                    rightMargin: Theme.panelRightMargin
                }
                width: 428
                implicitHeight: bodyCol.implicitHeight + 28
                color: Theme.bgPanel
                radius: StyleTokens.isSolid ? 0 : Theme.radiusPanel
                border.width: 1
                border.color: StyleTokens.isSolid ? Theme.borderFocus : Theme.borderSubtle
                clip: true

        Behavior on anchors.topMargin {
            enabled: !Theme.reduceMotion
            NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutQuint }
        }

        // Solid üst 2px vurgu çizgisi
        Rectangle {
            visible: StyleTokens.isSolid
            anchors { left: parent.left; right: parent.right; top: parent.top }
            height: 2
            color: Theme.accent
        }

        MouseArea {
            anchors.fill: parent
            preventStealing: true
        }

        ColumnLayout {
            id: bodyCol
            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                margins: 14
            }
            spacing: 12

            // ── ÜST BAŞLIK (Hero Header) ─────────────────────────────
            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Text {
                    text: ScreenTimeState.viewMode === "year" ? "󰃭" : (ScreenTimeState.viewMode === "settings" ? "󰒓" : "󰔟")
                    color: Theme.accent
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontPx(22)
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 1

                    Text {
                        text: ScreenTimeState.viewMode === "year"
                            ? ScreenTimeState.fmtCompact(ScreenTimeState.yearlyTotal)
                            : (ScreenTimeState.viewMode === "settings"
                                ? I18n.t("ENYXMA TIME", "ENYXMA TIME")
                                : ScreenTimeState.fmtCompact(ScreenTimeState.selectedTotal))
                        color: Theme.textPrimary
                        font.family: Theme.fontDisplay
                        font.pixelSize: Theme.fontPx(18)
                        font.bold: true
                    }

                    Text {
                        text: ScreenTimeState.viewMode === "year"
                            ? (String(ScreenTimeState.currentYear) + "  ·  " + I18n.t("Yıllık Özet", "Yearly Overview"))
                            : (ScreenTimeState.viewMode === "settings"
                                ? I18n.t("Hedef ve Veri Yönetimi", "Goals & Data")
                                : ScreenTimeState.selectedDateLabel)
                        color: Theme.textMuted
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                    }
                }

                // Yıllık / Geri
                Rectangle {
                    implicitWidth: yrLbl.implicitWidth + 16
                    implicitHeight: 26
                    radius: contentRoot.pillR
                    color: ScreenTimeState.viewMode === "year" ? Theme.accent : (yrMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                    border.width: 1
                    border.color: ScreenTimeState.viewMode === "year" ? Theme.accent : Theme.borderSubtle

                    Text {
                        id: yrLbl
                        anchors.centerIn: parent
                        text: ScreenTimeState.viewMode === "year" ? I18n.t("← Geri", "← Back") : I18n.t("Yıllık", "Year")
                        color: ScreenTimeState.viewMode === "year" ? Theme.accentOn : Theme.textPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                        font.bold: true
                    }

                    MouseArea {
                        id: yrMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: ScreenTimeState.viewMode = (ScreenTimeState.viewMode === "year" ? "today" : "year")
                    }
                }

                // Hedef / Ayarlar
                Rectangle {
                    width: 26; height: 26
                    radius: contentRoot.pillR
                    color: ScreenTimeState.viewMode === "settings" ? Theme.accent : (cfgMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                    border.width: 1
                    border.color: ScreenTimeState.viewMode === "settings" ? Theme.accent : Theme.borderSubtle

                    Text {
                        anchors.centerIn: parent
                        text: "󰒓"
                        color: ScreenTimeState.viewMode === "settings" ? Theme.accentOn : Theme.textSecondary
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeNormal
                    }

                    MouseArea {
                        id: cfgMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: ScreenTimeState.viewMode = (ScreenTimeState.viewMode === "settings" ? "today" : "settings")
                    }
                }
            }

            // ═════════════════════════════════════════════════════════
            // GÖRÜNÜM 1: BUGÜN / SEÇİLİ GÜN (Donut + Haftalık Trend + İçgörüler)
            // ═════════════════════════════════════════════════════════
            ColumnLayout {
                visible: ScreenTimeState.viewMode === "today"
                Layout.fillWidth: true
                spacing: 12

                // Günlük hedef ince çubuğu (hedef açıksa)
                ColumnLayout {
                    visible: ScreenTimeState.dailyGoalHours > 0 && ScreenTimeState.isViewingToday
                    Layout.fillWidth: true
                    spacing: 4

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: I18n.t("GÜNLÜK HEDEF", "DAILY GOAL") + " · " + ScreenTimeState.dailyGoalHours + I18n.t("s", "h")
                            color: Theme.textMuted
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            font.bold: true
                            Layout.fillWidth: true
                        }
                        Text {
                            text: Math.round(ScreenTimeState.goalProgress * 100) + "%"
                            color: ScreenTimeState.goalReached ? Theme.danger : Theme.accent
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            font.bold: true
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 4
                        radius: contentRoot.pillR > 0 ? 2 : 0
                        color: Theme.surface2
                        clip: true
                        Rectangle {
                            height: parent.height
                            width: Math.max(4, parent.width * ScreenTimeState.goalProgress)
                            radius: parent.radius
                            color: ScreenTimeState.goalReached ? Theme.danger : Theme.accent
                        }
                    }
                }

                // Halka Grafik + Renkli Uygulama Listesi
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 14

                    TimeDonut {
                        items: ScreenTimeState.selectedApps
                        totalSeconds: ScreenTimeState.selectedTotal
                        centerTitle: ScreenTimeState.selectedShortDate
                        centerValue: ScreenTimeState.fmtCompact(ScreenTimeState.selectedTotal)
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        Text {
                            visible: ScreenTimeState.selectedApps.length === 0
                            text: I18n.t("Bu gün için kayıt yok.", "No activity recorded.")
                            color: Theme.textMuted
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeSmall
                        }

                        Repeater {
                            model: ScreenTimeState.selectedApps
                            delegate: RowLayout {
                                id: legRow
                                required property var modelData
                                required property int index
                                Layout.fillWidth: true
                                spacing: 7

                                Rectangle {
                                    width: 8; height: 8; radius: StyleTokens.isSolid ? 0 : 4
                                    color: Theme.chartPalette[legRow.index % Theme.chartPalette.length]
                                }

                                Text {
                                    text: legRow.modelData.name
                                    color: Theme.textPrimary
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSizeSmall
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }

                                Text {
                                    text: ScreenTimeState.fmtCompact(legRow.modelData.seconds)
                                    color: Theme.textSecondary
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.fontSizeXS
                                    font.bold: true
                                }
                            }
                        }
                    }
                }

                Rectangle { Layout.fillWidth: true; height: 1; color: Theme.borderSubtle }

                // Sayfalanabilir Haftalık Trend (< 8 – 14 Ara >)
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        Text {
                            text: "‹"
                            color: prevMa.containsMouse ? Theme.accent : Theme.textSecondary
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeLarge
                            font.bold: true
                            MouseArea {
                                id: prevMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: ScreenTimeState.prevWeek()
                            }
                        }

                        Text {
                            text: ScreenTimeState.weekRangeLabel
                            color: Theme.textPrimary
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            font.bold: true
                        }

                        Text {
                            text: "›"
                            color: ScreenTimeState.weekOffset < 0
                                ? (nextMa.containsMouse ? Theme.accent : Theme.textSecondary)
                                : Theme.textMuted
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeLarge
                            font.bold: true
                            MouseArea {
                                id: nextMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: ScreenTimeState.weekOffset < 0 ? Qt.PointingHandCursor : Qt.ArrowCursor
                                onClicked: ScreenTimeState.nextWeek()
                            }
                        }

                        Item { Layout.fillWidth: true }

                        Text {
                            text: ScreenTimeState.fmtCompact(ScreenTimeState.weeklyTotal)
                            color: Theme.accent
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            font.bold: true
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.preferredHeight: Theme.scaled(108)
                        Layout.minimumHeight: Theme.scaled(108)
                        spacing: 6

                        Repeater {
                            model: ScreenTimeState.weekly
                            delegate: Rectangle {
                                id: wkBar
                                required property var modelData
                                readonly property bool sel: modelData.isSelected
                                readonly property real ratio: Math.min(1.0, modelData.total / Math.max(1, ScreenTimeState.weeklyMax))

                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                radius: contentRoot.pillR
                                color: sel ? Theme.surfaceActive : (wkMa.containsMouse ? Theme.surfaceHover : "transparent")
                                border.width: sel ? 1 : 0
                                border.color: sel ? Theme.accent : "transparent"

                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: 4
                                    spacing: 4

                                    Item {
                                        Layout.fillWidth: true
                                        Layout.fillHeight: true

                                        Rectangle {
                                            anchors.bottom: parent.bottom
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            width: Math.min(26, parent.width - 6)
                                            height: wkBar.modelData.total > 0 ? Math.max(6, Math.round(parent.height * wkBar.ratio)) : 3
                                            radius: StyleTokens.isSolid ? 0 : 4
                                            color: wkBar.sel ? Theme.accent
                                                : (wkBar.modelData.total > 0 ? Theme.textSecondary : Theme.surface2)
                                            opacity: wkBar.sel ? 1.0 : (wkBar.modelData.total > 0 ? 0.55 : 0.35)
                                        }
                                    }

                                    Text {
                                        Layout.alignment: Qt.AlignHCenter
                                        text: wkBar.modelData.label
                                        color: wkBar.sel ? Theme.textPrimary : (wkBar.modelData.isToday ? Theme.accent : Theme.textMuted)
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                        font.bold: wkBar.sel || wkBar.modelData.isToday
                                    }
                                }

                                MouseArea {
                                    id: wkMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: ScreenTimeState.selectDay(wkBar.modelData.key)
                                }
                            }
                        }
                    }
                }

                Rectangle { Layout.fillWidth: true; height: 1; color: Theme.borderSubtle }

                // 3 İçgörü Satırı
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    // Lider Uygulama
                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: "★  " + I18n.t("En çok kullanılan", "Top app")
                            color: Theme.textSecondary
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeXS
                            Layout.fillWidth: true
                        }
                        Text {
                            text: ScreenTimeState.selectedApps.length > 0
                                ? (ScreenTimeState.selectedApps[0].name + " · %" + ScreenTimeState.selectedApps[0].pct + " · " + ScreenTimeState.fmtCompact(ScreenTimeState.selectedApps[0].seconds))
                                : "—"
                            color: Theme.textPrimary
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            font.bold: true
                        }
                    }

                    // Önceki Güne Göre
                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: (ScreenTimeState.vsPreviousDay >= 0 ? "↗  " : "↘  ") + I18n.t("Önceki güne göre", "vs Previous day")
                            color: Theme.textSecondary
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeXS
                            Layout.fillWidth: true
                        }
                        Text {
                            readonly property int diff: ScreenTimeState.vsPreviousDay
                            text: (diff >= 0 ? "+ " : "− ") + ScreenTimeState.fmtCompact(Math.abs(diff))
                            color: diff >= 0 ? Theme.accent : Theme.success
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            font.bold: true
                        }
                    }

                    // Haftanın En Yoğun Günü
                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: "☆  " + I18n.t("En yoğun gün", "Busiest day")
                            color: Theme.textSecondary
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeXS
                            Layout.fillWidth: true
                        }
                        Text {
                            text: ScreenTimeState.busiestWeekDay
                                ? (ScreenTimeState.busiestWeekDay.label + " " + ScreenTimeState.busiestWeekDay.dayNum + " · " + ScreenTimeState.fmtCompact(ScreenTimeState.busiestWeekDay.total))
                                : "—"
                            color: Theme.textPrimary
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            font.bold: true
                        }
                    }
                }
            }

            // ═════════════════════════════════════════════════════════
            // GÖRÜNÜM 2: YILLIK ÖZET (Aylık Çubuklar + 4 İçgörü Kartı)
            // ═════════════════════════════════════════════════════════
            ColumnLayout {
                visible: ScreenTimeState.viewMode === "year"
                Layout.fillWidth: true
                spacing: 12

                // Aylık Yatay Çubuklar
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Repeater {
                        model: ScreenTimeState.monthlyTotals
                        delegate: RowLayout {
                            id: mRow
                            required property var modelData
                            Layout.fillWidth: true
                            spacing: 8

                            Text {
                                text: mRow.modelData.label
                                color: mRow.modelData.isCurrent ? Theme.accent : Theme.textSecondary
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeXS
                                font.bold: mRow.modelData.isCurrent
                                Layout.preferredWidth: 28
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                height: 10
                                radius: StyleTokens.isSolid ? 0 : 4
                                color: Theme.surface2
                                clip: true

                                Rectangle {
                                    height: parent.height
                                    width: Math.max(4, parent.width * mRow.modelData.ratio)
                                    radius: parent.radius
                                    color: mRow.modelData.isCurrent ? Theme.accent : Theme.secondary
                                }
                            }

                            Text {
                                text: ScreenTimeState.fmtCompact(mRow.modelData.total)
                                color: Theme.textPrimary
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeXS
                                font.bold: true
                                Layout.preferredWidth: 52
                                horizontalAlignment: Text.AlignRight
                            }
                        }
                    }
                }

                // 2x2 Yıllık İçgörü Kartları
                GridLayout {
                    Layout.fillWidth: true
                    columns: 2
                    rowSpacing: 8
                    columnSpacing: 8

                    Repeater {
                        model: {
                            var _l = I18n.lang
                            return [
                                { title: I18n.t("AKTİF GÜNLER", "ACTIVE DAYS"), value: ScreenTimeState.activeDayCount + I18n.t(" gün", " days") },
                                { title: I18n.t("EN UZUN SERİ", "LONGEST STREAK"), value: ScreenTimeState.longestStreak + I18n.t(" gün", " days") },
                                { title: I18n.t("GÜNLÜK ORTALAMA", "DAILY AVERAGE"), value: ScreenTimeState.fmtCompact(ScreenTimeState.dailyAverage) },
                                { title: I18n.t("SİSTEM AÇIK SÜRESİ", "SYSTEM UPTIME"), value: ScreenTimeState.fmtCompact(ScreenTimeState.uptimeSeconds) }
                            ]
                        }
                        delegate: Rectangle {
                            required property var modelData
                            Layout.fillWidth: true
                            implicitHeight: 60
                            radius: contentRoot.cardR
                            color: Theme.surface1
                            border.width: 1
                            border.color: Theme.borderSubtle

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 10
                                spacing: 3

                                Text {
                                    text: modelData.title
                                    color: Theme.textMuted
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.fontSizeXS
                                    font.bold: true
                                }
                                Text {
                                    text: modelData.value
                                    color: Theme.textPrimary
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.iconSm
                                    font.bold: true
                                }
                            }
                        }
                    }
                }
            }

            // ═════════════════════════════════════════════════════════
            // GÖRÜNÜM 3: HEDEF VE VERİ YÖNETİMİ
            // ═════════════════════════════════════════════════════════
            ColumnLayout {
                visible: ScreenTimeState.viewMode === "settings"
                Layout.fillWidth: true
                spacing: 12

                // Günlük Hedef Seçici
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: goalCfgCol.implicitHeight + 20
                    radius: contentRoot.cardR
                    color: Theme.surface1
                    border.width: 1
                    border.color: Theme.borderSubtle

                    ColumnLayout {
                        id: goalCfgCol
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 8

                        Text {
                            text: I18n.t("GÜNLÜK EKRAN SÜRESİ HEDEFİ", "DAILY SCREEN TIME GOAL")
                            color: Theme.textSecondary
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            font.bold: true
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 6

                            Repeater {
                                model: [
                                    { h: 0, label: I18n.t("Kapalı", "Off") },
                                    { h: 4, label: I18n.t("4 saat", "4h") },
                                    { h: 6, label: I18n.t("6 saat", "6h") },
                                    { h: 8, label: I18n.t("8 saat", "8h") }
                                ]
                                delegate: Rectangle {
                                    id: gBtn
                                    required property var modelData
                                    readonly property bool sel: ScreenTimeState.dailyGoalHours === modelData.h
                                    Layout.fillWidth: true
                                    implicitHeight: 30
                                    radius: contentRoot.pillR
                                    color: sel ? Theme.accent : (gBtnMa.containsMouse ? Theme.surfaceHover : Theme.surface2)
                                    border.width: 1
                                    border.color: sel ? Theme.accent : Theme.borderSubtle

                                    Text {
                                        anchors.centerIn: parent
                                        text: gBtn.modelData.label
                                        color: gBtn.sel ? Theme.accentOn : Theme.textPrimary
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                        font.bold: gBtn.sel
                                    }

                                    MouseArea {
                                        id: gBtnMa
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: ScreenTimeState.setDailyGoal(gBtn.modelData.h)
                                    }
                                }
                            }
                        }
                    }
                }

                // Veri Sıfırlama
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: dangerCol.implicitHeight + 20
                    radius: contentRoot.cardR
                    color: Theme.surface1
                    border.width: 1
                    border.color: Theme.borderSubtle

                    ColumnLayout {
                        id: dangerCol
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 8

                        Text {
                            text: I18n.t("VERİ YÖNETİMİ", "DATA MANAGEMENT")
                            color: Theme.textSecondary
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            font.bold: true
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: 30
                                radius: contentRoot.pillR
                                color: rstMa.containsMouse ? Theme.surfaceHover : Theme.surface2
                                border.width: 1
                                border.color: Theme.borderSubtle

                                Text {
                                    anchors.centerIn: parent
                                    text: I18n.t("SEÇİLİ GÜNÜ SIFIRLA", "RESET DAY")
                                    color: Theme.textPrimary
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.fontSizeXS
                                    font.bold: true
                                }

                                MouseArea {
                                    id: rstMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: ScreenTimeState.resetSelectedDay()
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: 30
                                radius: contentRoot.pillR
                                color: wipeMa.containsMouse ? Theme.danger : Theme.surface2
                                border.width: 1
                                border.color: Theme.danger

                                Text {
                                    anchors.centerIn: parent
                                    text: I18n.t("TÜM GEÇMİŞİ SİL", "WIPE ALL")
                                    color: wipeMa.containsMouse ? Theme.accentOn : Theme.danger
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.fontSizeXS
                                    font.bold: true
                                }

                                MouseArea {
                                    id: wipeMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: ScreenTimeState.clearAll()
                                }
                            }
                        }

                        Text {
                            text: ScreenTimeState.statePath
                            color: Theme.textMuted
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            elide: Text.ElideMiddle
                            Layout.fillWidth: true
                        }
                    }
                }
            }
        }
    }
        }
    }
}
