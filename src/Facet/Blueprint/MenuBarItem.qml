// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// A menu bar entry drawn as a minimal Blueprint button; the open menu's
// entry uses the pressed (active) look.
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.MenuBarItem {
    id: control

    readonly property string __state: !enabled ? "disabled"
        : (down || (menu !== null && menu.visible)) ? "pressed"
        : (highlighted || hovered) ? "hover" : "rest"
    readonly property var __colors: Tokens.button(Blueprint.dark, Blueprint.intent, Blueprint.Minimal, __state)

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    topPadding: 4
    bottomPadding: 4
    leftPadding: 8
    rightPadding: 8
    spacing: 8
    font.pixelSize: Tokens.fontSize
    icon.width: Tokens.iconSize
    icon.height: Tokens.iconSize
    icon.color: __colors.icon

    contentItem: ButtonContent {
        text: control.text
        font: control.font
        color: control.__colors.text
        iconName: control.icon.name
        iconSource: control.icon.source
        iconColor: control.icon.color
        iconSize: control.icon.width
        display: control.display
        spacing: control.spacing
    }

    background: Rectangle {
        implicitWidth: 30
        implicitHeight: 30
        radius: Tokens.radius
        color: control.__colors.background

        FocusRing {
            visible: control.visualFocus
            targetRadius: Tokens.radius
            border.color: Tokens.of(control.Blueprint.dark).focus
        }
    }
}
