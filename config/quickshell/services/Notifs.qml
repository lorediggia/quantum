pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs.core

Singleton {
    id: root

    readonly property var list: server.trackedNotifications.values
    readonly property int count: list.length
    readonly property string icon: Cfg.dnd ? "󰂛" : "󰂚"
    readonly property ListModel toasts: ListModel {}

    NotificationServer {
        id: server
        keepOnReload: false
        bodySupported: true
        actionsSupported: true
        imageSupported: true
        onNotification: n => {
            n.tracked = true
            const urgent = n.urgency === NotificationUrgency.Critical || n.appName === "Shell"
            if (Cfg.dnd && !urgent) return
            root.toasts.insert(0, { nid: n.id, summary: n.summary || n.appName, body: root.plain(n.body), icon: root.iconFor(n) })
            if (root.toasts.count > 1) root.toasts.remove(1)
            life.interval = (urgent ? 14 : 6) * 1000
            life.restart()
        }
    }
    Timer { id: life; onTriggered: if (root.toasts.count) root.toasts.remove(0) }

    function plain(s) { return s.replace(/<[^>]*>/g, "") }

    readonly property var glyphs: [[/batter|charg/i, "󰂃"], [/bluetooth|paired|headphone/i, "󰂯"], [/wi-?fi|network|internet/i, "󰖩"],
        [/volume|audio|mic/i, "󰕾"], [/download/i, "󰇚"], [/screenshot|grim/i, "󰹑"], [/update|upgrade|pacman|yay/i, "󰚰"],
        [/mail|message|chat|reply/i, "󰍡"], [/calendar|event|remind/i, "󰃭"], [/usb|mount|drive|disk/i, "󰕓"],
        [/music|spotify|track/i, "󰎇"], [/error|fail|warn/i, "󰀨"], [/done|complete|saved|copied/i, "󰗠"]]
    function glyph(s) { return glyphs.find(g => g[0].test(s))?.[1] ?? "󰂚" }
    function iconFor(n) {
        const ic = n.appIcon ?? ""
        if (n.image || [...ic].length === 1 || /^\/|:\/\//.test(ic)) return n.image || ic
        const name = ic || DesktopEntries.byId(n.desktopEntry)?.icon || DesktopEntries.heuristicLookup(n.appName)?.icon || ""
        return (name && n.appName !== "Shell" ? Quickshell.iconPath(name, true) : "") || glyph(`${n.summary} ${n.appName} ${n.body}`)
    }
    function untoast(id) { for (let i = 0; i < toasts.count; i++) if (toasts.get(i).nid === id) return toasts.remove(i) }
    function activate(id) { list.find(n => n.id === id)?.actions.find(a => a.identifier === "default")?.invoke(); dismiss(id) }
    function dismiss(id) { list.find(n => n.id === id)?.dismiss(); untoast(id) }
    function clear() { for (const n of [...list]) n.dismiss(); toasts.clear() }
    function toggleDnd() { Cfg.dnd = !Cfg.dnd; if (Cfg.dnd) toasts.clear() }
}
