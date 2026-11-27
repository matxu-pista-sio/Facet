// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint Breadcrumbs: the path to the current page.
//
//     Breadcrumbs {
//         model: [ { text: "All files", icon: "folder-close" },
//                  { text: "Users" },
//                  { text: "Janet", disabled: true },
//                  { text: "image.jpg", icon: "document", current: true } ]
//         onClicked: index => navigateTo(index)
//     }
//
// Items can also be plain strings; the last one is then the current page.
// Spec section 23.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

Row {
    id: root

    // Strings, or { text, icon, current, disabled } objects.
    property var model: []
    signal clicked(int index)

    readonly property ThemeTokens __t: Tokens.of(Blueprint.dark)
    readonly property int __count: model ? model.length : 0

    function __item(i: int): var {
        const o = root.model[i]
        if (typeof o === "object")
            return o
        return { text: String(o), current: i === root.__count - 1 }
    }

    height: 30

    Repeater {
        model: root.__count
        delegate: Row {
            id: entry
            required property int index
            readonly property var item: root.__item(index)
            anchors.verticalCenter: parent.verticalCenter

            T.AbstractButton {
                id: crumb
                readonly property bool current: !!entry.item.current
                anchors.verticalCenter: parent.verticalCenter
                enabled: !entry.item.disabled
                hoverEnabled: !current
                focusPolicy: current ? Qt.NoFocus : Qt.TabFocus
                implicitWidth: crumbRow.implicitWidth
                implicitHeight: 30
                onClicked: root.clicked(entry.index)

                readonly property color __color: !enabled ? root.__t.textDisabled
                                               : current ? root.__t.text
                                               : hovered ? root.__t.link : root.__t.textMuted

                contentItem: Item {
                    Row {
                        id: crumbRow
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 4
                        Icon {
                            visible: entry.item.icon !== undefined && entry.item.icon.length > 0
                            anchors.verticalCenter: parent.verticalCenter
                            name: entry.item.icon !== undefined ? entry.item.icon : ""
                            color: crumb.__color
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: entry.item.text !== undefined ? entry.item.text : ""
                            font.pixelSize: Tokens.fontSizeLarge
                            font.weight: crumb.current ? Font.DemiBold : Font.Normal
                            color: crumb.__color
                        }
                    }
                }
                background: Item {
                    FocusRing {
                        visible: crumb.visualFocus
                        targetRadius: Tokens.radius
                        border.color: root.__t.focus
                    }
                }
            }

            // Separator, with a 4px margin on each side.
            Item {
                visible: entry.index < root.__count - 1
                anchors.verticalCenter: parent.verticalCenter
                implicitWidth: Tokens.iconSize + 8
                implicitHeight: Tokens.iconSize
                Icon {
                    anchors.centerIn: parent
                    name: "chevron-right"
                    color: root.__t.icon
                }
            }
        }
    }
}
