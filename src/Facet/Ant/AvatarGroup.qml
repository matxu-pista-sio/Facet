// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Avatar.Group: overlapping avatars, optionally capped with "+N".
//
//     AvatarGroup {
//         maxCount: 2
//         Avatar { text: "A"; color: "#fde3cf"; textColor: "#f56a00" }
//         Avatar { text: "K"; color: "#87d068" }
//         Avatar { icon: "UserOutlined"; color: "#1677ff" }
//     }
//     AvatarGroup { Ant.size: Ant.Large; Avatar { text: "A" } Avatar { text: "B" } }
//
// Avatars overlap by marginXS (8px) and get a colorBorderBg ring. With
// `maxCount`, the rest collapse into a "+N" avatar (maxColor / maxTextColor).
// Ant.size on the group sizes every avatar in it.
pragma ComponentBehavior: Bound
import QtQuick
import Facet.Ant

Item {
    id: root

    property int maxCount: -1
    property color maxColor: __t.colorTextPlaceholder
    property color maxTextColor: __t.colorTextLightSolid
    default property alias avatars: row.data

    readonly property AntToken __t: Ant.token
    readonly property int __count: row.children.length
    readonly property int __hidden: maxCount >= 0 ? Math.max(0, __count - maxCount) : 0

    implicitWidth: row.implicitWidth + (more.visible ? more.implicitWidth + row.spacing : 0)
    implicitHeight: Math.max(row.implicitHeight, more.visible ? more.implicitHeight : 0)

    function __update() {
        for (let i = 0; i < row.children.length; ++i) {
            const child = row.children[i]
            child.visible = root.maxCount < 0 || i < root.maxCount
            const avatar = child as Avatar
            if (avatar)
                avatar.borderColor = root.__t.colorBorderBg
        }
    }

    onMaxCountChanged: __update()

    Connections {
        target: root.Ant
        function onTokenChanged() { root.__update() }
    }

    Row {
        id: row
        spacing: -root.__t.marginXS
        onChildrenChanged: root.__update()
    }

    Avatar {
        id: more
        x: row.implicitWidth + row.spacing
        visible: root.__hidden > 0
        text: "+" + root.__hidden
        color: root.maxColor
        textColor: root.maxTextColor
        borderColor: root.__t.colorBorderBg
    }
}
