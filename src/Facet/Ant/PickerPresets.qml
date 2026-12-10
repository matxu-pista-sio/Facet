// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The presets column of antd's pickers (date-picker/style/index.js):
// presetsWidth (120px, at most presetsMaxWidth 200px) of items paddingXS
// from the edges, controlHeightSM high with paddingXS inline padding,
// borderRadiusSM, cellHoverBg on hover and marginXS apart, with a lineWidth
// colorSplit border towards the panel.
pragma ComponentBehavior: Bound
import QtQuick
import Facet.Ant

Item {
    id: root

    required property AntToken token
    // [{ label, value }]
    property var presets: []
    property bool mirrored

    signal picked(int index)
    // The preset under the pointer, -1 for none.
    signal hovered(int index)

    implicitWidth: Math.min(200, Math.max(120, column.widest + 4 * token.paddingXS + token.lineWidth))

    Column {
        id: column
        property real widest: 0

        x: root.mirrored ? root.token.lineWidth + root.token.paddingXS : root.token.paddingXS
        y: root.token.paddingXS
        width: root.width - 2 * root.token.paddingXS - root.token.lineWidth
        spacing: root.token.marginXS

        Repeater {
            model: root.presets

            Rectangle {
                id: item
                required property var modelData
                required property int index

                width: column.width
                height: root.token.controlHeightSM
                radius: root.token.borderRadiusSM
                color: area.containsMouse ? root.token.controlItemBgHover : "transparent"

                Behavior on color {
                    ColorAnimation { duration: root.token.motionDurationSlow }
                }

                Text {
                    x: root.token.paddingXS
                    width: parent.width - 2 * root.token.paddingXS
                    anchors.verticalCenter: parent.verticalCenter
                    text: String(item.modelData.label)
                    elide: Text.ElideRight
                    horizontalAlignment: Text.AlignLeft
                    font.pixelSize: root.token.fontSize
                    color: root.token.colorText
                    Component.onCompleted: column.widest = Math.max(column.widest, implicitWidth)
                }
                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.picked(item.index)
                    onContainsMouseChanged: root.hovered(containsMouse ? item.index : -1)
                }
            }
        }
    }

    Rectangle {
        x: root.mirrored ? 0 : root.width - width
        width: root.token.lineWidth
        height: root.height
        color: root.token.colorSplit
    }
}
