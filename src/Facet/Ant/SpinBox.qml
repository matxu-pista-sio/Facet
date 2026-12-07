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
// Ant.size work as on TextField.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.impl
import QtQuick.Templates as T
import Facet.Ant

T.SpinBox {
    id: control

    readonly property AntToken __t: Ant.token
    readonly property real __height: Ant.size === Ant.Small ? __t.controlHeightSM
                                   : Ant.size === Ant.Large ? __t.controlHeightLG : __t.controlHeight
    readonly property real __radius: Ant.variant === Ant.Underlined ? 0
                                   : Ant.size === Ant.Small ? __t.borderRadiusSM
                                   : Ant.size === Ant.Large ? __t.borderRadiusLG : __t.borderRadius
    readonly property real __paddingInline: Ant.size === Ant.Small ? __t.controlPaddingHorizontalSM
                                          : Ant.size === Ant.Large ? __t.controlPaddingHorizontal
                                          : __t.paddingSM
    // input-number/style/token.js: handleWidth = controlHeightSM - 2 * lineWidth.
    readonly property real __handleWidth: __t.controlHeightSM - 2 * __t.lineWidth
    readonly property bool __handlesShown: enabled && editable && (hovered || activeFocus)
    readonly property color __handleBg: Ant.variant === Ant.Filled && !activeFocus
                                        ? __blend(__t.colorFillSecondary, __t.colorBgContainer)
                                        : __t.colorBgContainer

    readonly property InputColors __colors: InputColors {
        token: control.__t
        variant: control.Ant.variant
        status: control.Ant.status
        hovered: control.hovered
        focused: control.activeFocus
        enabled: control.enabled
    }

    // `fg` composited over an opaque `bg` (antd's FastColor.onBackground).
    function __blend(fg: color, bg: color): color {
        const a = fg.a
        return Qt.rgba(fg.r * a + bg.r * (1 - a), fg.g * a + bg.g * (1 - a), fg.b * a + bg.b * (1 - a), 1)
    }

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            contentItem.implicitWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    leftPadding: __paddingInline
    rightPadding: __paddingInline
    topPadding: 0
    bottomPadding: 0

    editable: true
    hoverEnabled: true
    font.pixelSize: Ant.size === Ant.Large ? __t.fontSizeLG : __t.fontSize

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
        color: control.__colors.text
        selectionColor: control.__t.colorPrimaryBorder
        selectedTextColor: control.__t.colorText
        horizontalAlignment: Qt.AlignLeft
        verticalAlignment: Qt.AlignVCenter

        readOnly: !control.editable
        validator: control.validator
        inputMethodHints: control.inputMethodHints

        ContextMenu.menu: InputContextMenu {
            editor: parent
        }
    }

    up.indicator: InputNumberHandler {
        z: 3
        token: control.__t
        up: true
        x: control.mirrored ? control.__t.lineWidth : control.width - width - control.__t.lineWidth
        y: control.__t.lineWidth
        width: control.__handlesShown ? control.__handleWidth : 0
        height: (control.height - 2 * control.__t.lineWidth)
                * (control.up.hovered && control.up.indicator.enabled ? 0.6
                   : control.down.hovered && control.down.indicator.enabled ? 0.4 : 0.5)
        opacity: control.__handlesShown ? 1 : 0
        hovered: control.up.hovered
        pressed: control.up.pressed
        background: control.__handleBg
        radius: Math.max(0, control.__radius - control.__t.lineWidth)
        mirrored: control.mirrored
    }

    down.indicator: InputNumberHandler {
        z: 3
        token: control.__t
        up: false
        x: control.mirrored ? control.__t.lineWidth : control.width - width - control.__t.lineWidth
        y: control.up.indicator ? control.up.indicator.y + control.up.indicator.height : control.height / 2
        width: control.__handlesShown ? control.__handleWidth : 0
        height: control.height - control.__t.lineWidth - y
        opacity: control.__handlesShown ? 1 : 0
        hovered: control.down.hovered
        pressed: control.down.pressed
        background: control.__handleBg
        radius: Math.max(0, control.__radius - control.__t.lineWidth)
        mirrored: control.mirrored
    }

    background: InputBackground {
        // antd InputNumber controlWidth: 90.
        implicitWidth: 90
        implicitHeight: control.__height
        colors: control.__colors
        radius: control.__radius
    }
}
