pragma Singleton
import QtQuick
import Quickshell
import qs.core

Singleton {
    function icon(n) {
        switch (n) {
        case "caffeine": return Caffeine.icon
        case "audio": return Audio.icon
        case "wifi": return Net.icon
        case "bluetooth": return Bt.icon
        case "notifications": return Notifs.icon
        case "battery": return Power.icon
        case "profile": return Power.profileIcon
        default: return Ui.icons[n] ?? "?"
        }
    }
    function on(n) { return n === "caffeine" ? Caffeine.active : n === "notifications" ? Cfg.dnd : n === "wifi" ? Net.on : n === "bluetooth" ? Bt.on : false }
    function dot(n) { return n === "notifications" ? Notifs.count > 0 && !Cfg.dnd : n === "update" ? Updates.pending : false }
    function alt(n) {
        switch (n) {
        case "audio": return Audio.toggleMute()
        case "wifi": return Net.toggle()
        case "bluetooth": return Bt.setPower(!Bt.on)
        case "notifications": return Notifs.toggleDnd()
        default: return run(n)
        }
    }
    function run(n, w, h) {
        switch (n) {
        case "caffeine": return Caffeine.toggle()
        case "battery": return Ui.toggle("sidebar")
        case "profile": return Power.cycleProfile()
        case "gamemode": return Util.spawn("gamemode")
        case "update": Util.spawn("kitty update"); return Ui.close()
        case "stickers": Ui.open = "sidebar"; return Stickers.add(w ?? Cfg.look.drawerW, h ?? 700)
        default: Ui.toggle(n)
        }
    }
}
