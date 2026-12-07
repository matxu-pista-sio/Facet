// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Tag: a small label for categories and statuses.
//
//     Tag { text: "Tag" }
//     Tag { text: "magenta"; color: "magenta" }                 // preset colors
//     Tag { text: "success"; color: "success"; icon.name: "CheckCircleOutlined" }
//     Tag { text: "#f50"; color: "#f50" }                       // any color
//     Tag { text: "Outlined"; variant: Ant.Outlined }
//     Tag { text: "Solid"; color: "blue"; variant: Ant.Solid }
//     Tag { text: "Closable"; closable: true; onClosed: console.log("closed") }
//
// color: a preset (magenta, red, volcano, orange, gold, lime, green, cyan,
// blue, geekblue, purple, pink, yellow), a status (success, processing,
// error, warning) or any color. variant: Ant.Filled (antd 6's default),
// Ant.Outlined or Ant.Solid; it is a property of Tag because the attached
// Ant.variant defaults to Outlined for inputs. A closed tag hides itself
// after emitting closed(); set `visible` again to bring it back.
import QtQuick
import QtQuick.Controls.impl
import QtQuick.Templates as T
import Facet.Ant

T.AbstractButton {
    id: control

    property string color
    property int variant: Ant.Filled
    property bool closable
    property string closeIcon: "CloseOutlined"

    readonly property AntToken __t: Ant.token
    readonly property DisplayColors __colors: DisplayColors { token: control.__t }
    readonly property var __c: __colors.tag(color, variant, !enabled)
    readonly property real __paddingInline: 8 - __t.lineWidth

    signal closed()

    implicitWidth: implicitContentWidth + leftPadding + rightPadding
    implicitHeight: implicitContentHeight + topPadding + bottomPadding

    leftPadding: __paddingInline + __t.lineWidth
    rightPadding: leftPadding
    topPadding: __t.lineWidth
    bottomPadding: __t.lineWidth
    spacing: __paddingInline
    focusPolicy: Qt.NoFocus
    hoverEnabled: closable

    font.pixelSize: __t.fontSizeSM
    icon.width: __t.fontSizeSM
    icon.height: __t.fontSizeSM
    icon.color: __c.text

    contentItem: Row {
        spacing: control.spacing

        Icon {
            visible: control.icon.name.length > 0 && AntIcons.contains(control.icon.name)
            anchors.verticalCenter: parent.verticalCenter
            name: control.icon.name
            size: control.icon.width
            color: control.icon.color
        }
        IconImage {
            visible: control.icon.source.toString().length > 0
            anchors.verticalCenter: parent.verticalCenter
            source: control.icon.source
            sourceSize.width: control.icon.width
            sourceSize.height: control.icon.height
            color: control.icon.color
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: control.text
            font: control.font
            color: control.__c.text
            lineHeightMode: Text.FixedHeight
            lineHeight: Math.round(control.__t.lineHeightSM * control.__t.fontSizeSM)
            verticalAlignment: Text.AlignVCenter
        }
        // fontSizeIcon - 2 * lineWidth = 10px, 3px after the text.
        Item {
            visible: control.closable
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: closeGlyph.implicitWidth - (control.spacing - control.__t.paddingXXS + control.__t.lineWidth)
            implicitHeight: closeGlyph.implicitHeight

            Icon {
                id: closeGlyph
                anchors.right: parent.right
                name: control.closeIcon
                size: control.__t.fontSizeIcon - 2 * control.__t.lineWidth
                color: !control.enabled ? control.__t.colorTextDisabled
                     : closeArea.containsMouse ? control.__t.colorTextHeading : control.__c.icon
            }
            MouseArea {
                id: closeArea
                anchors.fill: closeGlyph
                anchors.margins: -3
                enabled: control.enabled
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    control.closed()
                    control.visible = false
                }
            }
        }
    }

    background: Rectangle {
        radius: control.__t.borderRadiusSM
        color: control.__c.background
        border.width: control.__t.lineWidth
        border.color: control.__c.border

        Behavior on color {
            ColorAnimation { duration: control.__t.motionDurationMid }
        }
    }
}
