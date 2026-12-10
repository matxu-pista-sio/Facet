// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// DelayButton drawn as an antd Button that fills while it is held.
//
//     DelayButton { text: "Hold to confirm"; onActivated: console.log("confirmed") }
//     DelayButton { text: "Hold to delete"; delay: 1500; Ant.danger: true }
//     DelayButton { text: "Hold to publish"; Ant.type: Ant.Primary }
//
// antd has no hold-to-confirm button, so Facet draws the antd Button (types,
// danger, ghost, shapes, sizes) and grows a fill from the leading edge while it
// is pressed: colorPrimary (colorError with Ant.danger) on default, dashed,
// text and link buttons, colorPrimaryActive (colorErrorActive) on primary ones.
// Where the fill covers the label, the label turns colorTextLightSolid. Released
// early, the fill runs back; once full, activated() fires and the button stays
// checked and filled until it is clicked again.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.DelayButton {
    id: control

    readonly property AntToken __t: Ant.token
    readonly property real __height: Ant.size === Ant.Small ? __t.controlHeightSM
                                   : Ant.size === Ant.Large ? __t.controlHeightLG : __t.controlHeight
    readonly property bool __iconOnly: (display === T.AbstractButton.IconOnly || text.length === 0)
                                       && (icon.name.length > 0 || icon.source.toString().length > 0)
    readonly property real __radius: Ant.shape !== Ant.DefaultShape ? __height / 2
                                   : Ant.size === Ant.Small ? __t.borderRadiusSM
                                   : Ant.size === Ant.Large ? __t.borderRadiusLG : __t.borderRadius
    // paddingInline (15, 7 for small) plus the 1px border, as on Button.
    readonly property real __paddingInline: (Ant.size === Ant.Small ? 8 - __t.lineWidth
                                                                    : __t.paddingContentHorizontal - __t.lineWidth) + __t.lineWidth
    readonly property color __fill: Ant.type === Ant.Primary
                                    ? (Ant.danger ? __t.colorErrorActive : __t.colorPrimaryActive)
                                    : (Ant.danger ? __t.colorError : __t.colorPrimary)
    // The filled part, in the button's coordinates.
    readonly property real __fillWidth: progress * width
    readonly property real __fillX: mirrored ? width - __fillWidth : 0

    readonly property ButtonColors __colors: ButtonColors {
        token: control.__t
        type: control.Ant.type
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
    hoverEnabled: true

    font.pixelSize: Ant.size === Ant.Large ? __t.fontSizeLG : __t.fontSize
    icon.width: font.pixelSize
    icon.height: font.pixelSize
    icon.color: __colors.text

    // Fill over the remaining delay while held, run back quickly when released.
    transition: Transition {
        NumberAnimation {
            duration: control.delay * (control.pressed ? 1.0 - control.progress : 0.3 * control.progress)
        }
    }

    contentItem: Item {
        id: content

        implicitWidth: label.implicitWidth
        implicitHeight: label.implicitHeight

        ButtonContent {
            id: label
            anchors.fill: parent
            text: control.text
            font: control.font
            color: control.icon.color
            iconName: control.icon.name
            iconSource: control.icon.source
            iconSize: control.icon.width
            display: control.display
            spacing: control.spacing
            mirrored: control.mirrored

            Behavior on color {
                ColorAnimation { duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseInOut }
            }
        }

        // The same label in colorTextLightSolid, shown only over the fill.
        Item {
            x: control.__fillX - content.x
            width: control.__fillWidth
            height: content.height
            clip: true
            visible: width > 0

            ButtonContent {
                x: -parent.x
                width: content.width
                height: content.height
                text: control.text
                font: control.font
                color: control.__t.colorTextLightSolid
                iconName: control.icon.name
                iconSource: control.icon.source
                iconSize: control.icon.width
                display: control.display
                spacing: control.spacing
                mirrored: control.mirrored
            }
        }
    }

    background: Item {
        implicitWidth: control.__height
        implicitHeight: control.__height

        ButtonBackground {
            anchors.fill: parent
            button: control
            colors: control.__colors
            radius: control.__radius
            dashed: control.Ant.type === Ant.Dashed
        }

        // The fill: the button's shape, clipped to the progress.
        Item {
            x: control.__fillX
            width: control.__fillWidth
            height: parent.height
            clip: true
            visible: width > 0

            Rectangle {
                x: -parent.x
                width: control.width
                height: control.height
                radius: control.__radius
                color: control.__fill
            }
        }
    }
}
