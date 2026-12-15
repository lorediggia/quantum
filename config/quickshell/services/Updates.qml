pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    property bool pending: false
    Process {
        id: check
        command: ["sh", "-c", 'r=$(checkupdates); [ $? = 1 ] && exit 2; [ "$r$(yay -Qua)" ]']
        onExited: code => { if (code < 2) pending = !code }
    }
    Timer { running: true; repeat: true; triggeredOnStart: true; interval: 3600000; onTriggered: check.running = true }
    Timer { id: settle; interval: 5000; onTriggered: check.running ? restart() : check.running = true }
    FileView { path: "/var/log/pacman.log"; preload: false; watchChanges: true; onFileChanged: settle.restart() }
}
