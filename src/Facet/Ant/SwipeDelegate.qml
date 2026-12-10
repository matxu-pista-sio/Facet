// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// SwipeDelegate drawn like ItemDelegate (an antd menu item row, menu/style):
// 40px rows (controlHeightLG), 16px text padding, the icon 10px before the
// text, and a borderRadiusLG highlight inset 4px: colorBgTextHover on hover,
// controlItemBgActive while pressed and when `highlighted`. Ant.danger gives
// a danger row.
//
//     ListView {
//         model: ["Inbox", "Drafts"]
//         delegate: SwipeDelegate {
//             id: row
//             required property string modelData
//             width: ListView.view.width
//             text: modelData
//             icon.name: "MailOutlined"
//             swipe.right: Rectangle {
//                 width: 80
//                 height: row.height
//                 anchors.right: parent.right
//                 color: row.Ant.token.colorError
//                 Label { anchors.centerIn: parent; text: "Delete"; color: "white" }
//             }
//         }
//     }
//
// antd has no swipe gesture. The row is opaque (colorBgContainer) so the
// swipe.left / swipe.right / swipe.behind items stay hidden until revealed,
// and it slides over motionDurationMid with motionEaseInOut.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.SwipeDelegate {
    id: control

    readonly property AntToken __t: Ant.token
    readonly property color __color: !enabled ? __t.colorTextDisabled
        : Ant.danger ? __t.colorError
        : highlighted ? __t.colorPrimary : __t.colorText

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    // Same text position as ItemDelegate: itemMarginInline 4 + padding 16.
    leftPadding: __t.marginXXS + __t.padding
    rightPadding: __t.marginXXS + __t.padding
    topPadding: __t.marginXXS / 2
    bottomPadding: __t.marginXXS / 2
    spacing: __t.controlHeightSM - __t.fontSize

    font.pixelSize: __t.fontSize
    icon.width: __t.fontSize
    icon.height: __t.fontSize
    icon.color: __color

    swipe.transition: Transition {
        NumberAnimation { duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseInOut }
    }

    contentItem: NavRowContent {
        text: control.text
        font: control.font
        color: control.__color
        iconName: control.icon.name
        iconSource: control.icon.source
        iconSize: control.icon.width
        display: control.display
        spacing: control.spacing
        mirrored: control.mirrored

        Behavior on color {
            ColorAnimation { duration: control.__t.motionDurationSlow }
        }
    }

    background: Rectangle {
        implicitWidth: 160
        implicitHeight: control.__t.controlHeightLG
        color: control.__t.colorBgContainer

        Rectangle {
            anchors.fill: parent
            anchors.leftMargin: control.__t.marginXXS
            anchors.rightMargin: control.__t.marginXXS
            anchors.topMargin: control.__t.marginXXS / 2
            anchors.bottomMargin: control.__t.marginXXS / 2
            radius: control.__t.borderRadiusLG
            color: !control.enabled ? "transparent"
                 : control.highlighted || control.down
                   ? (control.Ant.danger ? control.__t.colorErrorBg : control.__t.controlItemBgActive)
                 : control.hovered ? control.__t.colorBgTextHover : "transparent"

            Behavior on color {
                ColorAnimation { duration: control.__t.motionDurationSlow }
            }

            FocusOutline {
                visible: control.visualFocus
                targetRadius: control.__t.borderRadiusLG
                lineWidth: control.__t.lineWidthFocus
                border.color: control.__t.colorPrimaryBorder
            }
        }
    }
}
