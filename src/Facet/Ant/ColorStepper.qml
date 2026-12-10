// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// A number input of antd's color picker (ColorSteppers): a small InputNumber
// with fontSizeSM text 4px in, 16px handlers, and an optional suffix such as
// "%" that typing may leave out.
import QtQuick
import Facet.Ant

SpinBox {
    id: root

    required property AntToken token
    property string suffix

    Ant.size: Ant.Small
    from: 0
    to: 100
    font.pixelSize: token.fontSizeSM
    leftPadding: mirrored ? 0 : token.paddingXXS
    rightPadding: mirrored ? token.paddingXXS : 0
    __style.handleWidth: 16

    textFromValue: function(value, locale) { return value + root.suffix }
    valueFromText: function(text, locale) {
        const n = parseInt(text, 10)
        return isNaN(n) ? root.value : n
    }
    validator: RegularExpressionValidator {
        regularExpression: /\d{0,3}%?/
    }
}
