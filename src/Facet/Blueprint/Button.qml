// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint Button.
//
//     Button { text: "Save"; Blueprint.intent: Blueprint.Primary }
//     Button { icon.name: "cog"; Blueprint.variant: Blueprint.Minimal }
//     Button { text: "Options"; Blueprint.rightIcon: "caret-down" }
//     Button { text: "Saving"; Blueprint.loading: true }
//
// Qt idioms map onto Blueprint: `flat` is the minimal variant, `highlighted`
// is the primary intent, and `checked` uses Blueprint's active look.
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.Button {
    id: control

    readonly property int __intent: Blueprint.intent !== Blueprint.NoIntent ? Blueprint.intent
                                  : highlighted ? Blueprint.Primary : Blueprint.NoIntent
    readonly property int __variant: flat && Blueprint.variant === Blueprint.Solid ? Blueprint.Minimal : Blueprint.variant
    readonly property string __state: !enabled ? "disabled" : (down || checked) ? "pressed" : hovered ? "hover" : "rest"
    readonly property var __colors: Tokens.button(Blueprint.dark, __intent, __variant, __state)
    readonly property bool __iconOnly: display === T.AbstractButton.IconOnly || text.length === 0
    readonly property int __height: Tokens.controlHeight(Blueprint.size)
    readonly property int __border: __variant === Blueprint.Outlined ? 1 : 0

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    topPadding: (Blueprint.size === Blueprint.Small ? 0 : 4) + __border
    bottomPadding: topPadding
    leftPadding: (__iconOnly ? (__height - icon.width) / 2 : Blueprint.size === Blueprint.Large ? 16 : 8) + __border
    rightPadding: leftPadding
    spacing: 8

    font.pixelSize: Tokens.fontSizeFor(Blueprint.size)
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
        rightIconName: control.Blueprint.rightIcon
        display: control.display
        spacing: control.spacing
        alignment: control.Blueprint.alignText
        loading: control.Blueprint.loading
        tintSpinner: control.__intent !== Blueprint.NoIntent && control.__variant === Blueprint.Solid
    }

    background: ButtonBackground {
        implicitWidth: control.__height
        implicitHeight: control.__height
        colors: control.__colors
        dark: control.Blueprint.dark
        intent: control.__intent
        variant: control.__variant
        state_: control.__state
        focusVisible: control.visualFocus
    }
}
