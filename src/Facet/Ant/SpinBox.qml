// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design InputNumber.
//
//     SpinBox { from: 1; to: 10; value: 3 }
//     SpinBox { Ant.size: Ant.Large; Ant.variant: Ant.Filled }
//
// Like antd, the up / down handlers sit in a 22px column on the right that
// slides in on hover or focus; the hovered half grows to 60%. The field is
// editable (an input) unless `editable: false`. Ant.variant, Ant.status and
// Ant.size work as on TextField. DoubleSpinBox looks the same.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.SpinBox {
    id: control

    readonly property InputNumberStyle __style: InputNumberStyle {
        spin: control
        editable: control.editable
    }
    readonly property AntToken __t: __style.token

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            contentItem.implicitWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    leftPadding: __style.paddingInline
    rightPadding: __style.paddingInline
    topPadding: 0
    bottomPadding: 0

    editable: true
    hoverEnabled: true
    font.pixelSize: __style.fontSize

    validator: IntValidator {
        locale: control.locale.name
        bottom: Math.min(control.from, control.to)
        top: Math.max(control.from, control.to)
    }

    contentItem: InputNumberText {
        style: control.__style
        text: control.displayText
        readOnly: !control.editable
        validator: control.validator
        inputMethodHints: control.inputMethodHints
    }

    up.indicator: InputNumberHandler {
        style: control.__style
        up: true
        hovered: control.up.hovered
        pressed: control.up.pressed
        otherHovered: control.down.hovered && control.down.indicator.enabled
    }

    down.indicator: InputNumberHandler {
        style: control.__style
        up: false
        hovered: control.down.hovered
        pressed: control.down.pressed
        topEdge: control.up.indicator ? control.up.indicator.y + control.up.indicator.height : control.height / 2
    }

    background: InputBackground {
        // antd InputNumber controlWidth: 90.
        implicitWidth: 90
        implicitHeight: control.__style.height
        colors: control.__style.colors
        radius: control.__style.radius
    }
}
