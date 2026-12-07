// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Divider: a 1px colorSplit rule between sections or inline items.
//
//     Divider { Layout.fillWidth: true }
//     Divider { Layout.fillWidth: true; text: "Text" }
//     Divider { Layout.fillWidth: true; text: "Left Text"; titlePlacement: Qt.AlignLeft }
//     Divider { Layout.fillWidth: true; text: "Plain"; plain: true; dashed: true }
//     RowLayout { Label { text: "Text" } Divider { orientation: Qt.Vertical } Link { text: "Link" } }
//
// Like antd, the spacing is part of the divider: 24px above and below a plain
// horizontal rule, 16px around one with a title, 8px left and right of a
// vertical one (`spacing` overrides it). titlePlacement is Qt.AlignLeft,
// Qt.AlignHCenter (default) or Qt.AlignRight; the title sits 5% of the free
// width from that edge (`titleMargin` overrides it, in pixels).
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes
import Facet.Ant

Item {
    id: root

    property int orientation: Qt.Horizontal
    property string text
    property int titlePlacement: Qt.AlignHCenter
    // Pixels between the edge and the title for Left / Right placement; < 0 = 5%.
    property real titleMargin: -1
    property bool dashed
    // Plain titles use body text (14px, normal weight) instead of 16px / 500.
    property bool plain
    property real spacing: orientation === Qt.Vertical ? __t.marginXS
                         : text.length > 0 ? __t.margin : __t.marginLG
    property color color: __t.colorSplit

    readonly property AntToken __t: Ant.token
    readonly property bool __vertical: orientation === Qt.Vertical
    readonly property bool __hasText: !__vertical && text.length > 0
    readonly property real __textPadding: title.font.pixelSize

    implicitWidth: __vertical ? 2 * spacing + __t.lineWidth : (__hasText ? title.implicitWidth + 2 * __textPadding : 0)
    implicitHeight: __vertical ? Math.round(__t.fontSize * 0.9)
                               : 2 * spacing + (__hasText ? title.implicitHeight : __t.lineWidth)

    // Rails: before and after the title (or one full-width rail).
    readonly property real __free: Math.max(0, width - (__hasText ? title.implicitWidth + 2 * __textPadding : 0))
    readonly property real __startRail: {
        if (!__hasText)
            return width
        const margin = titleMargin >= 0 ? titleMargin : __free * 0.05
        if (titlePlacement & Qt.AlignLeft)
            return Math.min(__free, margin)
        if (titlePlacement & Qt.AlignRight)
            return Math.max(0, __free - margin)
        return __free / 2
    }

    Repeater {
        model: root.__vertical ? 1 : (root.__hasText ? 2 : 1)
        delegate: Shape {
            id: rail
            required property int index
            readonly property real railLength: root.__vertical ? root.height
                                             : !root.__hasText ? root.width
                                             : index === 0 ? root.__startRail : root.__free - root.__startRail
            x: root.__vertical ? root.spacing
             : index === 0 ? 0 : root.__startRail + title.implicitWidth + 2 * root.__textPadding
            y: root.__vertical ? 0
             : root.__hasText ? Math.floor(title.y + title.height / 2)
             : Math.round((root.height - root.__t.lineWidth) / 2)
            width: root.__vertical ? root.__t.lineWidth : railLength
            height: root.__vertical ? railLength : root.__t.lineWidth
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeColor: root.color
                strokeWidth: root.__t.lineWidth
                strokeStyle: root.dashed ? ShapePath.DashLine : ShapePath.SolidLine
                dashPattern: [3, 3]
                fillColor: "transparent"
                capStyle: ShapePath.FlatCap
                startX: root.__vertical ? root.__t.lineWidth / 2 : 0
                startY: root.__vertical ? 0 : root.__t.lineWidth / 2
                PathLine {
                    x: root.__vertical ? root.__t.lineWidth / 2 : rail.width
                    y: root.__vertical ? rail.height : root.__t.lineWidth / 2
                }
            }
        }
    }

    Text {
        id: title
        visible: root.__hasText
        x: root.__startRail + root.__textPadding
        y: root.spacing
        text: root.text
        color: root.plain ? root.__t.colorText : root.__t.colorTextHeading
        font.pixelSize: root.plain ? root.__t.fontSize : root.__t.fontSizeLG
        font.weight: root.plain ? Font.Normal : Font.Medium
        lineHeightMode: Text.FixedHeight
        lineHeight: Math.round(font.pixelSize * root.__t.lineHeight)
        verticalAlignment: Text.AlignVCenter
    }
}
