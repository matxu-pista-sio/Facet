// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// DoubleSpinBox (Qt 6.11+) drawn as a Blueprint NumericInput, exactly like
// SpinBox: a text input, a 2px gap and the stepper pair on the right.
//
//     DoubleSpinBox { from: 0; to: 1; stepSize: 0.05; decimals: 2; value: 0.25; editable: true }
//     DoubleSpinBox { Blueprint.intent: Blueprint.Warning; Blueprint.size: Blueprint.Large }
//
// Spec sections 5 and 40.
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.DoubleSpinBox {
    id: control

    readonly property int __height: Tokens.controlHeight(Blueprint.size)
    readonly property int __stepperWidth: Blueprint.size === Blueprint.Large ? 40 : 30
    readonly property int __gap: 2

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            contentItem.implicitWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    leftPadding: 8 + (mirrored ? __stepperWidth + __gap : 0)
    rightPadding: 8 + (mirrored ? 0 : __stepperWidth + __gap)
    topPadding: 0
    bottomPadding: 0

    font.pixelSize: Blueprint.size === Blueprint.Small ? Tokens.fontSizeSmall
                  : Blueprint.size === Blueprint.Large ? Tokens.fontSizeLarge : Tokens.fontSize

    validator: DoubleValidator {
        locale: control.locale.name
        bottom: Math.min(control.from, control.to)
        top: Math.max(control.from, control.to)
        decimals: control.decimals
    }

    contentItem: NumericInputText {
        dark: control.Blueprint.dark
        text: control.displayText
        font: control.font
        readOnly: !control.editable
        validator: control.validator
        inputMethodHints: control.inputMethodHints
    }

    up.indicator: InputStepper {
        x: control.mirrored ? 0 : control.width - width
        y: 0
        width: control.__stepperWidth
        height: control.height / 2 + 0.5
        iconName: "chevron-up"
        dark: control.Blueprint.dark
        upper: true
        pressed: control.up.pressed
        hovered: control.up.hovered
        enabled: control.enabled && (control.wrap || control.value < Math.max(control.from, control.to))
    }

    down.indicator: InputStepper {
        x: control.mirrored ? 0 : control.width - width
        y: control.height / 2 - 0.5
        width: control.__stepperWidth
        height: control.height / 2 + 0.5
        iconName: "chevron-down"
        dark: control.Blueprint.dark
        upper: false
        pressed: control.down.pressed
        hovered: control.down.hovered
        enabled: control.enabled && (control.wrap || control.value > Math.min(control.from, control.to))
    }

    background: NumericInputBackground {
        implicitWidth: 150
        implicitHeight: control.__height
        dark: control.Blueprint.dark
        intent: control.Blueprint.intent
        focused: control.activeFocus
        readOnly: !control.editable
        mirrored: control.mirrored
        stepperWidth: control.__stepperWidth
        gap: control.__gap
    }
}
