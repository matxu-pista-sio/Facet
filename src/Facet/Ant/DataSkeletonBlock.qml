// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// One placeholder block of a Skeleton. When active it carries antd's
// shimmer: linear-gradient(90deg, color 25%, colorGradientEnd 37%, color
// 63%) at background-size 400%, sliding from background-position 100% to
// 0% (skeleton/style/index.js). `phase` is that position as x / width,
// from -3 to 0; the visible part of the gradient is turned into five stops
// so the block keeps its own radius.
import QtQuick
import Facet.Ant

Rectangle {
    id: block

    required property AntToken token
    property bool active
    property real phase: -3

    readonly property color __from: token.colorFillContent   // gradientFromColor
    readonly property color __to: token.colorFill            // gradientToColor
    // Gradient stops in block coordinates: 4 * f + phase for f in 0.25, 0.37, 0.63.
    readonly property real __u1: 1 + phase
    readonly property real __u2: 1.48 + phase
    readonly property real __u3: 2.52 + phase

    function __mix(a: color, b: color, t: real): color {
        return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t,
                       a.b + (b.b - a.b) * t, a.a + (b.a - a.a) * t)
    }
    function __colorAt(u: real): color {
        if (u <= __u1 || u >= __u3)
            return __from
        if (u <= __u2)
            return __mix(__from, __to, (u - __u1) / (__u2 - __u1))
        return __mix(__to, __from, (u - __u2) / (__u3 - __u2))
    }
    function __clamp(u: real): real {
        return Math.max(0, Math.min(1, u))
    }

    color: __from
    gradient: active ? shimmer : null

    Gradient {
        id: shimmer
        orientation: Gradient.Horizontal
        GradientStop { position: 0; color: block.__colorAt(0) }
        GradientStop { position: block.__clamp(block.__u1); color: block.__colorAt(block.__clamp(block.__u1)) }
        GradientStop { position: block.__clamp(block.__u2); color: block.__colorAt(block.__clamp(block.__u2)) }
        GradientStop { position: block.__clamp(block.__u3); color: block.__colorAt(block.__clamp(block.__u3)) }
        GradientStop { position: 1; color: block.__colorAt(1) }
    }
}
