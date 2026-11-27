// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// One stepper button of a NumericInput (SpinBox): a solid default button with
// only its outer corners rounded and a 16px chevron.
import QtQuick
import Facet.Blueprint

Item {
    id: root

    property string iconName
    property bool dark
    property bool upper
    property bool pressed
    property bool hovered

    readonly property string __state: !enabled ? "disabled" : pressed ? "pressed" : hovered ? "hover" : "rest"
    readonly property var __colors: Tokens.button(dark, Blueprint.NoIntent, Blueprint.Solid, __state)

    ButtonBackground {
        anchors.fill: parent
        colors: root.__colors
        dark: root.dark
        state_: root.__state
        topLeftRadius: root.upper ? Tokens.radius : 0
        topRightRadius: root.upper ? Tokens.radius : 0
        bottomLeftRadius: root.upper ? 0 : Tokens.radius
        bottomRightRadius: root.upper ? 0 : Tokens.radius
    }

    Icon {
        anchors.centerIn: parent
        name: root.iconName
        color: root.__colors.icon
    }
}
