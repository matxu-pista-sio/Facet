// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design FloatButton: a 40px button floating over the page.
//
//     FloatButton {
//         anchors.right: parent.right; anchors.bottom: parent.bottom
//         anchors.rightMargin: 24; anchors.bottomMargin: 48     // antd's default spot
//         icon.name: "QuestionCircleOutlined"
//         onClicked: showHelp()
//     }
//     FloatButton { Ant.type: Ant.Primary; icon.name: "CustomerServiceOutlined" }
//     FloatButton { shape: "square"; content: "HELP"; icon.name: "FileTextOutlined" }
//
// shape is "circle" (default) or "square"; Ant.type Default or Primary.
// `content` is the antd 6 name of `description` (both work); it is meant for
// square buttons. Without content or icon it shows FileTextOutlined, like antd.
// Group several with FloatButtonGroup.
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.Button {
    id: control

    property string shape: "circle"
    property string content
    // antd 5 name of `content`.
    property string description
    // False inside a joined FloatButtonGroup list, which draws the shadow.
    property bool individual: true
    // Corner radii; a square FloatButtonGroup squares the inner corners.
    property real topRadius: __radius
    property real bottomRadius: __radius
    // Separator under the button (joined square groups).
    property bool divider: false

    readonly property AntToken __t: Ant.token
    readonly property real __size: __t.controlHeightLG
    readonly property bool __iconOnly: text.length === 0
    readonly property real __radius: shape === "circle" ? __size / 2 : __t.borderRadius
    readonly property ButtonColors __colors: ButtonColors {
        token: control.__t
        type: control.Ant.type === Ant.Primary ? Ant.Primary : Ant.Default
        danger: control.Ant.danger
        hovered: control.hovered
        pressed: control.down || control.checked
        enabled: control.enabled
    }

    text: content.length > 0 ? content : description
    display: T.AbstractButton.TextUnderIcon
    icon.name: text.length === 0 ? "FileTextOutlined" : ""
    // Icon-only buttons use 1.5 x fontSizeIcon (18px).
    readonly property real __iconSize: __iconOnly ? Math.round(__t.fontSizeIcon * 1.5) : __t.fontSize
    icon.width: __iconSize
    icon.height: __iconSize
    icon.color: __colors.text
    font.pixelSize: __t.fontSizeSM

    implicitWidth: __size
    implicitHeight: Math.max(__size, implicitContentHeight + topPadding + bottomPadding)
    topPadding: __t.paddingXXS
    bottomPadding: __t.paddingXXS
    leftPadding: 0
    rightPadding: 0
    spacing: __t.paddingXXS / 2

    onClicked: {
        if (Ant.wave && individual)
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

        Behavior on color {
            ColorAnimation { duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseInOut }
        }
    }

    background: Item {
        implicitWidth: control.__size
        implicitHeight: control.__size

        Wave {
            id: wave
            radius: control.__radius
            easing: control.__t.motionEaseOutCirc
        }
        BoxShadow {
            visible: control.individual
            anchors.fill: parent
            layers: control.__t.boxShadowSecondary
            radius: control.__radius
        }
        Rectangle {
            anchors.fill: parent
            topLeftRadius: control.topRadius
            topRightRadius: control.topRadius
            bottomLeftRadius: control.bottomRadius
            bottomRightRadius: control.bottomRadius
            color: control.__colors.background
            border.width: control.individual ? control.__t.lineWidth : 0
            border.color: control.__colors.border

            Behavior on color {
                ColorAnimation { duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseInOut }
            }
            Behavior on border.color {
                ColorAnimation { duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseInOut }
            }
        }
        Rectangle {
            visible: control.divider
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width - 2 * control.__t.paddingXXS
            height: control.__t.lineWidth
            color: control.__t.colorSplit
        }
        FocusOutline {
            visible: control.visualFocus
            targetRadius: control.__radius
            lineWidth: control.__t.lineWidthFocus
            border.color: control.__t.colorPrimaryBorder
        }
    }
}
