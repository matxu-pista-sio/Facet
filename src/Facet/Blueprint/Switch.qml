// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint Switch.
//
//     Switch { text: "Notifications"; checked: true }
//     Switch { text: "Large"; Blueprint.size: Blueprint.Large }
//
// The checked track follows Blueprint.intent (primary when unset).
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.Switch {
    id: control

    readonly property bool __large: Blueprint.size === Blueprint.Large

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding,
                             implicitIndicatorHeight + topPadding + bottomPadding)

    padding: 0
    spacing: 8
    font.pixelSize: Tokens.fontSizeFor(Blueprint.size)

    indicator: SwitchIndicator {
        x: control.text ? (control.mirrored ? control.width - width - control.rightPadding : control.leftPadding)
                        : control.leftPadding + (control.availableWidth - width) / 2
        y: control.topPadding + (control.availableHeight - height) / 2
        large: control.__large
        checked: control.checked
        mirrored: control.mirrored
        dark: control.Blueprint.dark
        intent: control.Blueprint.intent
        hovered: control.hovered
        pressed: control.down
        disabled: !control.enabled
        focusVisible: control.visualFocus
    }

    contentItem: Text {
        leftPadding: control.indicator && !control.mirrored ? control.indicator.width + control.spacing : 0
        rightPadding: control.indicator && control.mirrored ? control.indicator.width + control.spacing : 0
        text: control.text
        font: control.font
        color: control.enabled ? Tokens.of(control.Blueprint.dark).text : Tokens.of(control.Blueprint.dark).textDisabled
        elide: Text.ElideRight
        verticalAlignment: Text.AlignVCenter
        lineHeightMode: Text.FixedHeight
        lineHeight: control.__large ? 21 : 18
    }
}
