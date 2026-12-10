// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The checkerboard antd's color picker shows under translucent colors
// (color-block.js getTransBg): `cell`-sized squares of `color`
// (colorFillSecondary) on the top-right / bottom-left of every 2x2 tile,
// clipped to a rounded rectangle.
import QtQuick

Canvas {
    id: root

    property real radius: 0
    property real cell: 4
    property color color: "#0f000000"

    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onRadiusChanged: requestPaint()
    onCellChanged: requestPaint()
    onColorChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d")
        ctx.reset()
        if (width <= 0 || height <= 0 || cell <= 0)
            return
        ctx.save()
        ctx.beginPath()
        ctx.roundedRect(0, 0, width, height, radius, radius)
        ctx.clip()
        ctx.fillStyle = root.color
        const columns = Math.ceil(width / cell)
        const rows = Math.ceil(height / cell)
        for (let y = 0; y < rows; ++y) {
            for (let x = 0; x < columns; ++x) {
                if ((x + y) % 2 === 1)
                    ctx.fillRect(x * cell, y * cell, cell, cell)
            }
        }
        ctx.restore()
    }
}
