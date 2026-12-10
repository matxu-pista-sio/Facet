// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// One menu column of the antd Cascader dropdown (cascader/style/columns.js):
// at least controlItemWidth (111px) wide and dropdownHeight (180px) high,
// menuPadding 4, and a 1px colorSplit line after it unless it is the last.
// Items are optionPadding (5px 12px), borderRadiusSM, hovered
// controlItemBgHover; the item on the active path is fontWeightStrong on
// optionSelectedBg (controlItemBgActive). Items with children end with a
// fontSizeIcon RightOutlined in colorIcon, 4px after the label.
//
// `items` are plain rows: { label, disabled, expandable, highlight }, where
// highlight (search results) is the label as styled text.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

Item {
    id: root

    required property AntToken token
    property var items: []
    property int activeIndex: -1
    property bool last
    property real minimumWidth: 111
    property bool mirrored

    signal itemClicked(int index)
    signal itemHovered(int index)

    readonly property real __padding: token.paddingXXS
    readonly property real __itemPadding: token.paddingSM
    readonly property real __iconSpace: token.paddingXXS + token.fontSizeIcon

    FontMetrics {
        id: metrics
        font.pixelSize: root.token.fontSize
        font.weight: root.token.fontWeightStrong
    }

    readonly property real __widest: {
        let w = 0
        for (const item of items)
            w = Math.max(w, Math.min(400, metrics.advanceWidth(item.label) + 2 * __itemPadding
                                          + (item.expandable ? __iconSpace : 0)))
        return Math.ceil(w)
    }

    implicitWidth: Math.max(minimumWidth, __widest + 2 * __padding) + (last ? 0 : token.lineWidth)
    implicitHeight: 180

    function positionAt(index) {
        if (index >= 0 && index < list.count)
            list.positionViewAtIndex(index, ListView.Contain)
    }

    ListView {
        id: list
        x: root.mirrored && !root.last ? root.token.lineWidth : 0
        width: root.width - (root.last ? 0 : root.token.lineWidth)
        height: root.height
        topMargin: root.__padding
        bottomMargin: root.__padding
        leftMargin: root.__padding
        rightMargin: root.__padding
        clip: true
        model: root.items.length
        boundsBehavior: Flickable.StopAtBounds

        T.ScrollBar.vertical: ScrollBar { }

        delegate: T.ItemDelegate {
            id: item
            required property int index
            readonly property var row: root.items[index] || ({ label: "", disabled: true, expandable: false })
            readonly property bool active: root.activeIndex === index

            width: ListView.view.width - 2 * root.__padding
            implicitHeight: Math.max(root.token.controlHeight, implicitContentHeight + topPadding + bottomPadding)
            leftPadding: root.__itemPadding
            rightPadding: root.__itemPadding
            topPadding: Math.round((root.token.controlHeight - root.token.fontSize * root.token.lineHeight) / 2)
            bottomPadding: topPadding
            enabled: !row.disabled
            hoverEnabled: true
            focusPolicy: Qt.NoFocus
            font.pixelSize: root.token.fontSize
            font.weight: active && enabled ? root.token.fontWeightStrong : Font.Normal

            Accessible.role: Accessible.ListItem
            Accessible.name: row.label

            onHoveredChanged: {
                if (hovered && enabled)
                    root.itemHovered(index)
            }
            onClicked: root.itemClicked(index)

            contentItem: Item {
                implicitWidth: label.implicitWidth + (arrow.visible ? root.__iconSpace : 0)
                implicitHeight: label.implicitHeight

                Text {
                    id: label
                    x: root.mirrored ? parent.width - width : 0
                    width: parent.width - (arrow.visible ? root.__iconSpace : 0)
                    anchors.verticalCenter: parent.verticalCenter
                    text: item.row.highlight !== undefined ? item.row.highlight : item.row.label
                    textFormat: item.row.highlight !== undefined ? Text.StyledText : Text.PlainText
                    font: item.font
                    elide: Text.ElideRight
                    horizontalAlignment: root.mirrored && !LayoutMirroring.enabled ? Text.AlignRight : Text.AlignLeft
                    color: item.enabled ? root.token.colorText : root.token.colorTextDisabled
                }
                Icon {
                    id: arrow
                    visible: !!item.row.expandable
                    x: root.mirrored ? 0 : parent.width - width
                    anchors.verticalCenter: parent.verticalCenter
                    name: root.mirrored ? "LeftOutlined" : "RightOutlined"
                    size: root.token.fontSizeIcon
                    color: item.enabled ? root.token.colorIcon : root.token.colorTextDisabled
                }
            }

            background: Rectangle {
                radius: root.token.borderRadiusSM
                color: !item.enabled ? "transparent"
                     : item.active ? root.token.controlItemBgActive
                     : item.hovered ? root.token.controlItemBgHover : "transparent"

                Behavior on color {
                    ColorAnimation { duration: root.token.motionDurationMid }
                }
            }
        }
    }

    Rectangle {
        visible: !root.last
        x: root.mirrored ? 0 : root.width - width
        width: root.token.lineWidth
        height: root.height
        color: root.token.colorSplit
    }
}
