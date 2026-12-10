// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// What the antd InputNumber styles (SpinBox, DoubleSpinBox) share: sizes,
// colors and the state of the handler column, from the control's Ant props.
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

QtObject {
    id: root

    required property T.Control spin
    property bool editable: true

    readonly property AntToken token: spin.Ant.token
    readonly property real height: spin.Ant.size === Ant.Small ? token.controlHeightSM
                                 : spin.Ant.size === Ant.Large ? token.controlHeightLG : token.controlHeight
    readonly property real radius: spin.Ant.variant === Ant.Underlined ? 0
                                 : spin.Ant.size === Ant.Small ? token.borderRadiusSM
                                 : spin.Ant.size === Ant.Large ? token.borderRadiusLG : token.borderRadius
    readonly property real paddingInline: spin.Ant.size === Ant.Small ? token.controlPaddingHorizontalSM
                                        : spin.Ant.size === Ant.Large ? token.controlPaddingHorizontal
                                        : token.paddingSM
    readonly property real fontSize: spin.Ant.size === Ant.Large ? token.fontSizeLG : token.fontSize
    // input-number/style/token.js: handleWidth = controlHeightSM - 2 * lineWidth.
    property real handleWidth: token.controlHeightSM - 2 * token.lineWidth
    readonly property bool handlesShown: spin.enabled && editable && (spin.hovered || spin.activeFocus)
    readonly property color handleBg: spin.Ant.variant === Ant.Filled && !spin.activeFocus
                                      ? blend(token.colorFillSecondary, token.colorBgContainer)
                                      : token.colorBgContainer

    readonly property InputColors colors: InputColors {
        token: root.token
        variant: root.spin.Ant.variant
        status: root.spin.Ant.status
        hovered: root.spin.hovered
        focused: root.spin.activeFocus
        enabled: root.spin.enabled
    }

    // `fg` composited over an opaque `bg` (antd's FastColor.onBackground).
    function blend(fg: color, bg: color): color {
        const a = fg.a
        return Qt.rgba(fg.r * a + bg.r * (1 - a), fg.g * a + bg.g * (1 - a), fg.b * a + bg.b * (1 - a), 1)
    }
}
