pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.core

Singleton {
    id: root
    readonly property bool active: Ui.open === "settings" && Ui.tab === 4
    readonly property int span: 60
    property var h: ({})
    property var last: ({})
    property var gpu: null
    property real memTotal: 0

    function cur(k) { const a = h[k]; return a?.length ? a[a.length - 1] : 0 }
    function bytes(b) { const i = Math.min(4, Math.floor(Math.log(Math.max(1, b)) / Math.log(1024))); return (b / 1024 ** i).toFixed(i ? 1 : 0) + " " + "BKMGT"[i] + (i ? "B" : "") }
    function peak(a, b) { return Math.max(1024, ...(h[a] ?? []), ...(h[b] ?? [])) }
    function read(f) { f.reload(); return f.text().trim().split("\n").map(l => l.trim().split(/[:\s]+/)) }
    function delta(k, v) { const p = last[k]; last[k] = v; return p === undefined ? 0 : Math.max(0, v - p) }
    function sum(rows, i) { return rows.reduce((s, r) => s + +r[i], 0) }

    function tick() {
        const now = Date.now() / 1000, dt = now - (last.t ?? now - 1), o = {}, push = (k, v) => o[k] = [...(h[k] ?? []).slice(1 - span), v]
        last.t = now
        const c = read(stat)[0].slice(1).map(Number), idle = c[3] + c[4], all = c.reduce((a, b) => a + b)
        const busy = delta("busy", all - idle), total = delta("total", all)
        push("cpu", total ? busy / total : 0)
        const m = {}
        for (const r of read(mem)) m[r[0]] = +r[1] * 1024
        memTotal = m.MemTotal
        push("mem", 1 - m.MemAvailable / m.MemTotal)
        const n = read(net).slice(2).filter(r => r[0] !== "lo")
        push("rx", delta("rx", sum(n, 1)) / dt)
        push("tx", delta("tx", sum(n, 9)) / dt)
        const d = read(disk).filter(r => /^(nvme\d+n\d+|[sv]d[a-z]+|mmcblk\d+)$/.test(r[2]))
        push("rd", delta("rd", sum(d, 5) * 512) / dt)
        push("wr", delta("wr", sum(d, 9) * 512) / dt)
        if (gpu) push("gpu", gpu[0] / 100)
        h = o
    }

    onActiveChanged: if (active) { h = {}; last = {}; tick() }
    Timer { running: root.active; repeat: true; interval: 1000; onTriggered: root.tick() }
    FileView { id: stat; path: "/proc/stat"; blockLoading: true }
    FileView { id: mem; path: "/proc/meminfo"; blockLoading: true }
    FileView { id: net; path: "/proc/net/dev"; blockLoading: true }
    FileView { id: disk; path: "/proc/diskstats"; blockLoading: true }
    Process {
        running: root.active
        command: ["nvidia-smi", "--query-gpu=utilization.gpu,memory.used,memory.total,temperature.gpu", "--format=csv,noheader,nounits", "-lms", "1000"]
        stdout: SplitParser { onRead: l => root.gpu = l.split(",").map(Number) }
    }
}
