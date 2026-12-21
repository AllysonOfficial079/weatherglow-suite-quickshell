pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property int historyLength: 28

    // --- Live Metrics ---
    property int cpuPercent: 0
    property int ramPercent: 0
    property string ramText: "-- / -- GB"
    property real netDownKBs: 0
    property real netUpKBs: 0
    property string netDownText: "0 KB/s"
    property string netUpText: "0 KB/s"
    property real netGraphMax: 1024 // Auto-scales (KB/s)

    // --- Rolling Graph History Arrays ---
    property var cpuHistory: Array(historyLength).fill(0)
    property var ramHistory: Array(historyLength).fill(0)
    property var netHistory: Array(historyLength).fill(0)

    // Internal delta tracking
    property real prevCpuTotal: -1
    property real prevCpuIdle: -1
    property real prevRxBytes: -1
    property real prevTxBytes: -1
    property real prevNetTimestamp: 0

    function formatRate(kbs) {
        if (kbs >= 1024) return (kbs / 1024).toFixed(1) + " MB/s"
        return Math.round(kbs) + " KB/s"
    }

    function pushHistory(arr, val) {
        const next = arr.slice(1)
        next.push(val)
        return next
    }

    function loadColor(pct) {
        if (pct >= 85) return "#F87171" // Coral red (high)
        if (pct >= 65) return "#FACC15" // Amber (moderate)
        return "#4ADE80"                // Emerald (cool)
    }

    Timer {
        interval: 1500
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (!statsProc.running) statsProc.running = true
        }
    }

    Process {
        id: statsProc
        command: [
            "sh", "-c",
            "head -n 1 /proc/stat; echo '---'; grep -E '^(MemTotal|MemAvailable):' /proc/meminfo; echo '---'; tail -n +3 /proc/net/dev"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                const sections = this.text.split("---")
                if (sections.length < 3) return

                // 1. CPU %
                const cpuLine = sections[0].trim().split(/\s+/)
                if (cpuLine.length >= 5) {
                    const user = Number(cpuLine[1]) || 0
                    const nice = Number(cpuLine[2]) || 0
                    const sys = Number(cpuLine[3]) || 0
                    const idle = Number(cpuLine[4]) || 0
                    const iowait = Number(cpuLine[5]) || 0
                    const irq = Number(cpuLine[6]) || 0
                    const softirq = Number(cpuLine[7]) || 0

                    const total = user + nice + sys + idle + iowait + irq + softirq
                    const idleAll = idle + iowait

                    if (root.prevCpuTotal >= 0) {
                        const dTotal = total - root.prevCpuTotal
                        const dIdle = idleAll - root.prevCpuIdle
                        if (dTotal > 0) {
                            const pct = Math.round(((dTotal - dIdle) / dTotal) * 100)
                            root.cpuPercent = Math.min(Math.max(0, pct), 100)
                            root.cpuHistory = root.pushHistory(root.cpuHistory, root.cpuPercent)
                        }
                    }
                    root.prevCpuTotal = total
                    root.prevCpuIdle = idleAll
                }

                // 2. RAM %
                const memLines = sections[1].trim().split("\n")
                let memTotalKB = 0
                let memAvailKB = 0
                for (let i = 0; i < memLines.length; i++) {
                    const parts = memLines[i].trim().split(/\s+/)
                    if (parts[0] === "MemTotal:") memTotalKB = Number(parts[1]) || 0
                    if (parts[0] === "MemAvailable:") memAvailKB = Number(parts[1]) || 0
                }
                if (memTotalKB > 0) {
                    const usedKB = memTotalKB - memAvailKB
                    const pct = Math.round((usedKB / memTotalKB) * 100)
                    root.ramPercent = Math.min(Math.max(0, pct), 100)
                    root.ramText = `${(usedKB / 1048576).toFixed(1)} / ${(memTotalKB / 1048576).toFixed(0)} GB`
                    root.ramHistory = root.pushHistory(root.ramHistory, root.ramPercent)
                }

                // 3. Network RX/TX (sum all non-loopback interfaces)
                const netLines = sections[2].trim().split("\n")
                let rxBytes = 0
                let txBytes = 0
                for (let i = 0; i < netLines.length; i++) {
                    const line = netLines[i].trim()
                    if (!line || line.startsWith("lo:")) continue
                    const parts = line.replace(":", " ").trim().split(/\s+/)
                    if (parts.length >= 10) {
                        rxBytes += Number(parts[1]) || 0
                        txBytes += Number(parts[9]) || 0
                    }
                }

                const now = Date.now()
                if (root.prevRxBytes >= 0 && root.prevNetTimestamp > 0) {
                    const elapsedSec = Math.max(0.2, (now - root.prevNetTimestamp) / 1000.0)
                    const downKBs = Math.max(0, (rxBytes - root.prevRxBytes) / 1024.0 / elapsedSec)
                    const upKBs = Math.max(0, (txBytes - root.prevTxBytes) / 1024.0 / elapsedSec)

                    root.netDownKBs = downKBs
                    root.netUpKBs = upKBs
                    root.netDownText = root.formatRate(downKBs)
                    root.netUpText = root.formatRate(upKBs)

                    const combined = downKBs + upKBs
                    const nextHist = root.pushHistory(root.netHistory, combined)
                    root.netHistory = nextHist

                    // Auto-scale network graph ceiling smoothly
                    let peak = 256
                    for (let i = 0; i < nextHist.length; i++) {
                        if (nextHist[i] > peak) peak = nextHist[i]
                    }
                    root.netGraphMax = peak * 1.15
                }
                root.prevRxBytes = rxBytes
                root.prevTxBytes = txBytes
                root.prevNetTimestamp = now
            }
        }
    }
}
