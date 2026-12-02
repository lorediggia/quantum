pragma Singleton
import QtQuick
import Quickshell

Singleton {
    readonly property var list: [...DesktopEntries.applications.values].sort((a, b) => a.name.localeCompare(b.name))
    readonly property var keys: list.map(a => a.name.toLowerCase())
    function search(q) {
        q = q.toLowerCase()
        if (!q) return list
        const hits = []
        keys.forEach((k, i) => { const at = k.indexOf(q); if (at >= 0) hits.push([at, i]) })
        return hits.sort((a, b) => a[0] - b[0] || a[1] - b[1]).map(h => list[h[1]])
    }
    function icon(cls) { return DesktopEntries.heuristicLookup(cls)?.icon || cls }
    function name(cls) { return DesktopEntries.heuristicLookup(cls)?.name || cls }
}
