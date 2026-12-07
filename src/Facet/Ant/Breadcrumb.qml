// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// antd Breadcrumb (breadcrumb/style): items in colorTextDescription separated
// by "/" with 8px on each side; the last item is colorText. Earlier items are
// links: on hover they turn colorText over a colorBgTextHover pill
// (borderRadiusSM, 4px padding that does not shift the text).
//
//     Breadcrumb {
//         items: [ { title: "Home", icon: "HomeOutlined" }, "Application Center", "Application List", "An Application" ]
//         onClicked: index => console.log("go to", index)
//     }
//     Breadcrumb { items: ["Home", "Settings"]; separator: ">" }
//
// Items are strings or { title, icon, disabled }. Set `interactive: false`
// for plain text items with no hover.
pragma ComponentBehavior: Bound
import QtQuick
import Facet.Ant

Item {
    id: root

    property var items: []
    property string separator: "/"
    property bool interactive: true

    signal clicked(int index)

    readonly property AntToken __t: Ant.token

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    Row {
        id: row

        Repeater {
            model: root.items

            delegate: Row {
                id: crumb

                required property var modelData
                required property int index

                readonly property bool last: index === root.items.length - 1
                readonly property bool isObject: typeof modelData === "object" && modelData !== null
                readonly property string title: isObject ? (modelData.title ?? "") : String(modelData)
                readonly property string iconName: isObject ? (modelData.icon ?? "") : ""
                readonly property bool disabled: isObject && modelData.disabled === true
                readonly property bool link: root.interactive && !last && !disabled
                readonly property color textColor: disabled ? root.__t.colorTextDisabled
                    : last ? root.__t.colorText
                    : link && area.containsMouse ? root.__t.colorText : root.__t.colorTextDescription

                Item {
                    implicitWidth: content.implicitWidth
                    implicitHeight: root.__t.fontHeight

                    // The hover pill: padding 0 4px with marginInline -4px.
                    Rectangle {
                        anchors.fill: parent
                        anchors.leftMargin: -root.__t.paddingXXS
                        anchors.rightMargin: -root.__t.paddingXXS
                        radius: root.__t.borderRadiusSM
                        color: crumb.link && area.containsMouse ? root.__t.colorBgTextHover : "transparent"

                        Behavior on color {
                            ColorAnimation { duration: root.__t.motionDurationMid }
                        }
                    }

                    Row {
                        id: content
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: root.__t.marginXXS

                        Icon {
                            visible: crumb.iconName.length > 0
                            anchors.verticalCenter: parent.verticalCenter
                            name: crumb.iconName
                            size: root.__t.fontSize
                            color: crumb.textColor
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: crumb.title
                            font.pixelSize: root.__t.fontSize
                            color: crumb.textColor

                            Behavior on color {
                                ColorAnimation { duration: root.__t.motionDurationMid }
                            }
                        }
                    }

                    MouseArea {
                        id: area
                        anchors.fill: parent
                        anchors.leftMargin: -root.__t.paddingXXS
                        anchors.rightMargin: -root.__t.paddingXXS
                        enabled: crumb.link
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.clicked(crumb.index)
                    }
                }

                Text {
                    visible: !crumb.last
                    height: root.__t.fontHeight
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: root.__t.marginXS
                    rightPadding: root.__t.marginXS
                    text: root.separator
                    font.pixelSize: root.__t.fontSize
                    color: root.__t.colorTextDescription
                }
            }
        }
    }
}
