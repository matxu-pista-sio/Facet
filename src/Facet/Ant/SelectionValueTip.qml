// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The value tooltip antd shows above a slider handle: an antd Tooltip
// (colorBgSpotlight, colorTextLightSolid, borderRadius, min 32 x 32,
// padding 5 x 8, boxShadowSecondary) with its arrow pointing at the anchor.
// Position it so that (x + width / 2, y + height) is the arrow's tip.
import QtQuick
import QtQuick.Shapes
import Facet.Ant

Item {
    id: root

    required property AntToken token
    property string text
    property bool shown

    readonly property real arrowHeight: token.sizePopupArrow / 2 - 2

    implicitWidth: bubble.width
    implicitHeight: bubble.height + arrowHeight
    opacity: shown ? 1 : 0
    visible: opacity > 0
    scale: shown ? 1 : 0.8
    transformOrigin: Item.Bottom

    Behavior on opacity { NumberAnimation { duration: root.token.motionDurationFast } }
    Behavior on scale { NumberAnimation { duration: root.token.motionDurationFast; easing.type: Easing.Bezier; easing.bezierCurve: root.token.motionEaseOutCirc } }

    BoxShadow {
        anchors.fill: bubble
        layers: root.token.boxShadowSecondary
        radius: bubble.radius
    }
    Rectangle {
        id: bubble
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.max(root.token.controlHeight, label.implicitWidth + 2 * root.token.paddingXS)
        height: Math.max(root.token.controlHeight, label.implicitHeight + 10)
        radius: root.token.borderRadius
        color: root.token.colorBgSpotlight

        Text {
            id: label
            anchors.centerIn: parent
            text: root.text
            color: root.token.colorTextLightSolid
            font.pixelSize: root.token.fontSize
        }
    }
    // Arrow: a triangle with a softly rounded tip under the bubble.
    Shape {
        anchors.horizontalCenter: parent.horizontalCenter
        y: bubble.height - 0.5
        width: root.arrowHeight * 2
        height: root.arrowHeight
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: -1
            fillColor: root.token.colorBgSpotlight
            startX: 0; startY: 0
            PathLine { x: root.arrowHeight * 2; y: 0 }
            PathLine { x: root.arrowHeight + 1.5; y: root.arrowHeight - 1.5 }
            PathQuad { x: root.arrowHeight - 1.5; y: root.arrowHeight - 1.5; controlX: root.arrowHeight; controlY: root.arrowHeight }
            PathLine { x: 0; y: 0 }
        }
    }
}
