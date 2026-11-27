// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The minimal buttons inside a Toast (action and close). On an intent toast
// they keep the toast's text color and darken to the intent's hover and
// pressed fills (spec section 21).
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.Button {
    id: control

    property int toastIntent: Blueprint.NoIntent
    property color toastText
    property color toastIcon

    readonly property bool __tinted: toastIntent !== Blueprint.NoIntent
    readonly property string __state: !enabled ? "disabled" : down ? "pressed" : hovered ? "hover" : "rest"
    readonly property var __neutral: Tokens.button(Blueprint.dark, Blueprint.NoIntent, Blueprint.Minimal, __state)
    readonly property bool __iconOnly: text.length === 0

    implicitWidth: Math.max(implicitBackgroundWidth, implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight, implicitContentHeight + topPadding + bottomPadding)
    padding: 4
    leftPadding: __iconOnly ? 7 : 8
    rightPadding: leftPadding
    font.pixelSize: Tokens.fontSize
    icon.width: Tokens.iconSize
    icon.height: Tokens.iconSize

    contentItem: ButtonContent {
        text: control.text
        font: control.font
        color: control.__tinted ? control.toastText : control.__neutral.text
        iconName: control.icon.name
        iconColor: control.__tinted ? control.toastIcon : control.__neutral.icon
        iconSize: control.icon.width
        display: control.display
    }

    background: Rectangle {
        implicitWidth: 30
        implicitHeight: 30
        radius: Tokens.radius
        color: {
            if (!control.__tinted)
                return control.__neutral.background
            if (control.toastIntent === Blueprint.Warning)
                return control.__state === "pressed" ? "#b27534" : control.__state === "hover" ? "#e39d4e" : "transparent"
            return control.__state === "pressed" ? Tokens.intentPressedColor(control.toastIntent)
                 : control.__state === "hover" ? Tokens.intentHoverColor(control.toastIntent) : "transparent"
        }

        FocusRing {
            visible: control.visualFocus
            targetRadius: Tokens.radius
            border.color: Tokens.of(control.Blueprint.dark).focus
        }
    }
}
