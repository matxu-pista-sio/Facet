// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// The avatar / title / description block of a ListItem (List.Item.Meta).
//
//     ListItemMeta {
//         avatar: Avatar { icon: "UserOutlined" }
//         title: "Ant Design Title 1"
//         description: "Ant Design, a design language for background applications"
//     }
import QtQuick
import Facet.Ant

Item {
    id: meta

    property Item avatar: null
    property string title
    property string description

    readonly property AntToken __t: Ant.token
    readonly property real __avatarWidth: avatar ? avatar.implicitWidth + __t.padding : 0

    width: parent ? parent.width : implicitWidth
    implicitWidth: __avatarWidth + Math.max(titleText.implicitWidth, descriptionText.implicitWidth)
    implicitHeight: Math.max(avatar ? avatar.implicitHeight : 0,
                             (titleText.visible ? titleText.implicitHeight : 0)
                             + (titleText.visible && descriptionText.visible ? __t.marginXXS : 0)
                             + (descriptionText.visible ? descriptionText.implicitHeight : 0))

    // avatarMarginRight 16; aligned to the top.
    Item {
        id: avatarHolder
        width: meta.avatar ? meta.avatar.implicitWidth : 0
        height: meta.avatar ? meta.avatar.implicitHeight : 0
        Component.onCompleted: meta.__placeAvatar()
    }
    function __placeAvatar() {
        if (meta.avatar)
            meta.avatar.parent = avatarHolder
    }
    onAvatarChanged: __placeAvatar()

    // Title: colorText, fontSize, margin-bottom 4 (marginXXS).
    Text {
        id: titleText
        visible: meta.title.length > 0
        x: meta.__avatarWidth
        width: meta.width - x
        text: meta.title
        font.pixelSize: meta.__t.fontSize
        font.weight: Font.Medium
        lineHeightMode: Text.FixedHeight
        lineHeight: meta.__t.fontHeight
        color: meta.__t.colorText
        elide: Text.ElideRight
    }
    // Description: colorTextDescription.
    Text {
        id: descriptionText
        visible: meta.description.length > 0
        x: meta.__avatarWidth
        y: titleText.visible ? titleText.implicitHeight + meta.__t.marginXXS : 0
        width: meta.width - x
        text: meta.description
        font.pixelSize: meta.__t.fontSize
        lineHeightMode: Text.FixedHeight
        lineHeight: meta.__t.fontHeight
        color: meta.__t.colorTextDescription
        wrapMode: Text.Wrap
    }
}
