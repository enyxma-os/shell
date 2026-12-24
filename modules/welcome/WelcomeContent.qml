import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../services"

/**
 * WelcomeContent — Enyxma OS 4 Adımlı İlk Açılış ve Kurulum Sihirbazı.
 *
 * Adım 0: Hoş Geldin, Arayüz Dili, Klavye Düzeni ve Canlı Sağlık Özeti
 * Adım 1: Yüzey Stili (Solid / Glass), 10 Renk Paleti ve Gerçek Duvar Kağıdı Önizlemeleri
 * Adım 2: Ekran Ölçeği ve Varsayılan Uygulamalar
 * Adım 3: Temel Kısayol Rehberi ve Masaüstüne Başla
 */
FocusScope {
    id: root
    anchors.fill: parent
    focus: true

    readonly property int r: StyleTokens.isSolid ? 0 : Theme.radiusSmall
    readonly property int step: WelcomeState.stepIndex
    readonly property color activeTint: Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.16)
    readonly property var stepTitles: [
        I18n.t("Hoş Geldin", "Welcome"),
        I18n.t("Görünüm", "Appearance"),
        I18n.t("Ekran ve Araçlar", "Display & Apps"),
        I18n.t("Kısayollar", "Shortcuts")
    ]

    readonly property var quickWallpapers: {
        var list = WallpaperState.wallpapers || []
        return list.slice(0, 6)
    }

    Component.onCompleted: {
        if ((WallpaperState.wallpapers || []).length === 0) {
            WallpaperState.scanWallpapers()
        }
        root.forceActiveFocus()
    }

    Keys.onPressed: (e) => {
        if (e.key === Qt.Key_Escape) {
            WelcomeState.finish()
            e.accepted = true
        } else if (e.key === Qt.Key_Right && (e.modifiers & Qt.AltModifier)) {
            WelcomeState.nextStep()
            e.accepted = true
        } else if (e.key === Qt.Key_Left && (e.modifiers & Qt.AltModifier)) {
            WelcomeState.prevStep()
            e.accepted = true
        }
    }

    Rectangle {
        id: wizardCard
        anchors.centerIn: parent
        width: Math.min(parent.width - 96, Math.max(880, Math.round(parent.width * 0.42)))
        height: Math.min(parent.height - 96, Math.max(600, Math.round(parent.height * 0.48)))
        radius: Theme.radiusPanel
        color: Theme.bgPanel
        border.width: 1
        border.color: Theme.panelBorder
        clip: true

        // İç tıklamalar dış arka plan kapatmasını tetiklemesin
        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }

        // Solid profil üst 2 px vurgu çizgisi
        Rectangle {
            visible: StyleTokens.hasTopAccentBar
            anchors { top: parent.top; left: parent.left; right: parent.right }
            height: 2
            color: Theme.accent
            z: 6
        }

        ColumnLayout {
            anchors.fill: parent
            spacing: 0

            // ── Üst Başlık ve Adım Göstergesi ─────────────────────────
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 68
                color: Qt.rgba(Theme.bgDark.r, Theme.bgDark.g, Theme.bgDark.b, StyleTokens.isSolid ? 0.92 : 0.55)

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 28
                    anchors.rightMargin: 24
                    spacing: 18

                    Row {
                        spacing: 10
                        Layout.alignment: Qt.AlignVCenter

                        Text {
                            text: "✦"
                            color: Theme.accent
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontPx(18)
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            text: "ENYXMA OS"
                            color: Theme.textPrimary
                            font.family: Theme.fontDisplay
                            font.pixelSize: Theme.iconSm
                            font.bold: true
                            font.letterSpacing: 1.8
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    // 4 adımlı tıklanabilir şerit
                    Row {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter
                        spacing: 8

                        Repeater {
                            model: root.stepTitles
                            delegate: Rectangle {
                                id: stChip
                                required property string modelData
                                required property int index
                                readonly property bool active: root.step === index
                                readonly property bool passed: root.step > index
                                width: stRow.implicitWidth + 22
                                height: 34
                                radius: root.r
                                color: active
                                    ? root.activeTint
                                    : (stMa.containsMouse ? Theme.surfaceHover : "transparent")
                                border.width: active ? 2 : 1
                                border.color: active
                                    ? Theme.accent
                                    : (passed ? Theme.borderFocus : Theme.borderSubtle)

                                Row {
                                    id: stRow
                                    anchors.centerIn: parent
                                    spacing: 7

                                    Text {
                                        text: stChip.passed ? "✓" : String(stChip.index + 1)
                                        color: (stChip.active || stChip.passed) ? Theme.accent : Theme.textMuted
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                        font.bold: true
                                    }

                                    Text {
                                        text: stChip.modelData
                                        color: stChip.active ? Theme.textPrimary : Theme.textSecondary
                                        font.family: Theme.fontFamily
                                        font.pixelSize: Theme.fontSizeSmall
                                        font.bold: stChip.active
                                    }
                                }

                                MouseArea {
                                    id: stMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: WelcomeState.goToStep(stChip.index)
                                }
                            }
                        }
                    }

                    // Kapat düğmesi
                    Rectangle {
                        Layout.preferredWidth: 32
                        Layout.preferredHeight: 32
                        radius: root.r
                        color: closeMa.containsMouse ? Theme.surfaceHover : "transparent"
                        border.width: 1
                        border.color: closeMa.containsMouse ? Theme.borderFocus : Theme.borderSubtle

                        Text {
                            anchors.centerIn: parent
                            text: Theme.closeGlyph
                            color: Theme.textSecondary
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeNormal
                            font.bold: true
                        }

                        MouseArea {
                            id: closeMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: WelcomeState.finish()
                        }
                    }
                }

                Rectangle {
                    anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                    height: 1
                    color: Theme.borderSubtle
                }
            }

            // ── Orta İçerik Alanı ─────────────────────────────────────
            Flickable {
                Layout.fillWidth: true
                Layout.fillHeight: true
                contentWidth: width
                contentHeight: bodyCol.implicitHeight + 48
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: bodyCol
                    anchors {
                        top: parent.top
                        left: parent.left
                        right: parent.right
                        topMargin: 28
                        leftMargin: 32
                        rightMargin: 32
                    }
                    spacing: 22

                    // ──────────────────────────────────────────────────
                    // ADIM 0: HOŞ GELDİN, DİL, KLAVYE VE SAĞLIK ÖZETİ
                    // ──────────────────────────────────────────────────
                    Column {
                        visible: root.step === 0
                        width: parent.width
                        spacing: 20

                        Column {
                            width: parent.width
                            spacing: 8

                            Text {
                                text: I18n.t("Enyxma OS'a Hoş Geldin", "Welcome to Enyxma OS")
                                color: Theme.textPrimary
                                font.family: Theme.fontDisplay
                                font.pixelSize: Theme.fontPx(28)
                                font.bold: true
                            }

                            Text {
                                width: parent.width
                                text: I18n.t(
                                    "Masaüstünü 4 kısa adımda kendi çalışma ritmine göre ayarlayalım. Tüm değişiklikler anında uygulanır ve sonradan SUPER + I ile değiştirilebilir.",
                                    "Let's tune your desktop in 4 quick steps. Every change applies live and can be adjusted anytime via SUPER + I."
                                )
                                color: Theme.textSecondary
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontPx(14)
                                wrapMode: Text.WordWrap
                            }
                        }

                        // Sistem kimliği ve canlı sağlık rozeti
                        Rectangle {
                            width: parent.width
                            height: 62
                            radius: root.r
                            color: Theme.surface1
                            border.width: 1
                            border.color: Theme.borderSubtle

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 18
                                anchors.rightMargin: 18
                                spacing: 14

                                Column {
                                    Layout.fillWidth: true
                                    spacing: 3
                                    Text {
                                        text: (Quickshell.env("USER") || "user") + "@" + SettingsState.nixosHost + "  ·  " + SettingsState.nixosVersion
                                        color: Theme.textPrimary
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeSmall
                                        font.bold: true
                                    }
                                    Text {
                                        text: "Hyprland · " + SettingsState.nixosKernel + (SettingsState.isNixos ? (" · #" + SettingsState.nixosGeneration) : "")
                                        color: Theme.textSecondary
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                    }
                                }

                                Rectangle {
                                    implicitWidth: docBadgeTxt.implicitWidth + 20
                                    implicitHeight: 30
                                    radius: root.r
                                    color: Theme.bgDark
                                    border.width: 1
                                    border.color: MaintenanceState.doctorLoaded
                                        ? (MaintenanceState.doctorFail > 0 ? Theme.danger : Theme.success)
                                        : Theme.borderSubtle

                                    Text {
                                        id: docBadgeTxt
                                        anchors.centerIn: parent
                                        text: MaintenanceState.doctorLoading
                                            ? I18n.t("Denetleniyor...", "Checking...")
                                            : (MaintenanceState.doctorLoaded
                                                ? ("✓ " + MaintenanceState.doctorOk + " OK · " + MaintenanceState.doctorFail + " FAIL")
                                                : "enyxma doctor")
                                        color: MaintenanceState.doctorLoaded && MaintenanceState.doctorFail === 0
                                            ? Theme.success
                                            : Theme.textPrimary
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                        font.bold: true
                                    }
                                }
                            }
                        }

                        // Arayüz dili
                        Column {
                            width: parent.width
                            spacing: 10
                            Text { text: I18n.t("ARAYÜZ DİLİ", "INTERFACE LANGUAGE"); color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
                            RowLayout {
                                width: parent.width
                                spacing: 12
                                Repeater {
                                    model: [
                                        { code: "tr", title: "Türkçe", sub: "Varsayılan Enyxma arayüz dili" },
                                        { code: "en", title: "English", sub: "International English interface" }
                                    ]
                                    delegate: Rectangle {
                                        id: wLang
                                        required property var modelData
                                        readonly property bool active: SettingsState.language === modelData.code
                                        Layout.fillWidth: true
                                        implicitHeight: 62
                                        radius: root.r
                                        color: active ? root.activeTint : (wLangMa.containsMouse ? Theme.surfaceHover : Theme.bgDark)
                                        border.width: active ? 2 : 1
                                        border.color: active ? Theme.accent : Theme.borderSubtle

                                        Column {
                                            anchors.verticalCenter: parent.verticalCenter
                                            anchors.left: parent.left; anchors.right: parent.right; anchors.margins: 14
                                            spacing: 3
                                            Text { text: wLang.modelData.title; color: wLang.active ? Theme.accent : Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: Theme.fontPx(14); font.bold: true }
                                            Text { text: wLang.modelData.sub; color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: Theme.fontSizeSmall; elide: Text.ElideRight; width: parent.width }
                                        }

                                        MouseArea {
                                            id: wLangMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                            onClicked: SettingsState.setLanguage(wLang.modelData.code)
                                        }
                                    }
                                }
                            }
                        }

                        // Klavye düzeni
                        Column {
                            width: parent.width
                            spacing: 10
                            Text { text: I18n.t("KLAVYE DÜZENİ", "KEYBOARD LAYOUT"); color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
                            RowLayout {
                                width: parent.width
                                spacing: 10
                                Repeater {
                                    model: [
                                        { code: "tr", label: "TR · Türkçe Q" },
                                        { code: "us", label: "US · English" },
                                        { code: "tr,us", label: "TR + US" },
                                        { code: "de", label: "DE · Deutsch" }
                                    ]
                                    delegate: Rectangle {
                                        id: kbChip
                                        required property var modelData
                                        readonly property bool active: String(SettingsState.kbLayout || "").trim().toLowerCase() === modelData.code
                                        Layout.fillWidth: true
                                        implicitHeight: 42
                                        radius: root.r
                                        color: active ? root.activeTint : (kbMa.containsMouse ? Theme.surfaceHover : Theme.bgDark)
                                        border.width: active ? 2 : 1
                                        border.color: active ? Theme.accent : Theme.borderSubtle

                                        Text {
                                            anchors.centerIn: parent
                                            text: kbChip.modelData.label
                                            color: kbChip.active ? Theme.accent : Theme.textPrimary
                                            font.family: Theme.fontMono
                                            font.pixelSize: Theme.fontSizeSmall
                                            font.bold: kbChip.active
                                        }

                                        MouseArea {
                                            id: kbMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                            onClicked: SettingsState.setInputSetting("kbLayout", kbChip.modelData.code, I18n.t("Klavye düzeni güncellendi", "Keyboard layout updated"))
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // ──────────────────────────────────────────────────
                    // ADIM 1: YÜZEY STİLİ, PALET VE DUVAR KAĞIDI
                    // ──────────────────────────────────────────────────
                    Column {
                        visible: root.step === 1
                        width: parent.width
                        spacing: 18

                        Column {
                            width: parent.width; spacing: 5
                            Text {
                                text: I18n.t("Görünüm ve Kimlik", "Surface Style & Palette")
                                color: Theme.textPrimary; font.family: Theme.fontDisplay; font.pixelSize: Theme.fontPx(24); font.bold: true
                            }
                            Text {
                                text: I18n.t("Yüzey stilini, renk paletini ve duvar kağıdını seç — masaüstü arkada anında değişir.", "Pick your surface style, color palette, and wallpaper — changes preview live behind this window.")
                                color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: Theme.fontSizeNormal; wrapMode: Text.WordWrap; width: parent.width
                            }
                        }

                        // Solid / Glass seçimi
                        RowLayout {
                            width: parent.width
                            spacing: 12

                            Repeater {
                                model: StyleTokens.profiles
                                delegate: Rectangle {
                                    id: wProf
                                    required property var modelData
                                    readonly property bool active: StyleTokens.profileId === modelData.id
                                    Layout.fillWidth: true
                                    implicitHeight: 68
                                    radius: root.r
                                    color: active ? root.activeTint : (wProfMa.containsMouse ? Theme.surfaceHover : Theme.bgDark)
                                    border.width: active ? 2 : 1
                                    border.color: active ? Theme.accent : Theme.borderSubtle

                                    Column {
                                        anchors.verticalCenter: parent.verticalCenter
                                        anchors.left: parent.left; anchors.right: parent.right; anchors.margins: 14
                                        spacing: 4
                                        Text {
                                            text: I18n.isEn ? wProf.modelData.nameEn : wProf.modelData.nameTr
                                            color: wProf.active ? Theme.accent : Theme.textPrimary
                                            font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeNormal; font.bold: true
                                        }
                                        Text {
                                            width: parent.width
                                            text: I18n.isEn ? wProf.modelData.descEn : wProf.modelData.descTr
                                            color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: Theme.fontSizeSmall; elide: Text.ElideRight
                                        }
                                    }

                                    MouseArea {
                                        id: wProfMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                        onClicked: WallpaperState.setStyleProfile(wProf.modelData.id)
                                    }
                                }
                            }
                        }

                        // 10 Renk paleti kompakt ızgara
                        Column {
                            width: parent.width; spacing: 8
                            RowLayout {
                                width: parent.width
                                Text { text: I18n.t("RENK PALETİ", "COLOR PALETTE"); color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
                                Item { Layout.fillWidth: true }
                                Text { text: ColorPalette.activePaletteName(I18n.isEn); color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
                            }

                            GridLayout {
                                width: parent.width
                                columns: 5
                                columnSpacing: 10
                                rowSpacing: 10

                                Repeater {
                                    model: ColorPalette.curatedPalettes
                                    delegate: Rectangle {
                                        id: wPal
                                        required property var modelData
                                        readonly property bool active: ColorPalette.paletteId === modelData.id
                                        Layout.fillWidth: true
                                        implicitHeight: 44
                                        radius: root.r
                                        color: active ? root.activeTint : (wPalMa.containsMouse ? Theme.surfaceHover : Theme.bgDark)
                                        border.width: active ? 2 : 1
                                        border.color: active ? Theme.accent : Theme.borderSubtle

                                        RowLayout {
                                            anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10; spacing: 7
                                            Rectangle {
                                                width: 14; height: 14
                                                radius: StyleTokens.isSolid ? 0 : 7
                                                color: (wPal.modelData.swatches && wPal.modelData.swatches.length > 2)
                                                    ? wPal.modelData.swatches[2]
                                                    : Theme.accent
                                            }
                                            Text {
                                                Layout.fillWidth: true
                                                text: wPal.modelData.id === "auto" ? I18n.t("Otomatik", "Auto") : wPal.modelData.name
                                                color: wPal.active ? Theme.accent : Theme.textPrimary
                                                font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: wPal.active; elide: Text.ElideRight
                                            }
                                        }

                                        MouseArea {
                                            id: wPalMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                            onClicked: WallpaperState.setPalette(wPal.modelData.id)
                                        }
                                    }
                                }
                            }
                        }

                        // Hızlı duvar kağıdı seçici (gerçek filePath + isim şeridi)
                        Column {
                            visible: root.quickWallpapers.length > 0
                            width: parent.width; spacing: 8
                            Text { text: I18n.t("HIZLI DUVAR KAĞIDI", "QUICK WALLPAPER"); color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }

                            RowLayout {
                                width: parent.width
                                spacing: 10

                                Repeater {
                                    model: root.quickWallpapers
                                    delegate: Rectangle {
                                        id: wImgCard
                                        required property var modelData
                                        readonly property string wpUrl: (typeof modelData === "string")
                                            ? modelData
                                            : String(modelData.filePath || modelData.rawPath || "")
                                        readonly property string wpLabel: (typeof modelData === "object" && modelData && modelData.label)
                                            ? String(modelData.label)
                                            : ""
                                        readonly property bool active: WallpaperState.currentWallpaper === wpUrl
                                        Layout.fillWidth: true
                                        implicitHeight: 92
                                        radius: root.r
                                        color: Theme.bgDark
                                        border.width: active ? 2 : 1
                                        border.color: active ? Theme.accent : (wImgMa.containsMouse ? Theme.borderFocus : Theme.borderSubtle)
                                        clip: true

                                        Image {
                                            anchors.fill: parent
                                            anchors.margins: 1
                                            source: wImgCard.wpUrl
                                            fillMode: Image.PreserveAspectCrop
                                            asynchronous: true
                                            smooth: true
                                            sourceSize.width: 280
                                        }

                                        Rectangle {
                                            visible: wImgCard.wpLabel.length > 0
                                            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 1 }
                                            height: 20
                                            color: Qt.rgba(Theme.bgDark.r, Theme.bgDark.g, Theme.bgDark.b, 0.80)

                                            Text {
                                                anchors.fill: parent
                                                anchors.leftMargin: 6; anchors.rightMargin: 6
                                                verticalAlignment: Text.AlignVCenter
                                                text: wImgCard.wpLabel
                                                color: wImgCard.active ? Theme.accent : Theme.textPrimary
                                                font.family: Theme.fontMono
                                                font.pixelSize: Theme.fontSizeXS
                                                elide: Text.ElideRight
                                            }
                                        }

                                        MouseArea {
                                            id: wImgMa
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                if (wImgCard.wpUrl.length > 0) {
                                                    WallpaperState.setWallpaper(wImgCard.wpUrl)
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // ──────────────────────────────────────────────────
                    // ADIM 2: EKRAN ÖLÇEĞİ VE VARSAYILAN UYGULAMALAR
                    // ──────────────────────────────────────────────────
                    Column {
                        visible: root.step === 2
                        width: parent.width
                        spacing: 20

                        Column {
                            width: parent.width; spacing: 5
                            Text {
                                text: I18n.t("Ekran Ölçeği ve Uygulamalar", "Display Scale & Default Apps")
                                color: Theme.textPrimary; font.family: Theme.fontDisplay; font.pixelSize: Theme.fontPx(24); font.bold: true
                            }
                            Text {
                                text: I18n.t("Yüksek çözünürlüklü ekranın için ölçeği ve günlük araçlarını doğrula.", "Adjust HiDPI display scaling and choose your default terminal and file manager.")
                                color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: Theme.fontSizeNormal; wrapMode: Text.WordWrap; width: parent.width
                            }
                        }

                        // Birincil monitör ölçeği
                        Column {
                            visible: SettingsState.monitors.length > 0
                            width: parent.width; spacing: 10
                            readonly property var primaryMon: SettingsState.monitors.length > 0 ? SettingsState.monitors[0] : null

                            RowLayout {
                                width: parent.width
                                Text { text: I18n.t("BİRİNCİL EKRAN ÖLÇEĞİ", "PRIMARY DISPLAY SCALE"); color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
                                Item { Layout.fillWidth: true }
                                Text {
                                    text: parent.parent.primaryMon
                                        ? (parent.parent.primaryMon.name + " · " + parent.parent.primaryMon.width + "×" + parent.parent.primaryMon.height + " @ " + Math.round(parent.parent.primaryMon.refreshRate) + "Hz")
                                        : ""
                                    color: Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS
                                }
                            }

                            RowLayout {
                                width: parent.width; spacing: 10
                                Repeater {
                                    model: [1.0, 1.25, 1.5, 1.75, 2.0]
                                    delegate: Rectangle {
                                        id: scChip
                                        required property real modelData
                                        readonly property var mon: SettingsState.monitors.length > 0 ? SettingsState.monitors[0] : null
                                        readonly property bool active: mon && Math.abs(mon.scale - modelData) < 0.03
                                        Layout.fillWidth: true; implicitHeight: 44; radius: root.r
                                        color: active ? root.activeTint : (scMa.containsMouse ? Theme.surfaceHover : Theme.bgDark)
                                        border.width: active ? 2 : 1; border.color: active ? Theme.accent : Theme.borderSubtle

                                        Text {
                                            anchors.centerIn: parent
                                            text: Number(scChip.modelData).toFixed(2) + "x"
                                            color: scChip.active ? Theme.accent : Theme.textPrimary
                                            font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall; font.bold: scChip.active
                                        }

                                        MouseArea {
                                            id: scMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                if (scChip.mon) {
                                                    SettingsState.setMonitorScale(
                                                        scChip.mon.name,
                                                        scChip.mon.width,
                                                        scChip.mon.height,
                                                        scChip.mon.refreshRate,
                                                        scChip.mon.x,
                                                        scChip.mon.y,
                                                        scChip.modelData
                                                    )
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        // Varsayılan terminal
                        Column {
                            width: parent.width; spacing: 10
                            Text { text: I18n.t("VARSAYILAN TERMİNAL", "DEFAULT TERMINAL"); color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
                            RowLayout {
                                width: parent.width; spacing: 10
                                Repeater {
                                    model: SettingsState.availableTerminals.length > 0 ? SettingsState.availableTerminals : [SettingsState.defaultTerminal]
                                    delegate: Rectangle {
                                        id: wtChip
                                        required property string modelData
                                        readonly property bool active: SettingsState.defaultTerminal === modelData
                                        Layout.fillWidth: true; implicitHeight: 44; radius: root.r
                                        color: active ? root.activeTint : (wtMa.containsMouse ? Theme.surfaceHover : Theme.bgDark)
                                        border.width: active ? 2 : 1; border.color: active ? Theme.accent : Theme.borderSubtle
                                        Text { anchors.centerIn: parent; text: I18n.upper(wtChip.modelData); color: wtChip.active ? Theme.accent : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall; font.bold: wtChip.active }
                                        MouseArea { id: wtMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.setDefaultApp("defaultTerminal", wtChip.modelData, I18n.t("Varsayılan terminal güncellendi", "Default terminal updated")) }
                                    }
                                }
                            }
                        }

                        // Varsayılan dosya yöneticisi
                        Column {
                            width: parent.width; spacing: 10
                            Text { text: I18n.t("VARSAYILAN DOSYA YÖNETİCİSİ", "DEFAULT FILE MANAGER"); color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
                            RowLayout {
                                width: parent.width; spacing: 10
                                Repeater {
                                    model: SettingsState.availableFileManagers.length > 0 ? SettingsState.availableFileManagers : [SettingsState.defaultFileManager]
                                    delegate: Rectangle {
                                        id: wfmChip
                                        required property string modelData
                                        readonly property bool active: SettingsState.defaultFileManager === modelData
                                        Layout.fillWidth: true; implicitHeight: 44; radius: root.r
                                        color: active ? root.activeTint : (wfmMa.containsMouse ? Theme.surfaceHover : Theme.bgDark)
                                        border.width: active ? 2 : 1; border.color: active ? Theme.accent : Theme.borderSubtle
                                        Text { anchors.centerIn: parent; text: I18n.upper(wfmChip.modelData); color: wfmChip.active ? Theme.accent : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall; font.bold: wfmChip.active }
                                        MouseArea { id: wfmMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.setDefaultApp("defaultFileManager", wfmChip.modelData, I18n.t("Varsayılan dosya yöneticisi güncellendi", "Default file manager updated")) }
                                    }
                                }
                            }
                        }
                    }

                    // ──────────────────────────────────────────────────
                    // ADIM 3: TEMEL KISAYOLLAR VE HAZIR
                    // ──────────────────────────────────────────────────
                    Column {
                        visible: root.step === 3
                        width: parent.width
                        spacing: 18

                        Column {
                            width: parent.width; spacing: 5
                            Text {
                                text: I18n.t("Her Şey Hazır — Temel Kısayollar", "You're All Set — Essential Shortcuts")
                                color: Theme.textPrimary; font.family: Theme.fontDisplay; font.pixelSize: Theme.fontPx(24); font.bold: true
                            }
                            Text {
                                text: I18n.t("Günlük akışta elinin altında olacak en önemli 8 kısayol. Tüm listeye istediğin zaman SUPER + K ile ulaşabilirsin.", "The 8 shortcuts you will use most every day. Open the full list anytime with SUPER + K.")
                                color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: Theme.fontSizeNormal; wrapMode: Text.WordWrap; width: parent.width
                            }
                        }

                        GridLayout {
                            width: parent.width
                            columns: 2
                            columnSpacing: 12
                            rowSpacing: 10

                            Repeater {
                                model: [
                                    { k: "SUPER + Return",    d: I18n.t("Terminal aç", "Open terminal") },
                                    { k: "SUPER + Space",     d: I18n.t("OmniLauncher — uygulama ve komutlar", "OmniLauncher — apps & commands") },
                                    { k: "SUPER + Tab",       d: I18n.t("Çalışma alanı ve pencere kuşbakışı", "Workspace & window overview") },
                                    { k: "SUPER + Q",         d: I18n.t("Aktif pencereyi kapat", "Close active window") },
                                    { k: "SUPER + I",         d: I18n.t("Enyxma Ayarlar ve Bakım Merkezi", "Enyxma Settings & Maintenance") },
                                    { k: "SUPER + K",         d: I18n.t("Enyxma Kit — kısayollar ve araçlar", "Enyxma Kit — shortcuts & tools") },
                                    { k: "SUPER + L",         d: I18n.t("Ekranı kilitle", "Lock screen") },
                                    { k: "SUPER + SHIFT + S", d: I18n.t("Ekran alıntısı stüdyosu", "Screenshot studio") }
                                ]
                                delegate: Rectangle {
                                    required property var modelData
                                    Layout.fillWidth: true
                                    implicitHeight: 62
                                    radius: root.r
                                    color: Theme.surface1
                                    border.width: 1
                                    border.color: Theme.borderSubtle

                                    Column {
                                        anchors.verticalCenter: parent.verticalCenter
                                        anchors.left: parent.left; anchors.right: parent.right; anchors.margins: 14
                                        spacing: 3
                                        Text { text: modelData.k; color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall; font.bold: true }
                                        Text { width: parent.width; text: modelData.d; color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: Theme.fontSizeSmall; elide: Text.ElideRight }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // ── Alt Gezinme Çubuğu ────────────────────────────────────
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 62
                color: Qt.rgba(Theme.bgDark.r, Theme.bgDark.g, Theme.bgDark.b, StyleTokens.isSolid ? 0.92 : 0.55)

                Rectangle {
                    anchors { top: parent.top; left: parent.left; right: parent.right }
                    height: 1
                    color: Theme.borderSubtle
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 28
                    anchors.rightMargin: 28
                    spacing: 14

                    Rectangle {
                        visible: root.step > 0
                        implicitWidth: prevTxt.implicitWidth + 24
                        implicitHeight: 38
                        radius: root.r
                        color: prevMa.containsMouse ? Theme.surfaceHover : Theme.bgDark
                        border.width: 1
                        border.color: Theme.borderSubtle

                        Text {
                            id: prevTxt; anchors.centerIn: parent
                            text: "← " + I18n.t("GERİ", "BACK")
                            color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true
                        }
                        MouseArea { id: prevMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: WelcomeState.prevStep() }
                    }

                    Text {
                        visible: root.step === 0
                        text: I18n.t("Atla ve kapat: ESC", "Skip: ESC")
                        color: Theme.textMuted
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                    }

                    Item { Layout.fillWidth: true }

                    Text {
                        text: (root.step + 1) + " / " + WelcomeState.stepCount
                        color: Theme.textSecondary
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeSmall
                    }

                    Item { Layout.fillWidth: true }

                    Rectangle {
                        visible: root.step === WelcomeState.stepCount - 1
                        implicitWidth: openSetTxt.implicitWidth + 22
                        implicitHeight: 38
                        radius: root.r
                        color: openSetMa.containsMouse ? Theme.surfaceHover : Theme.bgDark
                        border.width: 1
                        border.color: Theme.borderSubtle

                        Text {
                            id: openSetTxt; anchors.centerIn: parent
                            text: I18n.t("AYARLARI AÇ", "OPEN SETTINGS")
                            color: Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true
                        }
                        MouseArea {
                            id: openSetMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                WelcomeState.finish()
                                SettingsState.open("system")
                            }
                        }
                    }

                    Rectangle {
                        implicitWidth: nextTxt.implicitWidth + 28
                        implicitHeight: 38
                        radius: root.r
                        color: nextMa.containsMouse ? Theme.accent : Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.90)
                        border.width: 1
                        border.color: Theme.accent

                        Text {
                            id: nextTxt; anchors.centerIn: parent
                            text: root.step < WelcomeState.stepCount - 1
                                ? (I18n.t("İLERİ", "NEXT") + " →")
                                : ("✓ " + I18n.t("MASAÜSTÜNE BAŞLA", "START DESKTOP"))
                            color: Theme.accentOn; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true
                        }
                        MouseArea { id: nextMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: WelcomeState.nextStep() }
                    }
                }
            }
        }
    }
}
