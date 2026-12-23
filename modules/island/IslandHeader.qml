import Quickshell
import QtQuick
import QtQuick.Layouts
import "../../services"

/**
 * IslandHeader — Enyxma Island ust komuta cubugu.
 *
 * Sol: Aktif sekmesi genisleyen sekme hapi (Notchy esinli, Solid/Glass uyumlu).
 * Sag: Tek tik hizli komuta simgeleri (DND, Kayit, Alinti, Lens, Sustur, Uyanik Tut, Sabitle, Kilitle).
 */
Item {
    id: root

    implicitHeight: 34

    readonly property bool solid: StyleTokens.isSolid
    property string hoveredHint: ""

    readonly property var tabs: {
        var _l = I18n.lang
        return [
            { id: "home",      icon: "󰋜", label: I18n.t("Kokpit", "Cockpit") },
            { id: "media",     icon: "󰝚", label: I18n.t("Medya", "Media") },
            { id: "timer",     icon: "󰔟", label: I18n.t("Sayaç", "Timer") },
            { id: "clipboard", icon: "󰅌", label: I18n.t("Pano", "Clipboard") },
            { id: "calendar",  icon: "󰃭", label: I18n.t("Takvim", "Calendar") }
        ]
    }

    component QuickBtn: Rectangle {
        id: qb
        property string icon: ""
        property string hint: ""
        property bool active: false
        property bool danger: false
        signal triggered()

        implicitWidth: 28
        implicitHeight: 28
        radius: root.solid ? 0 : 14
        color: qb.active
            ? Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.20)
            : (qbMa.containsMouse ? Theme.surfaceHover : "transparent")
        border.width: 0

        Text {
            anchors.centerIn: parent
            text: qb.icon
            color: qb.danger
                ? Theme.danger
                : (qb.active ? Theme.accent : (qbMa.containsMouse ? Theme.textPrimary : Theme.textSecondary))
            font.family: Theme.fontMono
            font.pixelSize: 13
            font.bold: qb.active
        }

        MouseArea {
            id: qbMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onEntered: root.hoveredHint = qb.hint
            onExited: {
                if (root.hoveredHint === qb.hint) root.hoveredHint = ""
            }
            onClicked: qb.triggered()
        }
    }

    RowLayout {
        anchors.fill: parent
        spacing: 8

        // Sol: Genisleyen Sekme Hapi (yuzey tonuyla ayrilir, kalabalik cizgi yok)
        Rectangle {
            Layout.alignment: Qt.AlignVCenter
            implicitHeight: 30
            implicitWidth: tabRow.implicitWidth + 6
            radius: root.solid ? 0 : 15
            color: Theme.surface1
            border.width: 0

            RowLayout {
                id: tabRow
                anchors.centerIn: parent
                spacing: 3

                Repeater {
                    model: root.tabs
                    delegate: Rectangle {
                        id: tabPill
                        required property var modelData
                        readonly property bool isActive: IslandState.activeTab === modelData.id

                        implicitHeight: 24
                        implicitWidth: isActive ? (pillInner.implicitWidth + 18) : 28
                        radius: root.solid ? 0 : 12
                        color: isActive
                            ? Theme.accent
                            : (tabMa.containsMouse ? Theme.surfaceHover : "transparent")

                        Behavior on implicitWidth {
                            enabled: !Theme.reduceMotion
                            NumberAnimation { duration: 190; easing.type: Easing.OutCubic }
                        }

                        RowLayout {
                            id: pillInner
                            anchors.centerIn: parent
                            spacing: 5

                            Text {
                                text: tabPill.modelData.icon
                                color: tabPill.isActive ? Theme.accentOn : (tabMa.containsMouse ? Theme.textPrimary : Theme.textSecondary)
                                font.family: Theme.fontMono
                                font.pixelSize: 12
                                font.bold: tabPill.isActive
                                Layout.alignment: Qt.AlignVCenter
                            }

                            Text {
                                visible: tabPill.isActive
                                text: root.solid ? I18n.upper(tabPill.modelData.label) : tabPill.modelData.label
                                color: Theme.accentOn
                                font.family: root.solid ? Theme.fontMono : Theme.fontFamily
                                font.pixelSize: 11
                                font.bold: true
                                Layout.alignment: Qt.AlignVCenter
                            }
                        }

                        MouseArea {
                            id: tabMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: IslandState.setTab(tabPill.modelData.id)
                        }
                    }
                }
            }
        }

        // Orta: Canli ipucu veya saat/tarih damgasi
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            Text {
                anchors.centerIn: parent
                visible: root.hoveredHint.length > 0
                text: I18n.upper(root.hoveredHint)
                color: Theme.accent
                font.family: Theme.fontMono
                font.pixelSize: 10
                font.bold: true
                font.letterSpacing: 1.0
            }

            Text {
                anchors.centerIn: parent
                visible: root.hoveredHint.length === 0
                text: TimeState.hours + ":" + TimeState.minutes + "  ·  " + I18n.upper(TimeState.formattedDate)
                color: Theme.textSecondary
                font.family: Theme.fontMono
                font.pixelSize: 10
                font.bold: true
            }
        }

        // Sag: Sade ve yuksek degerli 5 komuta simgesi (sag ust barla cift tekrar yok)
        RowLayout {
            Layout.alignment: Qt.AlignVCenter
            spacing: 4

            QuickBtn {
                icon: "󰑋"
                hint: I18n.t("Ekran Kaydı", "Screen Record")
                onTriggered: {
                    IslandState.close()
                    Quickshell.execDetached(["enyxma-record", "panel", "toggle"])
                }
            }

            QuickBtn {
                icon: "✦"
                hint: I18n.t("Enyxma Lens", "Enyxma Lens")
                onTriggered: {
                    IslandState.close()
                    Quickshell.execDetached(["env", "-u", "QS_CONFIG_PATH", "enyxma-shot", "--lens"])
                }
            }

            QuickBtn {
                icon: "󰅶"
                hint: SettingsState.keepAwake ? I18n.t("Uyanık Tut: Açık", "Keep Awake: On") : I18n.t("Uyanık Tut", "Keep Awake")
                active: SettingsState.keepAwake
                onTriggered: SettingsState.toggleKeepAwake()
            }

            QuickBtn {
                icon: "󰐃"
                hint: IslandState.pinned ? I18n.t("Sabitlemeyi Kaldır", "Unpin Island") : I18n.t("Ada'yı Sabitle", "Pin Island")
                active: IslandState.pinned
                onTriggered: IslandState.togglePin()
            }

            QuickBtn {
                icon: "󰌾"
                hint: I18n.t("Ekranı Kilitle", "Lock Screen")
                onTriggered: {
                    IslandState.close()
                    Quickshell.execDetached(["enyxma-lock"])
                }
            }
        }
    }
}
