// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// DelayButton: a Blueprint button that has to be held for `delay` ms. While
// it is held, the button's pressed color fills it from the start edge; once
// full it is checked and keeps Blueprint's active (pressed) look. Blueprint
// has no hold-to-confirm button, so this maps the Button colors onto
// Qt's DelayButton.
//
//     DelayButton { text: "Hold to delete"; delay: 1500; Blueprint.intent: Blueprint.Danger; onActivated: remove() }
//     DelayButton { text: "Hold"; Blueprint.variant: Blueprint.Outlined }
//
// Spec section 40.
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.DelayButton {
    id: control

    readonly property int __intent: Blueprint.intent
    readonly property int __variant: Blueprint.variant
    // Holding shows the hover look; the fill carries the pressed color.
    readonly property string __state: !enabled ? "disabled" : checked ? "pressed" : (hovered || down) ? "hover" : "rest"
    readonly property var __colors: Tokens.button(Blueprint.dark, __intent, __variant, __state)
    readonly property color __fillColor: Tokens.button(Blueprint.dark, __intent, __variant, "pressed").background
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

    // Fill over `delay` while held, drain quickly when released early.
    transition: Transition {
        NumberAnimation {
            duration: control.delay * (control.pressed ? 1.0 - control.progress : 0.3 * control.progress)
        }
    }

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
        id: bg
        implicitWidth: control.__height
        implicitHeight: control.__height
        colors: control.__colors
        dark: control.Blueprint.dark
        intent: control.__intent
        variant: control.__variant
        state_: control.__state
        focusVisible: control.visualFocus

        // The progress fill, inside the 1px ring of solid and outlined buttons.
        Item {
            readonly property real inset: control.__variant === Blueprint.Minimal ? 0 : 1
            visible: control.enabled && control.progress > 0 && !control.checked
            x: control.mirrored ? parent.width - inset - width : inset
            y: inset
            width: (parent.width - 2 * inset) * control.progress
            height: parent.height - 2 * inset
            clip: true

            Rectangle {
                x: control.mirrored ? parent.width - width : 0
                width: bg.width - 2 * parent.inset
                height: parent.height
                radius: Math.max(0, bg.radius - parent.inset)
                color: control.__fillColor
            }
        }
    }
}
