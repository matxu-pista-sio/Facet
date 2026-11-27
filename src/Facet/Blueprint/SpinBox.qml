// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// SpinBox drawn as a Blueprint NumericInput: a text input, a 2px gap and a
// vertical pair of stepper buttons on the right (spec section 5).
//
//     SpinBox { from: 0; to: 100; value: 42; editable: true }
//     SpinBox { Blueprint.intent: Blueprint.Danger }
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.SpinBox {
    id: control

    readonly property ThemeTokens __t: Tokens.of(Blueprint.dark)
    readonly property int __height: Tokens.controlHeight(Blueprint.size)
    readonly property int __stepperWidth: Blueprint.size === Blueprint.Large ? 40 : 30
    readonly property int __gap: 2

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            contentItem.implicitWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    leftPadding: 8
    rightPadding: __stepperWidth + __gap + 8
    topPadding: 0
    bottomPadding: 0

    font.pixelSize: Blueprint.size === Blueprint.Small ? Tokens.fontSizeSmall
                  : Blueprint.size === Blueprint.Large ? Tokens.fontSizeLarge : Tokens.fontSize

    validator: IntValidator {
        locale: control.locale.name
        bottom: Math.min(control.from, control.to)
        top: Math.max(control.from, control.to)
    }

    contentItem: TextInput {
        z: 2
        text: control.displayText
        clip: width < implicitWidth
        font: control.font
        color: control.enabled ? control.__t.text : control.__t.textDisabled
        selectionColor: Qt.rgba(125 / 255, 188 / 255, 1, 0.6)
        selectedTextColor: color
        horizontalAlignment: Qt.AlignLeft
        verticalAlignment: Qt.AlignVCenter
        readOnly: !control.editable
        validator: control.validator
        inputMethodHints: control.inputMethodHints
        selectByMouse: true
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
        enabled: control.enabled && control.value < control.to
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
        enabled: control.enabled && control.value > control.from
    }

    background: Item {
        implicitWidth: 150
        implicitHeight: control.__height

        InputBackground {
            x: control.mirrored ? control.__stepperWidth + control.__gap : 0
            width: parent.width - control.__stepperWidth - control.__gap
            height: parent.height
            dark: control.Blueprint.dark
            intent: control.Blueprint.intent
            focused: control.activeFocus
            readOnly: !control.editable
            enabled: control.enabled
        }
    }
}
