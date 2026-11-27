// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// List rows in the Blueprint menu-item look: 30px high, radius 4, gray hover
// and pressed tints, and `highlighted` as Blueprint's active (selected) row.
// Blueprint.intent colors the text and icon.
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.ItemDelegate {
    id: control

    readonly property ThemeTokens __t: Tokens.of(Blueprint.dark)
    readonly property int __intent: Blueprint.intent
    readonly property bool __hasIntent: __intent !== Blueprint.NoIntent
    readonly property color __textColor: !enabled ? __t.textDisabled
        : highlighted ? __t.link
        : __hasIntent ? Tokens.intentTextColor(__intent, Blueprint.dark)
        : __t.text

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding,
                             implicitIndicatorHeight + topPadding + bottomPadding)

    topPadding: Blueprint.size === Blueprint.Small ? 2 : Blueprint.size === Blueprint.Large ? 9 : 4
    bottomPadding: topPadding
    leftPadding: 8
    rightPadding: 8
    spacing: 8
    font.pixelSize: Tokens.fontSizeFor(Blueprint.size)
    icon.width: Tokens.iconSize
    icon.height: Tokens.iconSize
    icon.color: !enabled ? __t.textDisabled
              : (highlighted || __hasIntent || hovered) ? __textColor : __t.icon

    contentItem: ButtonContent {
        text: control.text
        font: control.font
        color: control.__textColor
        iconName: control.icon.name
        iconSource: control.icon.source
        iconColor: control.icon.color
        iconSize: control.icon.width
        rightIconName: control.Blueprint.rightIcon
        display: control.display
        spacing: control.spacing
        alignment: control.display === T.AbstractButton.IconOnly || control.display === T.AbstractButton.TextUnderIcon
                   ? Qt.AlignHCenter : Qt.AlignLeft
    }

    background: Rectangle {
        implicitWidth: 100
        implicitHeight: Tokens.controlHeight(control.Blueprint.size)
        radius: Tokens.radius
        color: {
            if (!control.enabled)
                return "transparent"
            const d = control.Blueprint.dark
            const tint = control.highlighted ? Colors.blue3
                       : control.__hasIntent ? Tokens.intentColor(control.__intent) : Colors.gray3
            if (control.down)
                return Tokens.alpha(tint, control.highlighted || control.__hasIntent ? (d ? 0.3 : 0.2) : 0.3)
            if (control.highlighted)
                return Tokens.alpha(tint, d ? 0.2 : 0.1)
            if (control.hovered)
                return Tokens.alpha(tint, control.__hasIntent ? (d ? 0.2 : 0.1) : 0.15)
            return "transparent"
        }

        FocusRing {
            visible: control.visualFocus
            offset: -2
            targetRadius: 2
            border.color: control.__t.focus
        }
    }
}
