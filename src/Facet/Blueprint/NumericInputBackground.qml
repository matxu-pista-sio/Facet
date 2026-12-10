// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Background of a Blueprint NumericInput (SpinBox, DoubleSpinBox): the input
// box, leaving room for the stepper column and its 2px gap. Spec section 5.
import QtQuick
import Facet.Blueprint

Item {
    id: root

    property bool dark
    property int intent: Blueprint.NoIntent
    property bool focused
    property bool readOnly
    property bool mirrored
    property int stepperWidth: 30
    property int gap: 2

    implicitWidth: 150
    implicitHeight: 30

    InputBackground {
        x: root.mirrored ? root.stepperWidth + root.gap : 0
        width: parent.width - root.stepperWidth - root.gap
        height: parent.height
        dark: root.dark
        intent: root.intent
        focused: root.focused
        readOnly: root.readOnly
        enabled: root.enabled
    }
}
