// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// One option of a RadioGroup with optionType "button" (antd Radio.Button,
// radio/style/index.js getRadioButtonStyle): controlHeight high (24 / 40),
// padding 0 15 (0 7 small), 1px colorBorder, joined to its neighbors by
// overlapping 1px with only the outer corners rounded. Hover colors the
// text; checked colors text and border (outline) or fills with
// colorPrimary (solid).
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.AbstractButton {
    id: control

    required property AntToken token
    property bool solid
    property int size: Ant.Middle
    property bool first
    property bool last
    property bool vertical

    readonly property real __radius: size === Ant.Small ? token.borderRadiusSM
                                   : size === Ant.Large ? token.borderRadiusLG : token.borderRadius
    readonly property string __state: !enabled ? "disabled" : down ? "active" : hovered ? "hover" : "rest"

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    checkable: true
    // antd's buttonPaddingInline (padding - lineWidth) plus the 1px border.
    leftPadding: size === Ant.Small ? token.paddingXS : token.padding
    rightPadding: leftPadding
    topPadding: 0
    bottomPadding: 0
    font.pixelSize: size === Ant.Large ? token.fontSizeLG : token.fontSize
    // The checked option sits on top so its whole border shows.
    z: checked ? 2 : hovered ? 1 : 0

    onClicked: {
        if (Ant.wave)
            wave.trigger(frame.border.color)
    }

    contentItem: Text {
        text: control.text
        font: control.font
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        color: {
            const t = control.token
            if (!control.enabled)
                return t.colorTextDisabled
            if (control.checked) {
                if (control.solid)
                    return t.colorTextLightSolid
                return control.__state === "active" ? t.colorPrimaryActive
                     : control.__state === "hover" ? t.colorPrimaryHover : t.colorPrimary
            }
            return control.__state === "rest" ? t.colorText : t.colorPrimary
        }
        Behavior on color { ColorAnimation { duration: control.token.motionDurationMid } }
    }

    background: Item {
        implicitHeight: control.size === Ant.Small ? control.token.controlHeightSM
                      : control.size === Ant.Large ? control.token.controlHeightLG : control.token.controlHeight
        implicitWidth: implicitHeight

        Wave {
            id: wave
            radius: control.__radius
            easing: control.token.motionEaseOutCirc
        }

        Rectangle {
            id: frame
            anchors.fill: parent
            readonly property real r: control.__radius
            topLeftRadius: control.first ? r : 0
            topRightRadius: (control.vertical ? control.first : control.last) ? r : 0
            bottomLeftRadius: (control.vertical ? control.last : control.first) ? r : 0
            bottomRightRadius: control.last ? r : 0
            border.width: control.token.lineWidth
            color: {
                const t = control.token
                if (!control.enabled)
                    return control.checked ? t.controlItemBgActiveDisabled : t.colorBgContainerDisabled
                if (control.checked && control.solid)
                    return control.__state === "active" ? t.colorPrimaryActive
                         : control.__state === "hover" ? t.colorPrimaryHover : t.colorPrimary
                return t.colorBgContainer
            }
            border.color: {
                const t = control.token
                if (!control.enabled || !control.checked)
                    return t.colorBorder
                return control.__state === "active" ? t.colorPrimaryActive
                     : control.__state === "hover" ? t.colorPrimaryHover : t.colorPrimary
            }
            Behavior on color { ColorAnimation { duration: control.token.motionDurationMid } }
            Behavior on border.color { ColorAnimation { duration: control.token.motionDurationMid } }
        }

        FocusOutline {
            visible: control.visualFocus
            targetRadius: control.__radius
            lineWidth: control.token.lineWidthFocus
            border.color: control.token.colorPrimaryBorder
        }
    }
}
