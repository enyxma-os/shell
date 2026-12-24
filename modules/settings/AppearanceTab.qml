import QtQuick
import QtQuick.Layouts
import "../../services"
import "../../widgets"

/**
 * AppearanceTab — Yüzey Stili (Solid / Glass), Renk Paleti, Duvar Kağıdı
 * görünümü, Hyprland pencere geometrisi ve efektler.
 */
Flickable {
    id: root
    contentWidth: width
    contentHeight: grid.implicitHeight + 16
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    property int subTab: 0
    readonly property int r: StyleTokens.isSolid ? 0 : Theme.radiusSmall

    SettingsGrid {
        id: grid

        SettingsSubTabs {
            width: grid.colWidth
            tabs: [I18n.t("Yüzey ve Palet", "Surface & Palette"), I18n.t("Pencere ve Efektler", "Windows & Effects")]
            currentIndex: root.subTab
            onCurrentIndexChanged: root.subTab = currentIndex
        }

        // ── Alt sekme 0: Yüzey Stili (Solid / Glass) ─────────────────
        SettingsCard {
            visible: root.subTab === 0
            title: I18n.t("Yüzey Stili", "Surface Style")
            subtitle: I18n.t("Kabuk yüzey malzemesi, köşe geometrisi ve üst çubuk düzeni", "Shell surface material, corner geometry, and top bar layout")

            RowLayout {
                width: parent.width
                spacing: 10

                Repeater {
                    model: StyleTokens.profiles
                    delegate: Rectangle {
                        id: profCard
                        required property var modelData
                        readonly property bool active: StyleTokens.profileId === modelData.id
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        Layout.minimumWidth: 0
                        implicitHeight: 68
                        clip: true
                        radius: root.r
                        color: active ? Theme.surfaceActive : (profMa.containsMouse ? Theme.surfaceHover : Theme.bgDark)
                        border.color: active ? Theme.accent : Theme.borderSubtle
                        border.width: 1

                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left; anchors.right: parent.right; anchors.margins: 12
                            spacing: 4

                            RowLayout {
                                width: parent.width; spacing: 6
                                Text {
                                    text: {
                                        var nm = I18n.isEn ? profCard.modelData.nameEn : profCard.modelData.nameTr
                                        return Theme.uppercaseLabels ? I18n.upper(nm) : nm
                                    }
                                    color: profCard.active ? Theme.accent : Theme.textPrimary
                                    font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall; font.bold: true
                                    Layout.fillWidth: true; elide: Text.ElideRight
                                }
                                Rectangle {
                                    visible: profCard.active
                                    implicitWidth: activeLbl.implicitWidth + 12; implicitHeight: Theme.scaled(20); radius: StyleTokens.isSolid ? 0 : 4; color: Theme.accent
                                    Text { id: activeLbl; anchors.centerIn: parent; text: I18n.t("AKTİF", "ACTIVE"); color: Theme.accentOn; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
                                }
                            }
                            Text {
                                width: parent.width
                                text: I18n.isEn ? profCard.modelData.descEn : profCard.modelData.descTr
                                color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: Theme.fontSizeXS; elide: Text.ElideRight
                            }
                        }

                        MouseArea {
                            id: profMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: WallpaperState.setStyleProfile(profCard.modelData.id)
                        }
                    }
                }
            }
        }

        // ── Alt sekme 0: Arayüz Ölçeği ve Yazı Boyutu ────────────────
        SettingsCard {
            visible: root.subTab === 0
            title: I18n.t("Arayüz Ölçeği", "Interface Scale")
            subtitle: I18n.t("Monitör ölçeğini değiştirmeden yalnızca Enyxma kabuk yazı ve ikonlarını ölçekler", "Scales Enyxma shell text and icons without changing monitor scale")

            RowLayout {
                width: parent.width
                spacing: 8

                Repeater {
                    model: [
                        { val: 0.90, pct: "90%",  label: I18n.t("Kompakt", "Compact") },
                        { val: 1.00, pct: "100%", label: I18n.t("Standart", "Standard") },
                        { val: 1.15, pct: "115%", label: I18n.t("Rahat", "Comfortable") },
                        { val: 1.25, pct: "125%", label: I18n.t("Geniş", "Large") }
                    ]

                    delegate: Rectangle {
                        id: scaleCard
                        required property var modelData
                        readonly property bool active: Math.abs(SettingsState.uiScale - modelData.val) < 0.03
                        Layout.fillWidth: true
                        implicitHeight: Theme.scaled(52)
                        radius: root.r
                        color: active ? Theme.surfaceActive : (scMa.containsMouse ? Theme.surfaceHover : Theme.bgDark)
                        border.color: active ? Theme.accent : Theme.borderSubtle
                        border.width: 1

                        Column {
                            anchors.centerIn: parent
                            spacing: 2

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: scaleCard.modelData.pct
                                color: scaleCard.active ? Theme.accent : Theme.textPrimary
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeNormal
                                font.bold: true
                            }

                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: scaleCard.modelData.label
                                color: scaleCard.active ? Theme.textPrimary : Theme.textSecondary
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSizeXS
                            }
                        }

                        MouseArea {
                            id: scMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: SettingsState.setUiScale(scaleCard.modelData.val)
                        }
                    }
                }
            }
        }

        // ── Alt sekme 0: Renk Paleti (Stil profilinden tamamen bağımsız) ──
        SettingsCard {
            visible: root.subTab === 0
            title: I18n.t("Renk Paleti", "Color Palette")
            subtitle: I18n.t("Duvar kağıdından dinamik renk veya sabit palet — her yüzey stilinde çalışır", "Wallpaper-adaptive or curated fixed palette — works with any surface style")

            GridLayout {
                width: parent.width
                columns: width >= 540 ? 2 : 1
                rowSpacing: 8
                columnSpacing: 10

                Repeater {
                    model: ColorPalette.curatedPalettes

                    delegate: Rectangle {
                        id: palCard
                        required property var modelData
                        readonly property bool active: ColorPalette.paletteId === modelData.id
                        Layout.fillWidth: true
                        implicitHeight: 52
                        radius: root.r
                        color: active ? Theme.surfaceActive : (palCardMa.containsMouse ? Theme.surfaceHover : Theme.bgDark)
                        border.color: active ? Theme.accent : Theme.borderSubtle
                        border.width: 1

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            spacing: 10

                            Column {
                                Layout.fillWidth: true
                                spacing: 2

                                Text {
                                    width: parent.width
                                    text: palCard.modelData.id === "auto"
                                        ? I18n.t("Duvar Kağıdı — Otomatik", "Wallpaper — Auto")
                                        : palCard.modelData.name
                                    color: palCard.active ? Theme.accent : Theme.textPrimary
                                    font.family: Theme.fontPanelBody
                                    font.pixelSize: Theme.fontSizeSmall
                                    font.bold: palCard.active
                                    elide: Text.ElideRight
                                }

                                Text {
                                    width: parent.width
                                    text: palCard.modelData.id === "auto"
                                        ? I18n.t("Aktif duvar kağıdından canlı renk üretir", "Live colors extracted from wallpaper")
                                        : (palCard.modelData.group === "technical"
                                            ? I18n.t("Yüksek kontrast koyu palet", "High-contrast dark palette")
                                            : I18n.t("Küratörlü renk paleti", "Curated color palette"))
                                    color: Theme.textSecondary
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSizeXS
                                    elide: Text.ElideRight
                                }
                            }

                            Row {
                                spacing: 3
                                Layout.alignment: Qt.AlignVCenter

                                Repeater {
                                    model: palCard.modelData.swatches || []
                                    delegate: Rectangle {
                                        required property var modelData
                                        width: 10
                                        height: 16
                                        radius: StyleTokens.isSolid ? 0 : 3
                                        color: modelData
                                        border.color: Theme.borderSubtle
                                        border.width: 1
                                    }
                                }
                            }
                        }

                        MouseArea {
                            id: palCardMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: WallpaperState.setPalette(palCard.modelData.id)
                        }
                    }
                }
            }
        }

        // ── Alt sekme 0: Galeri ve Hareket Tercihleri ────────────────
        SettingsCard {
            visible: root.subTab === 0
            title: I18n.t("Galeri ve Hareket", "Gallery & Motion")
            subtitle: I18n.t("Duvar kağıdı seçici düzeni ve animasyon tercihi", "Wallpaper picker layout and animation preference")

            RowLayout {
                width: parent.width
                spacing: 10

                Repeater {
                    model: [
                        { id: "console",  title: I18n.t("Film Şeridi Konsolu", "Filmstrip Console"), desc: I18n.t("Geniş önizleme ve alt şerit", "Large preview and bottom strip") },
                        { id: "carousel", title: I18n.t("Akordeon Karusel", "Accordion Carousel"),   desc: I18n.t("Yatay katlanan kart galerisi", "Horizontal folding card gallery") }
                    ]

                    delegate: Rectangle {
                        id: stageBtn
                        required property var modelData
                        readonly property bool active: SettingsState.wallpaperStage === modelData.id
                        Layout.fillWidth: true
                        implicitHeight: 54
                        radius: root.r
                        color: active ? Theme.surfaceActive : (stageMa.containsMouse ? Theme.surfaceHover : Theme.bgDark)
                        border.color: active ? Theme.accent : Theme.borderSubtle
                        border.width: 1

                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left; anchors.right: parent.right; anchors.margins: 12
                            spacing: 2

                            Text {
                                width: parent.width
                                text: stageBtn.modelData.title
                                color: stageBtn.active ? Theme.accent : Theme.textPrimary
                                font.family: Theme.fontPanelBody
                                font.pixelSize: Theme.fontSizeSmall
                                font.bold: stageBtn.active
                                elide: Text.ElideRight
                            }
                            Text {
                                width: parent.width
                                text: stageBtn.modelData.desc
                                color: Theme.textSecondary
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSizeXS
                                elide: Text.ElideRight
                            }
                        }

                        MouseArea {
                            id: stageMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: SettingsState.setWallpaperStage(stageBtn.modelData.id)
                        }
                    }
                }
            }

            SettingsSwitchRow {
                showDivider: false
                title: I18n.t("Hareket ve Animasyonları Azalt", "Reduce Motion")
                subtitle: I18n.t("Panel geçişlerini anlık hale getirir", "Make panel transitions instant")
                checked: SettingsState.reduceMotion
                onToggled: SettingsState.toggleBoolSetting("reduceMotion", I18n.t("Hareket tercihi güncellendi", "Motion preference updated"))
            }
        }

        // ── Alt sekme 1: Hyprland Pencere Geometrisi ─────────────────
        SettingsCard {
            visible: root.subTab === 1
            title: I18n.t("Pencere Geometrisi", "Window Geometry")
            subtitle: I18n.t("Köşe, boşluk, kenarlık ve opaklık değerleri", "Rounding, gaps, border width, and opacity")

            headerRight: Rectangle {
                visible: SettingsState.customHyprStyle
                implicitWidth: 112; implicitHeight: 22; radius: StyleTokens.isSolid ? 0 : 6
                color: rstHyprMa.containsMouse ? Theme.surfaceHover : Theme.surface2
                border.color: rstHyprMa.containsMouse ? Theme.accent : Theme.borderSubtle; border.width: 1
                Text { anchors.centerIn: parent; text: I18n.t("STİL VARSAYILANI", "STYLE DEFAULT"); color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
                MouseArea { id: rstHyprMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.resetHyprStyle() }
            }

            EnyxmaStepperRow {
                flat: true
                title: I18n.t("Köşe Yuvarlaklığı", "Corner Radius")
                subtitle: I18n.t("Pencere köşe yumuşaklığı", "Window corner rounding")
                valueText: SettingsState.hyprRounding + " px"
                onDecrement: SettingsState.setHyprSetting("hyprRounding", Math.max(0, SettingsState.hyprRounding - 2), I18n.t("Köşe yuvarlaklığı güncellendi", "Corner radius updated"))
                onIncrement: SettingsState.setHyprSetting("hyprRounding", Math.min(24, SettingsState.hyprRounding + 2), I18n.t("Köşe yuvarlaklığı güncellendi", "Corner radius updated"))
            }

            EnyxmaStepperRow {
                flat: true
                title: I18n.t("İç Pencere Boşluğu", "Inner Gaps")
                subtitle: I18n.t("Yan yana pencereler arası mesafe", "Spacing between tiled windows")
                valueText: SettingsState.hyprGapsIn + " px"
                onDecrement: SettingsState.setHyprSetting("hyprGapsIn", Math.max(0, SettingsState.hyprGapsIn - 2), I18n.t("İç boşluk güncellendi", "Inner gaps updated"))
                onIncrement: SettingsState.setHyprSetting("hyprGapsIn", Math.min(24, SettingsState.hyprGapsIn + 2), I18n.t("İç boşluk güncellendi", "Inner gaps updated"))
            }

            EnyxmaStepperRow {
                flat: true
                title: I18n.t("Dış Kenar Boşluğu", "Outer Gaps")
                subtitle: I18n.t("Pencereler ile ekran kenarı arası", "Spacing from screen edge")
                valueText: SettingsState.hyprGapsOut + " px"
                onDecrement: SettingsState.setHyprSetting("hyprGapsOut", Math.max(0, SettingsState.hyprGapsOut - 2), I18n.t("Dış boşluk güncellendi", "Outer gaps updated"))
                onIncrement: SettingsState.setHyprSetting("hyprGapsOut", Math.min(32, SettingsState.hyprGapsOut + 2), I18n.t("Dış boşluk güncellendi", "Outer gaps updated"))
            }

            EnyxmaStepperRow {
                flat: true
                title: I18n.t("Kenarlık Kalınlığı", "Border Width")
                subtitle: I18n.t("Aktif ve pasif pencere çerçevesi", "Active and inactive border size")
                valueText: SettingsState.hyprBorderSize + " px"
                onDecrement: SettingsState.setHyprSetting("hyprBorderSize", Math.max(0, SettingsState.hyprBorderSize - 1), I18n.t("Kenarlık kalınlığı güncellendi", "Border width updated"))
                onIncrement: SettingsState.setHyprSetting("hyprBorderSize", Math.min(6, SettingsState.hyprBorderSize + 1), I18n.t("Kenarlık kalınlığı güncellendi", "Border width updated"))
            }

            EnyxmaStepperRow {
                flat: true
                title: I18n.t("Aktif Pencere Opaklığı", "Active Opacity")
                subtitle: I18n.t("Odaktaki pencere saydamlığı", "Focused window opacity")
                valueText: Math.round(SettingsState.hyprActiveOpacity * 100) + "%"
                onDecrement: SettingsState.setHyprSetting("hyprActiveOpacity", Math.max(0.75, Math.round((SettingsState.hyprActiveOpacity - 0.05) * 100) / 100), I18n.t("Aktif opaklık güncellendi", "Active opacity updated"))
                onIncrement: SettingsState.setHyprSetting("hyprActiveOpacity", Math.min(1.00, Math.round((SettingsState.hyprActiveOpacity + 0.05) * 100) / 100), I18n.t("Aktif opaklık güncellendi", "Active opacity updated"))
            }

            EnyxmaStepperRow {
                flat: true; showDivider: false
                title: I18n.t("Pasif Pencere Opaklığı", "Inactive Opacity")
                subtitle: I18n.t("Arka plan pencere saydamlığı", "Unfocused window opacity")
                valueText: Math.round(SettingsState.hyprInactiveOpacity * 100) + "%"
                onDecrement: SettingsState.setHyprSetting("hyprInactiveOpacity", Math.max(0.70, Math.round((SettingsState.hyprInactiveOpacity - 0.05) * 100) / 100), I18n.t("Pasif opaklık güncellendi", "Inactive opacity updated"))
                onIncrement: SettingsState.setHyprSetting("hyprInactiveOpacity", Math.min(1.00, Math.round((SettingsState.hyprInactiveOpacity + 0.05) * 100) / 100), I18n.t("Pasif opaklık güncellendi", "Inactive opacity updated"))
            }
        }

        // ── Alt sekme 1: Görsel Efektler ─────────────────────────────
        SettingsCard {
            visible: root.subTab === 1
            title: I18n.t("Görsel Efektler", "Visual Effects")
            subtitle: I18n.t("Bulanıklık, gölge ve pencere geçişleri", "Blur, shadows, and window transitions")

            SettingsSwitchRow {
                title: I18n.t("Pencere Bulanıklığı", "Window Blur")
                subtitle: I18n.t("Saydam pencerelerin arkasında bulanıklık uygular", "Background blur behind translucent windows")
                checked: SettingsState.hyprBlur
                onToggled: SettingsState.setHyprSetting("hyprBlur", !SettingsState.hyprBlur, I18n.t("Bulanıklık güncellendi", "Blur updated"))
            }

            SettingsSwitchRow {
                title: I18n.t("Pencere Gölgesi", "Window Shadow")
                subtitle: I18n.t("Pencerelerin altında derinlik gölgesi çizer", "Drop shadows beneath windows")
                checked: SettingsState.hyprShadow
                onToggled: SettingsState.setHyprSetting("hyprShadow", !SettingsState.hyprShadow, I18n.t("Pencere gölgesi güncellendi", "Window shadow updated"))
            }

            SettingsSwitchRow {
                showDivider: false
                title: I18n.t("Hyprland Animasyonları", "Hyprland Animations")
                subtitle: I18n.t("Pencere ve çalışma alanı geçiş efektleri", "Window and workspace transition animations")
                checked: SettingsState.hyprAnimations
                onToggled: SettingsState.setHyprSetting("hyprAnimations", !SettingsState.hyprAnimations, I18n.t("Hyprland animasyonları güncellendi", "Hyprland animations updated"))
            }
        }
    }
}
