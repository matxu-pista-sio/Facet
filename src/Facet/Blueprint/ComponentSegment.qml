// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// One option of a SegmentedControl: a solid button when selected, a minimal
// button with muted text otherwise. Spec section 29.
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.AbstractButton {
    id: control

    property bool selected
    // The SegmentedControl's intent (intents don't propagate to children).
    property int intent: Blueprint.NoIntent

    readonly property bool __dark: Blueprint.dark
    readonly property int __intent: intent
    readonly property string __state: !enabled ? "disabled" : down ? "pressed" : hovered ? "hover" : "rest"
    readonly property var __colors: {
        const t = Tokens.of(__dark)
        if (selected) {
            if (__intent !== Blueprint.NoIntent)
                return Tokens.button(__dark, __intent, Blueprint.Solid, __state)
            return { background: __dark ? Colors.darkGray5 : Colors.white,
                     text: __state === "disabled" ? t.textDisabled : t.text,
                     icon: __state === "disabled" ? t.textDisabled : t.icon,
                     border: "transparent" }
        }
        const c = Tokens.button(__dark, __intent, Blueprint.Minimal, __state)
        if (__intent === Blueprint.NoIntent && __state !== "disabled")
            return { background: c.background, text: t.textMuted, icon: t.icon, border: c.border }
        return c
    }
    readonly property int __height: Tokens.controlHeight(Blueprint.size)
    readonly property bool __iconOnly: text.length === 0

    hoverEnabled: true
    implicitWidth: Math.max(__height, implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: __height
    topPadding: 0
    bottomPadding: 0
    leftPadding: __iconOnly ? (__height - Tokens.iconSize) / 2 : Blueprint.size === Blueprint.Large ? 16 : 8
    rightPadding: leftPadding
    spacing: 8
    font.pixelSize: Tokens.fontSizeFor(Blueprint.size)

    contentItem: ButtonContent {
        text: control.text
        font: control.font
        color: control.__colors.text
        iconName: control.icon.name
        iconColor: control.__colors.icon
        spacing: control.spacing
    }

    background: ButtonBackground {
        colors: control.__colors
        dark: control.__dark
        intent: control.__intent
        variant: control.selected ? Blueprint.Solid : Blueprint.Minimal
        state_: control.selected ? (control.enabled ? "rest" : "disabled") : control.__state
        focusVisible: control.visualFocus
    }
}
