// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// ToolBar: a light antd Layout header (layout/style). antd's default
// Layout.Header is dark (#001529); apps usually restyle it with
// `background: colorBgContainer`, and that light header is what Facet draws:
// colorBgContainer, headerHeight = controlHeight * 2 (64px), 24px side
// padding, and a 1px colorSplit line on the side facing the content (bottom
// for a header, top for a footer). Fill it with ToolButtons (text buttons)
// and ToolSeparators.
//
//     header: ToolBar {
//         RowLayout {
//             anchors.fill: parent
//             ToolButton { icon.name: "MenuOutlined" }
//             Label { text: "Dashboard"; Layout.fillWidth: true }
//             ToolButton { icon.name: "BellOutlined" }
//         }
//     }
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.ToolBar {
    id: control

    readonly property AntToken __t: Ant.token

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            contentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             contentHeight + topPadding + bottomPadding)

    leftPadding: __t.paddingLG
    rightPadding: __t.paddingLG
    topPadding: 0
    bottomPadding: 0
    font.pixelSize: __t.fontSize

    background: Rectangle {
        implicitHeight: control.__t.controlHeight * 2
        color: control.__t.colorBgContainer

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            y: control.position === T.ToolBar.Footer ? 0 : parent.height - height
            height: control.__t.lineWidth
            color: control.__t.colorSplit
        }
    }
}
