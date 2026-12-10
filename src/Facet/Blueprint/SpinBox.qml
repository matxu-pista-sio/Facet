// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// SpinBox drawn as a Blueprint NumericInput: a text input, a 2px gap and a
// vertical pair of stepper buttons on the right (spec section 5).
//
//     SpinBox { from: 0; to: 100; value: 42; editable: true }
//     SpinBox { Blueprint.intent: Blueprint.Danger }
//
// DoubleSpinBox shares the look (NumericInputText, NumericInputBackground
// and InputStepper).
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.SpinBox {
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

    validator: IntValidator {
        locale: control.locale.name
        bottom: Math.min(control.from, control.to)
        top: Math.max(control.from, control.to)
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
