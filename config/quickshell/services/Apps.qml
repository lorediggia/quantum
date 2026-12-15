pragma Singleton
import QtQuick
import Quickshell
import qs.core

Singleton {
    readonly property var uses: Cfg.launches
    readonly property var list: [...DesktopEntries.applications.values].sort((a, b) => (uses[b.id] ?? 0) - (uses[a.id] ?? 0) || a.name.localeCompare(b.name))
    readonly property var keys: list.map(a => a.name.toLowerCase())
    function search(q) {
        q = q.toLowerCase()
        if (!q) return list
        const hits = []
        keys.forEach((k, i) => { const at = k.indexOf(q); if (at >= 0) hits.push([at, i]) })
        return hits.sort((a, b) => a[0] - b[0] || a[1] - b[1]).map(h => list[h[1]])
    }
    function launch(e) { Cfg.launches = Object.assign({}, uses, { [e.id]: (uses[e.id] ?? 0) + 1 }); e.execute() }
    function icon(cls) { return DesktopEntries.heuristicLookup(cls)?.icon || cls }
    function name(cls) { return DesktopEntries.heuristicLookup(cls)?.name || cls }
}
