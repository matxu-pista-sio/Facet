// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The preset groups of antd's color picker (color-picker/style/presets.js):
// a ghost Collapse whose headers are a 12px RightOutlined in
// colorTextQuaternary (turned 90deg when open) and a fontSizeSM label 28px
// in, groups 4px apart, and 24px swatches 6px apart under an 8px padding. A
// hovered swatch gets a 1px colorFill ring 2px out; the current one a check
// mark, white or #000/45% on bright colors. An empty group reads "Empty".
pragma ComponentBehavior: Bound
import QtQuick
import Facet.Ant

Column {
    id: root

    required property AntToken token
    required property ColorModel colorModel
    // [{ label, colors: [colors or color strings], defaultOpen }]
    property var presets: []
    property bool mirrored

    signal picked(color value)

    spacing: token.marginXXS

    Repeater {
        model: root.presets

        delegate: Column {
            id: group

            required property var modelData

            property bool expanded: modelData.defaultOpen !== false
            readonly property var colors: modelData.colors || []

            width: root.width

            // Header: the arrow and the label.
            Item {
                width: parent.width
                height: root.token.fontHeightSM

                Icon {
                    x: root.mirrored ? parent.width - width : 0
                    anchors.verticalCenter: parent.verticalCenter
                    name: "RightOutlined"
                    size: root.token.fontSizeIcon
                    color: root.token.colorTextQuaternary
                    rotation: group.expanded ? (root.mirrored ? -90 : 90) : (root.mirrored ? 180 : 0)

                    Behavior on rotation {
                        NumberAnimation { duration: root.token.motionDurationMid }
                    }
                }
                Text {
                    x: root.mirrored ? 0 : 28
                    width: parent.width - 28
                    height: parent.height
                    verticalAlignment: Text.AlignVCenter
                    horizontalAlignment: root.mirrored ? Text.AlignRight : Text.AlignLeft
                    text: group.modelData.label || ""
                    elide: Text.ElideRight
                    font.pixelSize: root.token.fontSizeSM
                    color: root.token.colorText
                }
                TapHandler {
                    cursorShape: Qt.PointingHandCursor
                    onTapped: group.expanded = !group.expanded
                }
            }

            // Body: the swatches (or "Empty") under a paddingXS padding.
            Item {
                width: parent.width
                height: group.expanded ? swatches.implicitHeight + 2 * root.token.paddingXS : 0
                opacity: group.expanded ? 1 : 0
                clip: true

                Behavior on height {
                    NumberAnimation { duration: root.token.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: root.token.motionEaseInOut }
                }
                Behavior on opacity {
                    NumberAnimation { duration: root.token.motionDurationMid }
                }

                Flow {
                    id: swatches
                    y: root.token.paddingXS
                    width: parent.width
                    spacing: root.token.marginXXS * 1.5
                    layoutDirection: root.mirrored ? Qt.RightToLeft : Qt.LeftToRight

                    Text {
                        visible: group.colors.length === 0
                        text: qsTr("Empty")
                        font.pixelSize: root.token.fontSizeSM
                        color: root.token.colorTextQuaternary
                    }

                    Repeater {
                        model: group.colors

                        delegate: Item {
                            id: preset

                            required property var modelData

                            objectName: "preset:" + String(modelData).toLowerCase()
                            readonly property color value: Qt.color(modelData)
                            readonly property bool checked: root.colorModel.hasValue
                                && root.colorModel.color.toString() === preset.value.toString()

                            width: root.token.controlHeightSM
                            height: root.token.controlHeightSM

                            Accessible.role: Accessible.Button
                            Accessible.name: String(modelData)

                            // ::before, the hover ring.
                            Rectangle {
                                anchors.fill: parent
                                anchors.margins: -2 * root.token.lineWidth
                                radius: root.token.borderRadius
                                color: "transparent"
                                border.width: root.token.lineWidth
                                border.color: hover.hovered ? root.token.colorFill : "transparent"

                                Behavior on border.color {
                                    ColorAnimation { duration: root.token.motionDurationMid }
                                }
                            }
                            ColorSwatch {
                                anchors.fill: parent
                                token: root.token
                                color: preset.value
                            }
                            // ::after, the check mark: the bottom-right L of a
                            // (size/13*5) x (size/13*8) box, rotated 45deg.
                            Item {
                                id: tick

                                property real progress: preset.checked ? 1 : 0
                                readonly property real w: preset.width / 13 * 5
                                readonly property real h: preset.width / 13 * 8
                                readonly property color stroke: root.colorModel.isBright(preset.value, root.token.colorBgElevated)
                                                                ? Qt.rgba(0, 0, 0, 0.45) : root.token.colorWhite

                                x: preset.width * 0.215
                                y: preset.height / 2
                                width: w
                                height: h
                                visible: progress > 0
                                opacity: progress
                                transform: [
                                    Translate { x: -tick.w / 2; y: -tick.h / 2 },
                                    Scale { origin.x: tick.w / 2; origin.y: tick.h / 2; xScale: tick.progress; yScale: tick.progress },
                                    Rotation { origin.x: tick.w / 2; origin.y: tick.h / 2; angle: 45 }
                                ]

                                Rectangle {
                                    x: tick.w - root.token.lineWidthBold
                                    width: root.token.lineWidthBold
                                    height: tick.h
                                    color: tick.stroke
                                    antialiasing: true
                                }
                                Rectangle {
                                    y: tick.h - root.token.lineWidthBold
                                    width: tick.w
                                    height: root.token.lineWidthBold
                                    color: tick.stroke
                                    antialiasing: true
                                }

                                Behavior on progress {
                                    NumberAnimation {
                                        duration: root.token.motionDurationMid
                                        easing.type: Easing.Bezier
                                        easing.bezierCurve: preset.checked ? root.token.motionEaseOutBack : root.token.motionEaseInBack
                                    }
                                }
                            }

                            HoverHandler {
                                id: hover
                                cursorShape: Qt.PointingHandCursor
                            }
                            TapHandler {
                                onTapped: root.picked(preset.value)
                            }
                        }
                    }
                }
            }
        }
    }
}
