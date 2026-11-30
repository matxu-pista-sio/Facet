// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Button.
//
//     Button { text: "Primary"; Ant.type: Ant.Primary }
//     Button { text: "Delete"; Ant.danger: true }
//     Button { icon.name: "SearchOutlined"; Ant.shape: Ant.Circle }
//     Button { text: "Loading"; Ant.loading: true; Ant.type: Ant.Primary }
//     Button { text: "Large"; Ant.size: Ant.Large }
//
// Qt idioms map onto antd: `highlighted` is type primary, `flat` is type text.
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.Button {
    id: control

    readonly property AntToken __t: Ant.token
    readonly property int __type: Ant.type !== Ant.Default ? Ant.type
                                : highlighted ? Ant.Primary : flat ? Ant.Text : Ant.Default
    readonly property int __height: Ant.size === Ant.Small ? __t.controlHeightSM
                                  : Ant.size === Ant.Large ? __t.controlHeightLG : __t.controlHeight
    readonly property bool __iconOnly: (display === T.AbstractButton.IconOnly || text.length === 0)
                                       && (icon.name.length > 0 || icon.source.toString().length > 0 || Ant.loading)
    readonly property real __radius: Ant.shape !== Ant.DefaultShape ? __height / 2
                                   : Ant.size === Ant.Small ? __t.borderRadiusSM
                                   : Ant.size === Ant.Large ? __t.borderRadiusLG : __t.borderRadius
    // paddingInline (15, 7 for small) plus the 1px border.
    readonly property real __paddingInline: (Ant.size === Ant.Small ? 8 - __t.lineWidth
                                                                    : __t.paddingContentHorizontal - __t.lineWidth) + __t.lineWidth

    readonly property ButtonColors __colors: ButtonColors {
        token: control.__t
        type: control.__type
        danger: control.Ant.danger
        ghost: control.Ant.ghost
        hovered: control.hovered
        pressed: control.down || control.checked
        enabled: control.enabled
    }

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    leftPadding: __iconOnly ? 0 : __paddingInline
    rightPadding: leftPadding
    topPadding: 0
    bottomPadding: 0
    spacing: __t.marginXS

    font.pixelSize: Ant.size === Ant.Large ? __t.fontSizeLG : __t.fontSize
    icon.width: font.pixelSize
    icon.height: font.pixelSize
    icon.color: __colors.text
    opacity: Ant.loading ? __t.opacityLoading : 1

    onClicked: {
        if (Ant.wave && __colors.waves)
            wave.trigger(__colors.waveColor)
    }

    contentItem: ButtonContent {
        text: control.text
        font: control.font
        color: control.icon.color
        iconName: control.icon.name
        iconSource: control.icon.source
        iconSize: control.icon.width
        display: control.display
        spacing: control.spacing
        loading: control.Ant.loading
        mirrored: control.mirrored

        Behavior on color {
            ColorAnimation { duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseInOut }
        }
    }

    background: Item {
        implicitWidth: control.__height
        implicitHeight: control.__height

        Wave {
            id: wave
            radius: control.__radius
        }

        // 0 2px 0 <shadow>
        Rectangle {
            visible: control.__colors.shadow.a > 0
            width: parent.width
            height: parent.height
            y: control.__t.controlOutlineWidth
            radius: control.__radius
            color: control.__colors.shadow
        }

        Rectangle {
            anchors.fill: parent
            radius: control.__radius
            color: control.__colors.background
            border.width: control.__type === Ant.Dashed ? 0 : control.__t.lineWidth
            border.color: control.__colors.border

            Behavior on color {
                ColorAnimation { duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseInOut }
            }
            Behavior on border.color {
                ColorAnimation { duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseInOut }
            }
        }

        DashedBorder {
            visible: control.__type === Ant.Dashed
            color: control.__colors.border
            lineWidth: control.__t.lineWidth
            radius: control.__radius
        }

        FocusOutline {
            visible: control.visualFocus
            targetRadius: control.__radius
            lineWidth: control.__t.lineWidthFocus
            border.color: control.__t.colorPrimaryBorder
        }
    }
}
