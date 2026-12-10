// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The text of a Blueprint NumericInput (SpinBox, DoubleSpinBox): left aligned,
// in the input text colors, with Blueprint's selection color. Spec section 5.
import QtQuick
import Facet.Blueprint

TextInput {
    property bool dark

    z: 2
    clip: width < implicitWidth
    color: enabled ? Tokens.of(dark).text : Tokens.of(dark).textDisabled
    selectionColor: Qt.rgba(125 / 255, 188 / 255, 1, 0.6)
    selectedTextColor: color
    horizontalAlignment: Qt.AlignLeft
    verticalAlignment: Qt.AlignVCenter
    selectByMouse: true
}
