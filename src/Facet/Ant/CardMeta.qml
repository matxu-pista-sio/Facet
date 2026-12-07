// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Card.Meta: avatar, title and description inside a Card.
//
//     Card {
//         CardMeta {
//             Layout.fillWidth: true
//             avatar: Avatar { icon: "UserOutlined" }
//             title: "Card title"
//             description: "This is the description"
//         }
//     }
//
// The avatar keeps 16px to the text; the title is 16px / fontWeightStrong in
// colorTextHeading, the description colorTextDescription.
import QtQuick
import QtQuick.Layouts
import Facet.Ant

Item {
    id: root

    property alias avatar: avatarHolder.data
    property string title
    property string description

    readonly property AntToken __t: Ant.token
    readonly property bool __hasAvatar: avatarHolder.children.length > 0

    implicitWidth: layout.implicitWidth
    implicitHeight: layout.implicitHeight + 2 * -__t.marginXXS

    RowLayout {
        id: layout
        width: root.width
        y: -root.__t.marginXXS
        spacing: 0

        Item {
            id: avatarHolder
            visible: root.__hasAvatar
            Layout.alignment: Qt.AlignTop
            implicitWidth: childrenRect.width + root.__t.padding
            implicitHeight: childrenRect.height
        }
        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignTop
            spacing: root.__t.marginXS

            Text {
                visible: root.title.length > 0
                Layout.fillWidth: true
                text: root.title
                elide: Text.ElideRight
                color: root.__t.colorTextHeading
                font.pixelSize: root.__t.fontSizeLG
                font.weight: root.__t.fontWeightStrong
                lineHeightMode: Text.FixedHeight
                lineHeight: Math.round(root.__t.fontSizeLG * root.__t.lineHeightLG)
                verticalAlignment: Text.AlignVCenter
            }
            Text {
                visible: root.description.length > 0
                Layout.fillWidth: true
                text: root.description
                wrapMode: Text.Wrap
                color: root.__t.colorTextDescription
                font.pixelSize: root.__t.fontSize
                lineHeightMode: Text.FixedHeight
                lineHeight: Math.round(root.__t.fontSize * root.__t.lineHeight)
            }
        }
    }
}
