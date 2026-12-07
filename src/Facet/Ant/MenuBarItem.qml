// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// A MenuBar entry drawn like an antd text button: colorFillTertiary on
// hover, colorFillSecondary while its menu is open, colorFill when pressed.
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.MenuBarItem {
    id: control

    readonly property AntToken __t: Ant.token

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    topPadding: 0
    bottomPadding: 0
    leftPadding: __t.controlPaddingHorizontal
    rightPadding: __t.controlPaddingHorizontal
    spacing: __t.marginXS
    font.pixelSize: __t.fontSize
    icon.width: __t.fontSize
    icon.height: __t.fontSize
    icon.color: enabled ? __t.colorText : __t.colorTextDisabled

    contentItem: ButtonContent {
        text: control.text
        font: control.font
        color: control.icon.color
        iconName: control.icon.name
        iconSource: control.icon.source
        iconSize: control.icon.width
        display: control.display
        spacing: control.spacing
        mirrored: control.mirrored
    }

    background: Rectangle {
        implicitHeight: control.__t.controlHeight
        radius: control.__t.borderRadius
        color: !control.enabled ? "transparent"
             : control.down ? control.__t.colorFill
             : control.highlighted ? control.__t.colorFillSecondary
             : control.hovered ? control.__t.colorFillTertiary : "transparent"
        Behavior on color {
            ColorAnimation { duration: control.__t.motionDurationMid }
        }
    }
}
