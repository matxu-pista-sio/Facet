// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The round handle of antd's color palette (16px) and color sliders (12px):
// a lineWidthBold ring of colorBgElevated around the color, with an
// `inset 0 0 1px colorTextQuaternary` edge and a `0 0 0 1px` outer line of
// colorFillSecondary (colorPrimaryActive while focused). Its center is the
// item's center.
import QtQuick
import Facet.Ant

Item {
    id: root

    required property AntToken token
    property color color: "transparent"
    property real size: 16
    property bool focused

    width: size + 2 * token.lineWidth
    height: size + 2 * token.lineWidth

    // 0 0 0 1px colorFillSecondary
    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: "transparent"
        border.width: root.token.lineWidth
        border.color: root.focused ? root.token.colorPrimaryActive : root.token.colorFillSecondary
    }
    // The color inside a lineWidthBold ring of colorBgElevated.
    Rectangle {
        anchors.centerIn: parent
        width: root.size
        height: root.size
        radius: width / 2
        color: root.color
        border.width: root.token.lineWidthBold
        border.color: root.token.colorBgElevated
    }
    Rectangle {
        anchors.centerIn: parent
        width: root.size - 2 * root.token.lineWidthBold
        height: width
        radius: width / 2
        color: "transparent"
        border.width: root.token.lineWidth
        border.color: Qt.rgba(root.token.colorTextQuaternary.r, root.token.colorTextQuaternary.g,
                              root.token.colorTextQuaternary.b, root.token.colorTextQuaternary.a * 0.35)
    }
}
