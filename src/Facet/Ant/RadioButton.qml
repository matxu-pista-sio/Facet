// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Radio.
//
//     RadioButton { text: "Apple"; checked: true }
//     RadioButton { text: "Pear" }
//
// For a group of options, or antd's button-style radios (Radio.Button), use
// RadioGroup. Colors, the dot animation and the click wave follow antd's
// radio/style/index.js.
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.RadioButton {
    id: control

    readonly property AntToken __t: Ant.token

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding,
                             implicitIndicatorHeight + topPadding + bottomPadding)

    padding: 0
    // antd pads the label by paddingXS on both sides.
    rightPadding: text.length > 0 && !mirrored ? __t.paddingXS : 0
    leftPadding: text.length > 0 && mirrored ? __t.paddingXS : 0
    spacing: __t.paddingXS

    font.pixelSize: __t.fontSize

    onClicked: {
        if (Ant.wave)
            radioIndicator.wave()
    }

    indicator: SelectionRadioIndicator {
        id: radioIndicator
        x: control.text ? (control.mirrored ? control.width - width - control.rightPadding : control.leftPadding)
                        : control.leftPadding + (control.availableWidth - width) / 2
        y: control.topPadding + (control.availableHeight - height) / 2
        token: control.__t
        checked: control.checked
        hovered: control.hovered && control.enabled
        enabled: control.enabled
        focusVisible: control.visualFocus
    }

    contentItem: SelectionLabel {
        leftPadding: control.indicator && !control.mirrored ? control.indicator.width + (control.text.length > 0 ? control.spacing : 0) : 0
        rightPadding: control.indicator && control.mirrored ? control.indicator.width + (control.text.length > 0 ? control.spacing : 0) : 0
        lineHeight: control.__t.lineHeight
        text: control.text
        font: control.font
        color: control.enabled ? control.__t.colorText : control.__t.colorTextDisabled
    }
}
