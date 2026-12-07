// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Badge.Ribbon: a ribbon label folded over the edge of its child.
//
//     BadgeRibbon {
//         text: "Hippies"
//         Card { width: 260; title: "Pushes open the window"; Label { text: "and raises the spyglass." } }
//     }
//     BadgeRibbon { text: "Pink"; color: "pink"; placement: "start"; Card { ... } }
//
// color: a preset name, a status or any color (colorPrimary by default).
// placement: "end" (right, default) or "start" (left). The ribbon sits 8px
// below the top and overhangs the edge by 8px, with a darker folded corner.
import QtQuick
import QtQuick.Shapes
import Facet.Ant

Item {
    id: root

    property string text
    property string color
    property string placement: "end"
    default property alias content: holder.data

    readonly property AntToken __t: Ant.token
    readonly property DisplayColors __colors: DisplayColors { token: root.__t }
    readonly property color __color: __colors.badgeColor(color, __t.colorPrimary)
    readonly property bool __start: placement === "start"
    readonly property real __offset: __t.marginXS

    implicitWidth: holder.childrenRect.width
    implicitHeight: holder.childrenRect.height

    Item {
        id: holder
        width: childrenRect.width
        height: childrenRect.height
    }

    Rectangle {
        id: ribbon
        z: 1
        y: root.__offset
        x: root.__start ? -root.__offset : holder.width - width + root.__offset
        width: label.implicitWidth + 2 * root.__t.paddingXS
        height: Math.round(root.__t.fontSize * root.__t.lineHeight)
        color: root.__color
        topLeftRadius: root.__t.borderRadiusSM
        topRightRadius: root.__t.borderRadiusSM
        bottomLeftRadius: root.__start ? 0 : root.__t.borderRadiusSM
        bottomRightRadius: root.__start ? root.__t.borderRadiusSM : 0

        Text {
            id: label
            anchors.centerIn: parent
            text: root.text
            color: root.__t.colorTextLightSolid
            font.pixelSize: root.__t.fontSize
        }
    }

    // The fold: an 8 x 6 triangle under the overhang at 75% brightness.
    Shape {
        z: 1
        x: root.__start ? -root.__offset : holder.width
        y: ribbon.y + ribbon.height
        width: root.__offset
        height: root.__offset * 0.75
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeWidth: -1
            fillColor: Qt.rgba(root.__color.r * 0.75, root.__color.g * 0.75, root.__color.b * 0.75, root.__color.a)
            startX: root.__start ? root.__offset : 0
            startY: 0
            PathLine { x: root.__start ? 0 : root.__offset; y: 0 }
            PathLine { x: root.__start ? root.__offset : 0; y: root.__offset * 0.75 }
            PathLine { x: root.__start ? root.__offset : 0; y: 0 }
        }
    }
}
