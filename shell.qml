import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    PanelWindow {
        id: rootWindow

        WlrLayershell.layer: WlrLayer.Bottom
        WlrLayershell.namespace: "weatherglow-suite"
        exclusionMode: ExclusionMode.Ignore

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        color: "transparent"

        // Only the widget captures clicks; empty desktop clicks pass through to Niri/Monolith
        mask: Region {
            item: card
        }

        property bool hasPositioned: false
        property bool hasLoadedPos: false
        property real savedX: -1
        property real savedY: 64

        function applyInitialPosition() {
            if (hasPositioned || rootWindow.width <= 0 || rootWindow.height <= 0 || !hasLoadedPos)
                return

            const maxX = Math.max(0, rootWindow.width - card.width)
            const maxY = Math.max(0, rootWindow.height - card.height)

            if (savedX >= 0 && savedY >= 0) {
                card.x = Math.min(Math.max(0, savedX), maxX)
                card.y = Math.min(Math.max(0, savedY), maxY)
            } else {
                // Default: top-right, safely below top bar
                card.x = Math.max(0, rootWindow.width - card.width - 24)
                card.y = 64
            }
            hasPositioned = true
        }

        onWidthChanged: applyInitialPosition()
        onHeightChanged: applyInitialPosition()

        Process {
            id: loadPosProc
            command: ["sh", "-c", "cat ~/.cache/weatherglow-suite-pos.json 2>/dev/null || echo '{}'"]
            running: true
            stdout: StdioCollector {
                onStreamFinished: {
                    try {
                        const pos = JSON.parse(this.text)
                        if (typeof pos.x === "number" && typeof pos.y === "number") {
                            rootWindow.savedX = pos.x
                            rootWindow.savedY = pos.y
                        }
                    } catch (e) {
                        // Fall back to default top-right position
                    }
                    rootWindow.hasLoadedPos = true
                    rootWindow.applyInitialPosition()
                }
            }
        }

        Process {
            id: savePosProc
        }

        UnifiedCard {
            id: card
            visible: rootWindow.hasPositioned

            DragHandler {
                id: dragHandler
                target: card
                cursorShape: Qt.ClosedHandCursor
                onActiveChanged: {
                    if (!active) {
                        const maxX = Math.max(0, rootWindow.width - card.width)
                        const maxY = Math.max(0, rootWindow.height - card.height)
                        card.x = Math.min(Math.max(0, Math.round(card.x)), maxX)
                        card.y = Math.min(Math.max(0, Math.round(card.y)), maxY)

                        savePosProc.command = [
                            "sh", "-c",
                            `mkdir -p ~/.cache && printf '{"x":%d,"y":%d}\n' ${card.x} ${card.y} > ~/.cache/weatherglow-suite-pos.json`
                        ]
                        savePosProc.running = true
                    }
                }
            }
        }
    }
}
