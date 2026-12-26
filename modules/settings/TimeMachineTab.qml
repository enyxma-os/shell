import QtQuick
import QtQuick.Layouts
import "../../services"

/**
 * TimeMachineTab — Enyxma OS NixOS Zaman Makinesi ve Bakım Merkezi.
 *
 * Yalnızca NixOS sistemlerde (`SettingsState.isNixos === true`) gösterilir.
 *   1. Üst Durum & Bakım Kartı: Aktif nokta, çekirdek, disk alanı, esnek
 *      korunacak nesil seçici (1 = yalnızca aktif, 3, 5, 10 veya özel),
 *      Çöp Toplama (GC) ve Nix Store Optimizasyonu.
 *   2. Geri Yükleme Noktaları: Aranabilir zaman çizelgesi.
 *   3. Seçili Noktada Ne Değişti?: Sade paket özeti + 2 tıklı Geçici Dene / Geri Dön.
 */
Column {
    id: root
    width: parent ? parent.width : 740
    spacing: 14

    readonly property int r: StyleTokens.isSolid ? 0 : Theme.radiusSmall
    readonly property int pillR: StyleTokens.isSolid ? 0 : 6
    property string genQuery: ""
    property bool showTechnical: false
    property int keepCount: 5
    property string pendingConfirmAction: "" // "" | "test" | "switch"

    onVisibleChanged: {
        if (visible && SettingsState.isNixos && !MaintenanceState.genLoaded) {
            MaintenanceState.refreshGenerations()
        }
    }

    Connections {
        target: MaintenanceState
        function onSelectedGenChanged() {
            root.pendingConfirmAction = ""
            confirmResetTimer.stop()
        }
    }

    Timer {
        id: confirmResetTimer
        interval: 5000
        onTriggered: root.pendingConfirmAction = ""
    }

    readonly property var filteredGenerations: {
        var list = MaintenanceState.generations || []
        var q = String(root.genQuery || "").trim().toLowerCase()
        if (!q) return list
        var out = []
        for (var i = 0; i < list.length; i++) {
            var g = list[i]
            var hay = ("#" + g.generation + " " + (g.dateTr || "") + " " + g.date + " " + g.kernelVersion).toLowerCase()
            if (hay.indexOf(q) >= 0) out.push(g)
        }
        return out
    }

    function _visibleList(arr) {
        var list = arr || []
        if (root.showTechnical) return list
        var out = []
        for (var i = 0; i < list.length; i++) {
            if (!list[i].internal) out.push(list[i])
        }
        return out
    }

    readonly property var visibleAdded: _visibleList(MaintenanceState.diffAdded)
    readonly property var visibleRemoved: _visibleList(MaintenanceState.diffRemoved)
    readonly property var visibleUpgraded: _visibleList(MaintenanceState.diffUpgraded)
    readonly property var visibleChanged: _visibleList(MaintenanceState.diffDowngraded).concat(_visibleList(MaintenanceState.diffChanged))

    readonly property var visibleDiffItems: {
        return visibleUpgraded.concat(visibleAdded).concat(visibleRemoved).concat(visibleChanged)
    }

    readonly property int hiddenInternalCount: {
        var all = (MaintenanceState.diffAdded ? MaintenanceState.diffAdded.length : 0)
            + (MaintenanceState.diffRemoved ? MaintenanceState.diffRemoved.length : 0)
            + (MaintenanceState.diffUpgraded ? MaintenanceState.diffUpgraded.length : 0)
            + (MaintenanceState.diffDowngraded ? MaintenanceState.diffDowngraded.length : 0)
            + (MaintenanceState.diffChanged ? MaintenanceState.diffChanged.length : 0)
        return Math.max(0, all - visibleDiffItems.length)
    }

    // ══════════════════════════════════════════════════════════════════
    // 1. ÜST DURUM, ESNEK NESİL TEMİZLİĞİ, GC VE STORE OPTİMİZASYONU
    // ══════════════════════════════════════════════════════════════════
    SettingsCard {
        width: root.width
        title: I18n.t("Zaman Makinesi ve NixOS Bakımı", "Time Machine & NixOS Maintenance")
        subtitle: I18n.t(
            "Geri yükleme noktalarını yönet, eski kayıtları temizle, çöp topla veya Nix Store'u optimize et",
            "Manage restore points, prune old generations, collect garbage, or optimise the Nix Store"
        )

        headerRight: Rectangle {
            implicitWidth: tmRefTxt.implicitWidth + 18
            implicitHeight: 30
            radius: root.r
            color: tmRefMa.containsMouse ? Theme.surfaceHover : Theme.bgDark
            border.color: Theme.borderSubtle
            border.width: 1

            Text {
                id: tmRefTxt
                anchors.centerIn: parent
                text: MaintenanceState.genLoading ? "…" : I18n.t("YENİLE", "REFRESH")
                color: Theme.textPrimary
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeXS
                font.bold: true
            }

            MouseArea {
                id: tmRefMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: MaintenanceState.refreshGenerations()
            }
        }

        // 3 eşit kutulu ferah özet şeridi
        RowLayout {
            width: parent.width
            height: 98
            spacing: 10

            // Kutu 1: Aktif Nokta
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                Layout.fillHeight: true
                radius: root.r
                color: Theme.bgDark

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 13
                    spacing: 5

                    Text {
                        text: I18n.t("ŞU ANKİ SİSTEM", "CURRENT SYSTEM")
                        color: Theme.textMuted
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                        font.bold: true
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        Text {
                            text: MaintenanceState.genLoaded ? ("#" + MaintenanceState.activeGen) : "…"
                            color: Theme.accent
                            font.family: Theme.fontDisplay
                            font.pixelSize: Theme.fontPx(20)
                            font.bold: true
                        }
                        Text {
                            text: MaintenanceState.genLoaded
                                ? (MaintenanceState.generationCount + " " + I18n.t("kayıtlı nokta", "restore points"))
                                : ""
                            color: Theme.textSecondary
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeSmall
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        text: MaintenanceState.bootedGen > 0
                            ? (I18n.t("Açılışta yüklenen: #", "Booted: #") + MaintenanceState.bootedGen)
                            : ""
                        color: Theme.textSecondary
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeXS
                        elide: Text.ElideRight
                    }
                }
            }

            // Kutu 2: Çekirdek
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                Layout.fillHeight: true
                radius: root.r
                color: Theme.bgDark

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 13
                    spacing: 5

                    Text {
                        text: I18n.t("LİNUX ÇEKİRDEĞİ", "LINUX KERNEL")
                        color: Theme.textMuted
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                        font.bold: true
                    }

                    Text {
                        Layout.fillWidth: true
                        text: MaintenanceState.activeKernel || "—"
                        color: Theme.textPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.iconSm
                        font.bold: true
                        elide: Text.ElideRight
                    }

                    Text {
                        Layout.fillWidth: true
                        text: MaintenanceState.rebootRecommended
                            ? (MaintenanceState.bootedKernel
                                ? I18n.t("Çalışan: " + MaintenanceState.bootedKernel + " · Yeniden başlat",
                                         "Running: " + MaintenanceState.bootedKernel + " · Reboot required")
                                : I18n.t("Yeni çekirdek için yeniden başlat", "Reboot recommended for new kernel"))
                            : I18n.t("Güncel ve uyumlu", "Up to date")
                        color: MaintenanceState.rebootRecommended ? Theme.warning : Theme.success
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeXS
                        elide: Text.ElideRight
                    }
                }
            }

            // Kutu 3: Disk Durumu
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                Layout.fillHeight: true
                radius: root.r
                color: Theme.bgDark

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 13
                    spacing: 6

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: I18n.t("SİSTEM DİSKİ", "SYSTEM DISK")
                            color: Theme.textMuted
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            font.bold: true
                        }
                        Item { Layout.fillWidth: true }
                        Text {
                            text: MaintenanceState.storePercent
                            color: MaintenanceState.storePercentNum >= 85 ? Theme.danger : Theme.accent
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeSmall
                            font.bold: true
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        text: MaintenanceState.storeSize !== ""
                            ? (MaintenanceState.storeAvail + " " + I18n.t("boş alan", "free"))
                            : "…"
                        color: Theme.textPrimary
                        font.family: Theme.fontDisplay
                        font.pixelSize: Theme.iconSm
                        font.bold: true
                        elide: Text.ElideRight
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 7
                        radius: StyleTokens.isSolid ? 0 : 4
                        color: Theme.surface1
                        clip: true

                        Rectangle {
                            anchors { left: parent.left; top: parent.top; bottom: parent.bottom }
                            width: Math.round(parent.width * (MaintenanceState.storePercentNum / 100.0))
                            radius: parent.radius
                            color: MaintenanceState.storePercentNum >= 85 ? Theme.danger : Theme.accent
                        }
                    }
                }
            }
        }

        Item { width: 1; height: 6 }

        // Esnek korunacak nesil seçici (1 = yalnızca aktif, 3, 5, 10 veya özel +/-)
        Rectangle {
            width: parent.width
            height: 44
            radius: root.r
            color: Theme.bgDark

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 8

                Text {
                    text: I18n.t("Korunacak kayıt sayısı:", "Generations to keep:")
                    color: Theme.textSecondary
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeSmall
                    font.bold: true
                }

                Repeater {
                    model: [
                        { n: 1,  label: I18n.t("Sadece Aktif", "Active Only") },
                        { n: 3,  label: "3" },
                        { n: 5,  label: "5" },
                        { n: 10, label: "10" }
                    ]
                    delegate: Rectangle {
                        id: keepChip
                        required property var modelData
                        readonly property bool active: root.keepCount === modelData.n
                        implicitWidth: keepChipTxt.implicitWidth + 18
                        implicitHeight: 28
                        radius: root.pillR
                        color: active ? Theme.accent : (keepChipMa.containsMouse ? Theme.surfaceHover : Theme.surface1)

                        Text {
                            id: keepChipTxt
                            anchors.centerIn: parent
                            text: keepChip.modelData.label
                            color: keepChip.active ? Theme.accentOn : Theme.textPrimary
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeXS
                            font.bold: keepChip.active
                        }

                        MouseArea {
                            id: keepChipMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.keepCount = keepChip.modelData.n
                        }
                    }
                }

                Item { Layout.fillWidth: true }

                // Özel sayı artırma / azaltma (- / +)
                Rectangle {
                    width: 28; height: 28; radius: root.pillR
                    color: decMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                    Text { anchors.centerIn: parent; text: "−"; color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontPx(14); font.bold: true }
                    MouseArea {
                        id: decMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: root.keepCount = Math.max(1, root.keepCount - 1)
                    }
                }

                Text {
                    Layout.preferredWidth: 28
                    horizontalAlignment: Text.AlignHCenter
                    text: String(root.keepCount)
                    color: Theme.accent
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeNormal
                    font.bold: true
                }

                Rectangle {
                    width: 28; height: 28; radius: root.pillR
                    color: incMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                    Text { anchors.centerIn: parent; text: "+"; color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontPx(14); font.bold: true }
                    MouseArea {
                        id: incMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: root.keepCount = Math.min(30, root.keepCount + 1)
                    }
                }
            }
        }

        Item { width: 1; height: 4 }

        // 3 Net Bakım Eylemi: Temizle+GC · Sadece Çöp Topla (GC) · Store Optimize Et
        RowLayout {
            width: parent.width
            height: 38
            spacing: 10

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredWidth: 1.4
                Layout.fillHeight: true
                radius: root.r
                color: cleanGoMa.containsMouse ? Theme.accent : Theme.bgDark
                border.color: Theme.accent
                border.width: 1

                Text {
                    anchors.centerIn: parent
                    text: root.keepCount === 1
                        ? I18n.t("Aktif Hariç Hepsini Sil + GC", "Delete All Old + GC")
                        : I18n.t("Son " + root.keepCount + " Kaydı Tut + Çöp Topla", "Keep Last " + root.keepCount + " + GC")
                    color: cleanGoMa.containsMouse ? Theme.accentOn : Theme.accent
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeSmall
                    font.bold: true
                }

                MouseArea {
                    id: cleanGoMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: MaintenanceState.cleanGenerations(root.keepCount)
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                Layout.fillHeight: true
                radius: root.r
                color: gcOnlyMa.containsMouse ? Theme.surfaceHover : Theme.bgDark
                border.color: Theme.borderSubtle
                border.width: 1

                Text {
                    anchors.centerIn: parent
                    text: I18n.t("Sadece Çöp Topla", "Garbage Collect")
                    color: Theme.textPrimary
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeSmall
                    font.bold: true
                }

                MouseArea {
                    id: gcOnlyMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: MaintenanceState.runGarbageCollect()
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                Layout.fillHeight: true
                radius: root.r
                color: optMa.containsMouse ? Theme.surfaceHover : Theme.bgDark
                border.color: Theme.borderSubtle
                border.width: 1

                Text {
                    anchors.centerIn: parent
                    text: I18n.t("Store Optimize Et", "Optimise Store")
                    color: Theme.textPrimary
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeSmall
                    font.bold: true
                }

                MouseArea {
                    id: optMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: MaintenanceState.runStoreOptimise()
                }
            }
        }

        Text {
            visible: MaintenanceState.actionStatus !== ""
            width: parent.width
            topPadding: 4
            text: MaintenanceState.actionStatus
            color: MaintenanceState.actionError ? Theme.danger : Theme.success
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSizeSmall
            wrapMode: Text.WordWrap
        }
    }

    // ══════════════════════════════════════════════════════════════════
    // 2. GERİ YÜKLEME NOKTALARI (TAM GENİŞLİKTE FERAH LİSTE)
    // ══════════════════════════════════════════════════════════════════
    SettingsCard {
        width: root.width
        title: I18n.t("Geri Yükleme Noktaları", "Restore Points")
        subtitle: I18n.t(
            "İncelemek veya geri dönmek istediğin bir noktaya tıkla",
            "Click any restore point to see what changed or roll back to it"
        )

        headerRight: Rectangle {
            width: 210
            height: 30
            radius: root.r
            color: Theme.bgDark
            border.color: Theme.borderSubtle
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                spacing: 6

                Text {
                    text: "󰍉"
                    color: Theme.textMuted
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeSmall
                }

                TextInput {
                    id: genSearchInput
                    Layout.fillWidth: true
                    text: root.genQuery
                    color: Theme.textPrimary
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeSmall
                    clip: true
                    selectByMouse: true
                    onTextChanged: root.genQuery = text

                    Text {
                        anchors.fill: parent
                        verticalAlignment: Text.AlignVCenter
                        visible: !genSearchInput.text
                        text: I18n.t("Ara (#315, bugün, dün...)", "Search (#315, today...)")
                        color: Theme.textMuted
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeXS
                    }
                }

                Text {
                    visible: root.genQuery.length > 0
                    text: "✕"
                    color: Theme.textMuted
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: { genSearchInput.text = ""; root.genQuery = "" }
                    }
                }
            }
        }

        Rectangle {
            width: parent.width
            height: 230
            radius: root.r
            color: Theme.bgDark

            Flickable {
                anchors.fill: parent
                anchors.margins: 6
                contentWidth: width
                contentHeight: genListCol.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: genListCol
                    width: parent.width
                    spacing: 4

                    Text {
                        visible: !MaintenanceState.genLoaded || root.filteredGenerations.length === 0
                        width: parent.width
                        topPadding: 36
                        horizontalAlignment: Text.AlignHCenter
                        text: MaintenanceState.genLoading
                            ? I18n.t("Geri yükleme noktaları yükleniyor...", "Loading restore points...")
                            : I18n.t("Eşleşen kayıt bulunamadı", "No matching restore points")
                        color: Theme.textMuted
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeNormal
                    }

                    Repeater {
                        model: root.filteredGenerations
                        delegate: Rectangle {
                            id: tlRow
                            required property var modelData
                            required property int index
                            readonly property bool isSel: modelData.generation === MaintenanceState.selectedGen
                            readonly property bool isCur: modelData.current === true
                            readonly property bool isBoot: modelData.booted === true

                            width: genListCol.width
                            height: 44
                            radius: root.r
                            color: isSel
                                ? Theme.surfaceActive
                                : (tlMa.containsMouse ? Theme.surfaceHover : "transparent")

                            Rectangle {
                                visible: tlRow.isSel
                                anchors { left: parent.left; top: parent.top; bottom: parent.bottom; topMargin: 6; bottomMargin: 6 }
                                width: 3
                                radius: StyleTokens.isSolid ? 0 : 2
                                color: Theme.accent
                            }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 14
                                anchors.rightMargin: 14
                                spacing: 12

                                Rectangle {
                                    width: 10
                                    height: 10
                                    radius: StyleTokens.isSolid ? 0 : 5
                                    color: tlRow.isCur
                                        ? Theme.accent
                                        : (tlRow.isBoot ? Theme.success : (tlRow.isSel ? Theme.textPrimary : Theme.textMuted))
                                }

                                Text {
                                    Layout.preferredWidth: 58
                                    text: "#" + tlRow.modelData.generation
                                    color: tlRow.isSel || tlRow.isCur ? Theme.accent : Theme.textPrimary
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.fontPx(14)
                                    font.bold: true
                                }

                                Text {
                                    Layout.preferredWidth: 140
                                    text: I18n.lang === "en"
                                        ? (tlRow.modelData.dateEn || tlRow.modelData.date)
                                        : (tlRow.modelData.dateTr || tlRow.modelData.date)
                                    color: Theme.textPrimary
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSizeNormal
                                }

                                Rectangle {
                                    visible: tlRow.isCur
                                    implicitWidth: aLbl.implicitWidth + 12
                                    implicitHeight: 22
                                    radius: root.pillR
                                    color: Theme.accent
                                    Text {
                                        id: aLbl
                                        anchors.centerIn: parent
                                        text: I18n.t("Şu An Aktif", "Active Now")
                                        color: Theme.accentOn
                                        font.family: Theme.fontFamily
                                        font.pixelSize: Theme.fontSizeXS
                                        font.bold: true
                                    }
                                }

                                Rectangle {
                                    visible: tlRow.isBoot
                                    implicitWidth: bLbl.implicitWidth + 12
                                    implicitHeight: 22
                                    radius: root.pillR
                                    color: Qt.rgba(Theme.success.r, Theme.success.g, Theme.success.b, 0.20)
                                    Text {
                                        id: bLbl
                                        anchors.centerIn: parent
                                        text: I18n.t("Açılışta Yüklü", "Booted")
                                        color: Theme.success
                                        font.family: Theme.fontFamily
                                        font.pixelSize: Theme.fontSizeXS
                                        font.bold: true
                                    }
                                }

                                Item { Layout.fillWidth: true }

                                Text {
                                    text: "Linux " + tlRow.modelData.kernelVersion
                                    color: Theme.textSecondary
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.fontSizeSmall
                                }
                            }

                            MouseArea {
                                id: tlMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: MaintenanceState.selectGeneration(tlRow.modelData.generation)
                            }
                        }
                    }
                }
            }
        }
    }

    // ══════════════════════════════════════════════════════════════════
    // 3. SEÇİLİ NOKTADA NE DEĞİŞTİ VE GERİ DÖNÜŞ KARTI
    // ══════════════════════════════════════════════════════════════════
    SettingsCard {
        width: root.width
        title: MaintenanceState.diffFrom > 0 && MaintenanceState.diffTo > 0
            ? I18n.t(
                "#" + MaintenanceState.diffFrom + " ile #" + MaintenanceState.diffTo + " Arasındaki Farklar",
                "Changes Between #" + MaintenanceState.diffFrom + " and #" + MaintenanceState.diffTo
            )
            : I18n.t("Seçili Nokta Detayı", "Selected Point Details")

        headerRight: Row {
            spacing: 6

            Repeater {
                model: [
                    { id: "prev",   label: I18n.t("Bir Öncekiyle", "Vs Previous") },
                    { id: "active", label: I18n.t("Şu Ankiyle", "Vs Active") }
                ]
                delegate: Rectangle {
                    id: cmpBtn
                    required property var modelData
                    readonly property bool active: MaintenanceState.compareMode === modelData.id
                    implicitWidth: cmpTxt.implicitWidth + 16
                    implicitHeight: 28
                    radius: root.pillR
                    color: active ? Theme.accent : (cmpMa.containsMouse ? Theme.surfaceHover : Theme.bgDark)
                    border.color: active ? Theme.accent : Theme.borderSubtle
                    border.width: 1

                    Text {
                        id: cmpTxt
                        anchors.centerIn: parent
                        text: cmpBtn.modelData.label
                        color: cmpBtn.active ? Theme.accentOn : Theme.textPrimary
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeXS
                        font.bold: cmpBtn.active
                    }

                    MouseArea {
                        id: cmpMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: MaintenanceState.setCompareMode(cmpBtn.modelData.id)
                    }
                }
            }
        }

        // Net okunur özet şeridi
        Rectangle {
            width: parent.width
            height: 30
            radius: root.pillR
            color: Theme.bgDark
            visible: MaintenanceState.diffLoaded && MaintenanceState.diffSummary && MaintenanceState.diffSummary.toPaths > 0

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 12

                Text {
                    text: root.visibleUpgraded.length + " " + I18n.t("güncellendi", "upgraded")
                    color: Theme.accent
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeSmall
                    font.bold: true
                }

                Text {
                    text: root.visibleAdded.length + " " + I18n.t("eklendi", "added")
                    color: Theme.success
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeSmall
                    font.bold: true
                }

                Text {
                    text: root.visibleRemoved.length + " " + I18n.t("kaldırıldı", "removed")
                    color: root.visibleRemoved.length > 0 ? Theme.danger : Theme.textSecondary
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeSmall
                    font.bold: root.visibleRemoved.length > 0
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: I18n.t("Disk farkı: ", "Disk delta: ") + MaintenanceState.diffSummary.diskDelta
                    color: Theme.textPrimary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeSmall
                    font.bold: true
                }
            }
        }

        Item { width: 1; height: 2 }

        // Değişiklik listesi (tam genişlik, 13 px okunaklı satırlar)
        Rectangle {
            width: parent.width
            height: Math.max(120, Math.min(260, diffCol.implicitHeight + 20))
            radius: root.r
            color: Theme.bgDark

            Flickable {
                anchors.fill: parent
                anchors.margins: 10
                contentWidth: width
                contentHeight: diffCol.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: diffCol
                    width: parent.width
                    spacing: 6

                    Text {
                        visible: MaintenanceState.diffLoading
                        width: parent.width
                        topPadding: 30
                        horizontalAlignment: Text.AlignHCenter
                        text: I18n.t("Değişiklikler karşılaştırılıyor...", "Comparing restore points...")
                        color: Theme.accent
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeNormal
                    }

                    Text {
                        visible: !MaintenanceState.diffLoading && MaintenanceState.diffError !== ""
                        width: parent.width
                        topPadding: 24
                        horizontalAlignment: Text.AlignHCenter
                        text: MaintenanceState.diffError
                        color: Theme.danger
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeSmall
                        wrapMode: Text.WordWrap
                    }

                    Text {
                        visible: !MaintenanceState.diffLoading
                            && MaintenanceState.diffError === ""
                            && root.visibleDiffItems.length === 0
                        width: parent.width
                        topPadding: 28
                        horizontalAlignment: Text.AlignHCenter
                        text: I18n.t(
                            "Bu güncellemede yeni uygulama kurulmadı — yalnızca ayar veya servis yapılandırması değişti.",
                            "No apps were added or removed here — only system settings or services changed."
                        )
                        color: Theme.textSecondary
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeNormal
                        wrapMode: Text.WordWrap
                    }

                    Repeater {
                        model: MaintenanceState.diffLoading ? [] : root.visibleDiffItems
                        delegate: Rectangle {
                            id: dRow
                            required property var modelData
                            readonly property string k: modelData.kind || "changed"
                            readonly property color badgeCol:
                                k === "added" ? Theme.success
                                : (k === "removed" ? Theme.danger
                                   : (k === "upgraded" ? Theme.accent : Theme.warning))
                            readonly property string labelTxt:
                                k === "added" ? I18n.t("EKLENDİ", "ADDED")
                                : (k === "removed" ? I18n.t("KALDIRILDI", "REMOVED")
                                   : (k === "upgraded" ? I18n.t("GÜNCELLENDİ", "UPGRADED")
                                      : (k === "downgraded" ? I18n.t("DÜŞÜRÜLDÜ", "DOWNGRADED") : I18n.t("DEĞİŞTİ", "CHANGED"))))

                            width: diffCol.width
                            height: 36
                            radius: root.pillR
                            color: Theme.surface1

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                anchors.rightMargin: 12
                                spacing: 10

                                Rectangle {
                                    implicitWidth: stLbl.implicitWidth + 12
                                    implicitHeight: 22
                                    radius: StyleTokens.isSolid ? 0 : 4
                                    color: Qt.rgba(dRow.badgeCol.r, dRow.badgeCol.g, dRow.badgeCol.b, 0.20)
                                    Text {
                                        id: stLbl
                                        anchors.centerIn: parent
                                        text: dRow.labelTxt
                                        color: dRow.badgeCol
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                        font.bold: true
                                    }
                                }

                                Text {
                                    text: dRow.modelData.name || ""
                                    color: Theme.textPrimary
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.fontSizeNormal
                                    font.bold: true
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }

                                Text {
                                    horizontalAlignment: Text.AlignRight
                                    text: (dRow.k === "added" || dRow.k === "removed")
                                        ? String(dRow.modelData.version || "")
                                        : (String(dRow.modelData.from || "") + "  →  " + String(dRow.modelData.to || ""))
                                    color: Theme.textSecondary
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.fontSizeSmall
                                    elide: Text.ElideRight
                                }
                            }
                        }
                    }
                }
            }
        }

        // Teknik detayları göster / gizle
        RowLayout {
            width: parent.width
            height: 24
            visible: root.hiddenInternalCount > 0 || root.showTechnical

            Text {
                text: root.showTechnical
                    ? I18n.t("İç sistem birimleri gösteriliyor", "Showing internal system units")
                    : I18n.t(root.hiddenInternalCount + " iç sistem dosyası sade görünüm için gizlendi",
                             root.hiddenInternalCount + " internal system units hidden for clarity")
                color: Theme.textSecondary
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeXS
            }

            Item { Layout.fillWidth: true }

            Text {
                text: root.showTechnical
                    ? I18n.t("Gizle", "Hide")
                    : I18n.t("Teknik detayları göster", "Show technical details")
                color: Theme.accent
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeXS
                font.bold: true
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.showTechnical = !root.showTechnical
                }
            }
        }

        Item { width: 1; height: 4 }

        // Alt Geri Dönüş Eylem Çubuğu
        RowLayout {
            width: parent.width
            height: 38
            spacing: 10
            visible: MaintenanceState.selectedGen > 0 && MaintenanceState.selectedGen !== MaintenanceState.activeGen

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: root.r
                color: root.pendingConfirmAction === "test"
                    ? Theme.warning
                    : (testGenMa.containsMouse ? Theme.surfaceHover : Theme.bgDark)
                border.color: root.pendingConfirmAction === "test" ? Theme.warning : Theme.borderSubtle
                border.width: 1

                Text {
                    anchors.centerIn: parent
                    text: root.pendingConfirmAction === "test"
                        ? I18n.t("Onayla: #" + MaintenanceState.selectedGen + " Geçici Denensin", "Confirm: Temporarily Test #" + MaintenanceState.selectedGen)
                        : I18n.t("#" + MaintenanceState.selectedGen + " Noktasını Geçici Dene", "Temporarily Test #" + MaintenanceState.selectedGen)
                    color: root.pendingConfirmAction === "test" ? Theme.accentOn : Theme.textPrimary
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeSmall
                    font.bold: true
                }

                MouseArea {
                    id: testGenMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (root.pendingConfirmAction === "test") {
                            root.pendingConfirmAction = ""
                            confirmResetTimer.stop()
                            MaintenanceState.applyGeneration("test", MaintenanceState.selectedGen)
                        } else {
                            root.pendingConfirmAction = "test"
                            confirmResetTimer.restart()
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: root.r
                color: root.pendingConfirmAction === "switch"
                    ? Theme.accent
                    : (swGenMa.containsMouse ? Theme.surfaceActive : Theme.bgDark)
                border.color: Theme.accent
                border.width: 1

                Text {
                    anchors.centerIn: parent
                    text: root.pendingConfirmAction === "switch"
                        ? I18n.t("Onayla: #" + MaintenanceState.selectedGen + " Noktasına Dön", "Confirm: Restore #" + MaintenanceState.selectedGen)
                        : I18n.t("#" + MaintenanceState.selectedGen + " Noktasına Geri Dön", "Restore Point #" + MaintenanceState.selectedGen)
                    color: root.pendingConfirmAction === "switch" ? Theme.accentOn : Theme.accent
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeSmall
                    font.bold: true
                }

                MouseArea {
                    id: swGenMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (root.pendingConfirmAction === "switch") {
                            root.pendingConfirmAction = ""
                            confirmResetTimer.stop()
                            MaintenanceState.applyGeneration("switch", MaintenanceState.selectedGen)
                        } else {
                            root.pendingConfirmAction = "switch"
                            confirmResetTimer.restart()
                        }
                    }
                }
            }
        }

        Text {
            visible: MaintenanceState.selectedGen > 0 && MaintenanceState.selectedGen !== MaintenanceState.activeGen
            width: parent.width
            text: I18n.t(
                "Geçici Dene yeniden başlatınca otomatik şu anki haline döner; Geri Dön ise kalıcı olarak uygular.",
                "Temporary Test reverts on reboot; Restore applies permanently."
            )
            color: Theme.textSecondary
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSizeXS
            wrapMode: Text.WordWrap
        }

        Text {
            visible: MaintenanceState.selectedGen > 0 && MaintenanceState.selectedGen === MaintenanceState.activeGen
            width: parent.width
            text: I18n.t(
                "Şu an seçili olan nokta zaten aktif sistemin kendisi. Yukarıdan eski bir noktaya tıklayıp farkını görebilir veya geri dönebilirsin.",
                "This point is already active. Click an older restore point above to compare or restore it."
            )
            color: Theme.textSecondary
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSizeSmall
            wrapMode: Text.WordWrap
        }
    }
}
