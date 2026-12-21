import QtQuick

Canvas {
    id: canvas
    property var values: []           // Array of numbers
    property real maxValue: 100       // Y-axis ceiling
    property color strokeColor: "#c084fc"
    property real lineWidth: 1.8

    onValuesChanged: requestPaint()
    onStrokeColorChanged: requestPaint()
    onMaxValueChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d")
        ctx.reset()

        if (!values || values.length < 2 || width <= 0 || height <= 0)
            return

        const padTop = 3
        const padBottom = 2
        const usableH = Math.max(1, height - padTop - padBottom)
        const stepX = width / (values.length - 1)
        const safeMax = maxValue > 0 ? maxValue : 1

        // Compute line path
        ctx.beginPath()
        for (let i = 0; i < values.length; i++) {
            const v = Math.min(Math.max(0, values[i]), safeMax)
            const x = i * stepX
            const y = padTop + usableH - (v / safeMax) * usableH
            if (i === 0) ctx.moveTo(x, y)
            else ctx.lineTo(x, y)
        }

        // Stroke the graph line
        ctx.strokeStyle = strokeColor.toString()
        ctx.lineWidth = lineWidth
        ctx.lineJoin = "round"
        ctx.lineCap = "round"
        ctx.stroke()

        // Fill translucent gradient underneath
        ctx.lineTo((values.length - 1) * stepX, height)
        ctx.lineTo(0, height)
        ctx.closePath()

        const grad = ctx.createLinearGradient(0, padTop, 0, height)
        grad.addColorStop(0, Qt.rgba(strokeColor.r, strokeColor.g, strokeColor.b, 0.35).toString())
        grad.addColorStop(1, Qt.rgba(strokeColor.r, strokeColor.g, strokeColor.b, 0.02).toString())
        ctx.fillStyle = grad
        ctx.fill()
    }
}
