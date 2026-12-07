// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// ItemDelegate drawn as an antd menu item (menu/style): itemHeight
// (controlHeightLG, 40px) rows with 16px padding and borderRadiusLG corners,
// inset 4px from the sides like antd's `width: calc(100% - 8px)`; the icon
// sits 10px before the text. Hover is itemHoverBg (colorBgTextHover), press
// itemActiveBg, and `highlighted` is the selected item (controlItemBgActive
// with colorPrimary text). Ant.danger gives a danger item.
//
//     ListView {
//         model: ["Dashboard", "Documents"]
//         delegate: ItemDelegate {
//             required property string modelData
//             required property int index
//             width: ListView.view.width
//             text: modelData
//             icon.name: "FileOutlined"
//             highlighted: ListView.isCurrentItem
//         }
//     }
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.ItemDelegate {
    id: control

    readonly property AntToken __t: Ant.token
    readonly property color __color: !enabled ? __t.colorTextDisabled
        : Ant.danger ? __t.colorError
        : highlighted ? __t.colorPrimary : __t.colorText

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    // itemMarginInline 4; consecutive antd menu items are 4px apart.
    leftInset: __t.marginXXS
    rightInset: __t.marginXXS
    topInset: __t.marginXXS / 2
    bottomInset: __t.marginXXS / 2
    leftPadding: leftInset + __t.padding
    rightPadding: rightInset + __t.padding
    topPadding: topInset
    bottomPadding: bottomInset
    spacing: __t.controlHeightSM - __t.fontSize

    font.pixelSize: __t.fontSize
    icon.width: __t.fontSize
    icon.height: __t.fontSize
    icon.color: __color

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
        radius: control.__t.borderRadiusLG
        color: !control.enabled ? "transparent"
             : control.highlighted ? (control.Ant.danger ? control.__t.colorErrorBg : control.__t.controlItemBgActive)
             : control.down ? (control.Ant.danger ? control.__t.colorErrorBg : control.__t.controlItemBgActive)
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
