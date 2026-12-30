pragma Singleton
import Quickshell
import Quickshell.Hyprland
import QtQuick

Singleton {
    id: root

    readonly property int focusedWorkspaceId: Hyprland.focusedWorkspace?.id ?? 1
    readonly property var workspaces: Hyprland.workspaces
    readonly property string activeWindowTitle: Hyprland.activeToplevel?.title ?? ""
    readonly property bool isFullscreen: Hyprland.focusedWorkspace?.hasFullscreen ?? false

    // En az 4 sabit calisma alani (01..04) + varsa daha yuksek dolu/aktif alanlar
    // Yalnizca ID listesi gercekten degistiginde yeniden uretilir; odak gecislerinde
    // Repeater'in tum hucreleri gereksiz yere yikip kurmasini engeller.
    readonly property string workspaceIdsKey: {
        const seen = {}
        for (let i = 1; i <= 4; i++) seen[i] = true
        const wsList = Hyprland.workspaces ? Hyprland.workspaces.values : []
        for (let i = 0; i < wsList.length; i++) {
            const w = wsList[i]
            if (w && w.id > 0) seen[w.id] = true
        }
        const ids = Object.keys(seen).map(k => parseInt(k, 10)).filter(n => n > 0)
        ids.sort((a, b) => a - b)
        return ids.join(",")
    }

    property var workspaceSlots: [ { id: 1 }, { id: 2 }, { id: 3 }, { id: 4 } ]

    function rebuildWorkspaceSlots() {
        const parts = root.workspaceIdsKey.split(",")
        const next = []
        for (let i = 0; i < parts.length; i++) {
            const n = parseInt(parts[i], 10)
            if (n > 0) next.push({ id: n })
        }
        if (next.length > 0) root.workspaceSlots = next
    }

    onWorkspaceIdsKeyChanged: root.rebuildWorkspaceSlots()
    Component.onCompleted: root.rebuildWorkspaceSlots()

    // Acik pencereleri olan calisma alanlari kumesi
    readonly property var occupiedWorkspaceIds: {
        const ids = {}
        const tl = Hyprland.toplevels ? Hyprland.toplevels.values : []
        for (let i = 0; i < tl.length; i++) {
            const t = tl[i]
            if (t && t.workspace && t.workspace.id > 0) {
                ids[t.workspace.id] = true
            }
        }
        return ids
    }

    function isOccupied(wsId) {
        return !!root.occupiedWorkspaceIds[wsId]
    }

    // Ozel calisma alani (special:magic) icindeki pencere sayisi
    readonly property int magicWindowCount: {
        let count = 0
        const tl = Hyprland.toplevels ? Hyprland.toplevels.values : []
        for (let i = 0; i < tl.length; i++) {
            const t = tl[i]
            if (t && t.workspace && t.workspace.id < 0) {
                const n = String(t.workspace.name || "")
                if (n === "special:magic" || n.indexOf("special:") === 0) {
                    count++
                }
            }
        }
        return count
    }

    readonly property bool magicActive: {
        const tw = Hyprland.activeToplevel?.workspace
        if (tw && tw.id < 0) return true
        return false
    }

    function switchWorkspace(id) {
        if (!(id > 0)) return
        Hyprland.dispatch("hl.dsp.focus({ workspace = " + id + " })")
    }

    function toggleMagic() {
        Hyprland.dispatch('hl.dsp.workspace.toggle_special("magic")')
    }
}
