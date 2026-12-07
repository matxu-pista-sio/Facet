// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// antd List: rows of ListItems with split lines, an optional header and
// footer, and a bordered variant.
//
//     List {
//         header: "Header"
//         footer: "Footer"
//         bordered: true
//         model: ["Racing car sprays burning fuel into crowd.", "Japanese princess to wed commoner."]
//         delegate: ListItem {
//             required property string modelData
//             text: modelData
//         }
//     }
//     List {
//         ListItem {
//             actions: [ Label { text: "edit" }, Label { text: "more" } ]
//             ListItemMeta { title: "Ant Design"; description: "A design language" }
//         }
//     }
//
// size: "default", "small" or "large" (Ant.size by default). antd 6.6
// deprecates List in favor of Listy; this follows the classic List look.
import QtQuick
import Facet.Ant

Item {
    id: root

    property string header
    property string footer
    property bool bordered: false
    property bool split: true
    property string size: Ant.size === Ant.Small ? "small" : Ant.size === Ant.Large ? "large" : "default"
    property alias model: repeater.model
    property alias delegate: repeater.delegate
    property string emptyText: qsTr("No data")
    default property alias items: column.data

    readonly property bool __isAntList: true
    readonly property AntToken __t: Ant.token
    // itemPadding 12 0, small 8 0, large 16 0; bordered: 12 24, small 8 16, large 16 24.
    readonly property real __padV: size === "small" ? __t.paddingContentVerticalSM
                                 : size === "large" ? __t.paddingContentVerticalLG : __t.paddingContentVertical
    readonly property real __padH: !bordered ? 0
                                 : size === "small" ? __t.paddingContentHorizontal : __t.paddingContentHorizontalLG
    readonly property bool __hasFooter: footer.length > 0
    readonly property int __itemCount: {
        let n = 0
        for (const child of column.children) {
            if (child.__isAntListItem === true)
                ++n
        }
        return n
    }

    implicitWidth: 320
    implicitHeight: (bordered ? 2 * __t.lineWidth : 0) + headerItem.height + column.height
                    + (__itemCount === 0 ? empty.height : 0) + footerItem.height

    Rectangle {
        visible: root.bordered
        anchors.fill: parent
        radius: root.__t.borderRadiusLG
        color: "transparent"
        border.width: root.__t.lineWidth
        border.color: root.__t.colorBorder
        z: 1
    }

    Column {
        x: root.bordered ? root.__t.lineWidth : 0
        y: x
        width: parent.width - 2 * x

        Item {
            id: headerItem
            visible: root.header.length > 0
            width: parent.width
            height: visible ? 2 * root.__padV + root.__t.fontHeight + (root.split ? root.__t.lineWidth : 0) : 0
            Text {
                x: root.__padH
                y: root.__padV
                width: parent.width - 2 * root.__padH
                height: root.__t.fontHeight
                verticalAlignment: Text.AlignVCenter
                text: root.header
                font.pixelSize: root.__t.fontSize
                color: root.__t.colorText
                elide: Text.ElideRight
            }
            Rectangle {
                visible: root.split
                anchors.bottom: parent.bottom
                width: parent.width
                height: root.__t.lineWidth
                color: root.__t.colorSplit
            }
        }

        Column {
            id: column
            width: parent.width
            Repeater {
                id: repeater
            }
        }

        DataEmpty {
            id: empty
            visible: root.__itemCount === 0
            width: parent.width
            height: visible ? implicitHeight : 0
            token: root.__t
            description: root.emptyText
        }

        Item {
            id: footerItem
            visible: root.__hasFooter
            width: parent.width
            height: visible ? 2 * root.__padV + root.__t.fontHeight : 0
            Text {
                x: root.__padH
                y: root.__padV
                width: parent.width - 2 * root.__padH
                height: root.__t.fontHeight
                verticalAlignment: Text.AlignVCenter
                text: root.footer
                font.pixelSize: root.__t.fontSize
                color: root.__t.colorText
                elide: Text.ElideRight
            }
        }
    }
}
