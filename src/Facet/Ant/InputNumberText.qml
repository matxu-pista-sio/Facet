// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The text input of the antd InputNumber styles (SpinBox, DoubleSpinBox).
import QtQuick
import QtQuick.Controls.impl
import QtQuick.Templates as T
import Facet.Ant

TextInput {
    id: root

    required property InputNumberStyle style

    z: 2
    clip: width < implicitWidth

    font: style.spin.font
    color: style.colors.text
    selectionColor: style.token.colorPrimaryBorder
    selectedTextColor: style.token.colorText
    horizontalAlignment: Qt.AlignLeft
    verticalAlignment: Qt.AlignVCenter

    ContextMenu.menu: InputContextMenu {
        editor: root
    }
}
