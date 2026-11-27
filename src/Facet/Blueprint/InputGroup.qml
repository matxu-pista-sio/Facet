// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint InputGroup: a TextField with an optional left icon and an
// optional element on the right, usually a minimal button.
//
//     InputGroup { leftIcon: "search"; placeholderText: "Search…" }
//     InputGroup {
//         leftIcon: "lock"
//         echoMode: TextInput.Password
//         rightElement: Button { icon.name: "eye-open" }
//     }
//
// Buttons in rightElement are minimal and sized to fit unless they set
// Blueprint.variant / Blueprint.size themselves.
import QtQuick
import Facet.Blueprint

TextField {
    id: control

    // Blueprint icon name shown at the left edge.
    property string leftIcon
    // Item shown at the right edge (a Button, Tag, Spinner, ...).
    property Item rightElement
    // Pill-shaped box (Blueprint's `round` prop).
    property bool round

    __radius: round ? height / 2 : Tokens.radius

    readonly property int __buttonHeight: Blueprint.size === Blueprint.Small ? 20
                                        : Blueprint.size === Blueprint.Large ? 30 : 24
    readonly property real __rightMargin: (__height - __buttonHeight) / 2

    leftPadding: leftIcon.length > 0 ? __height : round ? __height / 2 : 8
    rightPadding: rightElement && rightElement.visible
                  ? Math.max(__height, rightElement.width + 2 * __rightMargin) : 8

    onRightElementChanged: {
        if (rightElement)
            rightElement.parent = rightSlot
    }

    Icon {
        visible: control.leftIcon.length > 0
        name: control.leftIcon
        x: (control.__height - Tokens.iconSize) / 2
        y: (control.height - height) / 2
        color: control.enabled ? control.__t.icon : control.__t.textDisabled
    }

    Item {
        id: rightSlot
        // Children inherit these through the Blueprint attached property.
        Blueprint.variant: Blueprint.Minimal
        Blueprint.size: control.Blueprint.size === Blueprint.Large ? Blueprint.Medium : Blueprint.Small
        x: control.width - width - control.__rightMargin
        y: (control.height - height) / 2
        width: control.rightElement ? control.rightElement.width : 0
        height: control.rightElement ? control.rightElement.height : 0
    }
}
