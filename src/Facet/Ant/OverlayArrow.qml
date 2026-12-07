// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// antd's rounded popup arrow (style/roundedArrow.js): a triangle with a
// borderRadiusXS tip and borderRadiusOuter flares, sizePopupArrow wide and
// half as tall. `edge` is the side of the surface it sits on (Qt.TopEdge
// points up, Qt.BottomEdge down, ...). Position it so its base touches the
// surface: for Qt.TopEdge, y = -height.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import QtQuick.Shapes

Item {
    id: root

    property color color
    property int edge: Qt.TopEdge
    property real arrowSize: 16
    property real outerRadius: 4
    property real tipRadius: 2
    // One layer of the popup's drop shadow ({ x, y, blur, color }), so the
    // arrow is outlined like antd's `filter: drop-shadow(...)`; null for none.
    property var shadow: null

    readonly property color __shadowColor: shadow ? shadow.color : "transparent"

    layer.enabled: shadow !== null
    layer.effect: MultiEffect {
        shadowEnabled: true
        // Opaque color plus shadowOpacity: a translucent shadowColor is not
        // premultiplied by MultiEffect and turns into a bright halo.
        shadowColor: Qt.rgba(root.__shadowColor.r, root.__shadowColor.g, root.__shadowColor.b, 1)
        shadowOpacity: root.__shadowColor.a
        shadowHorizontalOffset: root.shadow ? root.shadow.x : 0
        shadowVerticalOffset: root.shadow ? root.shadow.y : 0
        blurMax: 32
        shadowBlur: root.shadow ? Math.min(1, root.shadow.blur / 32) : 0
    }

    readonly property bool vertical: edge === Qt.TopEdge || edge === Qt.BottomEdge
    // The arrow's own box, before rotation: arrowSize wide, arrowSize / 2 tall.
    readonly property real __w: arrowSize
    readonly property real __h: arrowSize / 2
    // Path points from getArrowToken(), for an arrow pointing up.
    readonly property string __path: {
        const u = arrowSize / 2, r1 = outerRadius, r2 = tipRadius, s = Math.SQRT2
        const bx = r1 / s, by = u - r1 * (1 - 1 / s)
        const cx = u - r2 / s, cy = r1 * (s - 1) + r2 / s
        const dx = 2 * u - cx, ex = 2 * u - bx
        return `M 0 ${u} A ${r1} ${r1} 0 0 0 ${bx} ${by} L ${cx} ${cy} `
             + `A ${r2} ${r2} 0 0 1 ${dx} ${cy} L ${ex} ${by} A ${r1} ${r1} 0 0 0 ${2 * u} ${u} Z`
    }

    implicitWidth: vertical ? __w : __h
    implicitHeight: vertical ? __h : __w

    Shape {
        width: root.__w
        height: root.__h
        anchors.centerIn: parent
        rotation: root.edge === Qt.BottomEdge ? 180 : root.edge === Qt.LeftEdge ? -90
                : root.edge === Qt.RightEdge ? 90 : 0
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: root.color
            strokeColor: "transparent"
            strokeWidth: 0
            PathSvg { path: root.__path }
        }
    }
}
