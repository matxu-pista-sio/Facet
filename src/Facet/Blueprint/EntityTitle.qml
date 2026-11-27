// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint EntityTitle: an icon, a bold title, optional tags and a subtitle.
//
//     EntityTitle { icon: "person"; title: "Jane Doe"; subtitle: "Product designer" }
//     EntityTitle { icon: "folder-close"; title: "Reports"; Tag { text: "3" } }
//
// Spec section 27.
import QtQuick
import Facet.Blueprint

Item {
    id: root

    property string icon
    property string title
    property string subtitle
    // Children (usually Tags) are placed after the title.
    default property alias tags: tagRow.data

    readonly property ThemeTokens __t: Tokens.of(Blueprint.dark)

    readonly property real __iconWidth: icon.length > 0 ? Tokens.iconSize + 8 : 0
    readonly property real __tagsWidth: tagRow.children.length > 0 ? tagRow.implicitWidth + 4 : 0
    implicitWidth: __iconWidth + Math.max(titleText.implicitWidth + __tagsWidth, subtitleText.implicitWidth)
    implicitHeight: row.implicitHeight

    Row {
        id: row
        spacing: 8

        Icon {
            visible: root.icon.length > 0
            y: titleText.y + (titleText.height - height) / 2
            name: root.icon
            color: root.__t.icon
        }
        Column {
            spacing: 2
            Row {
                spacing: 4
                Text {
                    id: titleText
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.title
                    font.pixelSize: Tokens.fontSize
                    font.weight: Font.DemiBold
                    color: root.__t.text
                    elide: Text.ElideRight
                    width: Math.min(implicitWidth, Math.max(0, root.width - root.__iconWidth - root.__tagsWidth))
                }
                Row {
                    id: tagRow
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2
                }
            }
            Text {
                id: subtitleText
                visible: root.subtitle.length > 0
                width: Math.min(implicitWidth, Math.max(0, root.width - root.__iconWidth))
                text: root.subtitle
                font.pixelSize: Tokens.fontSizeSmall
                color: root.__t.textMuted
                elide: Text.ElideRight
            }
        }
    }
}
