// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint Tab (spec section 11): no padding, the selected or hovered tab
// is blue, a 16px icon 8px before the text. Tabs keep their natural width
// (TabBar would otherwise stretch them to fill the bar).
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.TabButton {
    id: control

    readonly property ThemeTokens __t: Tokens.of(Blueprint.dark)
    readonly property color __color: !enabled ? __t.textDisabled
        : (checked || hovered) ? __t.link : __t.text

    // An explicit width tells TabBar not to stretch the tab.
    width: implicitWidth

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    padding: 0
    spacing: 8
    font.pixelSize: Tokens.fontSizeFor(Blueprint.size)
    icon.width: Tokens.iconSize
    icon.height: Tokens.iconSize
    icon.color: !enabled ? __t.textDisabled : (checked || hovered) ? __t.link : __t.icon

    contentItem: ButtonContent {
        text: control.text
        font: control.font
        color: control.__color
        iconName: control.icon.name
        iconSource: control.icon.source
        iconColor: control.icon.color
        iconSize: control.icon.width
        rightIconName: control.Blueprint.rightIcon
        display: control.display
        spacing: control.spacing
    }

    background: Item {
        implicitHeight: Tokens.controlHeight(control.Blueprint.size)

        FocusRing {
            visible: control.visualFocus
            targetRadius: Tokens.radius
            border.color: control.__t.focus
        }
    }
}
