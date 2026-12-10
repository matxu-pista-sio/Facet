// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// One row of the antd select dropdown (select/style/dropdown.js), as used by
// Select and AutoComplete:
//   option  optionHeight (controlHeight) with optionPadding 5px 12px (24px
//           on the left inside a group), borderRadiusSM; active (hovered or
//           keyboard) optionActiveBg, selected fontWeightStrong on
//           optionSelectedBg (controlItemBgActiveHover while also active),
//           disabled colorTextDisabled; in multiple mode a selected option
//           shows a CheckOutlined in colorPrimary at the right, and runs of
//           selected options join (no radius between them)
//   group   the group title: fontSizeSM in colorTextDescription on the same
//           row height, top-aligned like antd's block layout
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.ItemDelegate {
    id: root

    required property AntToken token
    property bool group
    property bool grouped
    property bool selected
    property bool active
    property bool showCheck
    property bool joinTop
    property bool joinBottom

    readonly property real __lineHeight: Math.round(token.fontSize * token.lineHeight)
    readonly property real __groupLineHeight: token.fontSizeSM * token.lineHeight
    readonly property real __radius: token.borderRadiusSM

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(token.controlHeight, implicitContentHeight + topPadding + bottomPadding)

    // Grouped options are indented on the start side.
    leftPadding: grouped && !mirrored ? token.controlPaddingHorizontal * 2 : token.controlPaddingHorizontal
    rightPadding: grouped && mirrored ? token.controlPaddingHorizontal * 2 : token.controlPaddingHorizontal
    topPadding: Math.round((token.controlHeight - token.fontSize * token.lineHeight) / 2)
    bottomPadding: topPadding
    hoverEnabled: !group
    focusPolicy: Qt.NoFocus

    font.pixelSize: group ? token.fontSizeSM : token.fontSize
    font.weight: selected && enabled && !group ? token.fontWeightStrong : Font.Normal

    Accessible.role: group ? Accessible.StaticText : Accessible.ListItem
    Accessible.name: text
    Accessible.selected: selected

    contentItem: Item {
        implicitWidth: label.implicitWidth + (check.visible ? check.width + root.token.paddingXS : 0)
        implicitHeight: root.group ? root.__groupLineHeight : root.__lineHeight

        Text {
            id: label
            x: root.mirrored ? parent.width - width : 0
            width: parent.width - (check.visible ? check.width + root.token.paddingXS : 0)
            // Options are centered on the row; a group title sits in the
            // first line box like antd's block layout.
            anchors.verticalCenter: parent.top
            anchors.verticalCenterOffset: (root.group ? root.__groupLineHeight : parent.height) / 2
            text: root.text
            font: root.font
            elide: Text.ElideRight
            horizontalAlignment: root.mirrored && !LayoutMirroring.enabled ? Text.AlignRight : Text.AlignLeft
            color: root.group ? root.token.colorTextDescription
                 : root.enabled ? root.token.colorText : root.token.colorTextDisabled
        }

        Icon {
            id: check
            visible: root.showCheck && root.selected && !root.group
            x: root.mirrored ? 0 : parent.width - width
            anchors.verticalCenter: parent.verticalCenter
            name: "CheckOutlined"
            size: root.token.fontSize
            color: root.enabled ? root.token.colorPrimary : root.token.colorTextDisabled
        }
    }

    background: Rectangle {
        topLeftRadius: root.joinTop ? 0 : root.__radius
        topRightRadius: root.joinTop ? 0 : root.__radius
        bottomLeftRadius: root.joinBottom ? 0 : root.__radius
        bottomRightRadius: root.joinBottom ? 0 : root.__radius
        color: root.group ? "transparent"
             : !root.enabled ? (root.selected ? root.token.colorBgContainerDisabled : "transparent")
             : root.selected && root.active ? root.token.controlItemBgActiveHover
             : root.selected ? root.token.controlItemBgActive
             : root.active ? root.token.controlItemBgHover : "transparent"

        Behavior on color {
            ColorAnimation { duration: root.token.motionDurationSlow; easing.type: Easing.Bezier; easing.bezierCurve: [0.25, 0.1, 0.25, 1, 1, 1] }
        }
    }
}
