// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The Ant Design gallery. The root holds the theme seed (dark, compact,
// primary color, border radius); every page and popup inherits it.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Facet.Ant
import Facet.Gallery

Page {
    id: root

    property string page
    property string themeName: "system"
    property bool bare
    readonly property string currentPage: page.length > 0 ? page : "Buttons"

    readonly property var pages: [
        { name: "Buttons", icon: "AppstoreOutlined" },
        { name: "Inputs", icon: "EditOutlined" },
        { name: "Select", icon: "DownSquareOutlined" },
        { name: "Dates", icon: "CalendarOutlined" },
        { name: "Color", icon: "FormatPainterOutlined" },
        { name: "Selection", icon: "CheckSquareOutlined" },
        { name: "Navigation", icon: "CompassOutlined" },
        { name: "Overlays", icon: "BlockOutlined" },
        { name: "Display", icon: "IdcardOutlined" },
        { name: "Feedback", icon: "NotificationOutlined" },
        { name: "Data", icon: "TableOutlined" },
        { name: "Icons", icon: "SmileOutlined" },
        { name: "Theme", icon: "BgColorsOutlined" }
    ]

    Ant.theme: themeName === "dark" ? Ant.Dark : themeName === "light" ? Ant.Light : Ant.System

    // Popups live in the window's overlay and inherit from the window, so
    // mirror the seed there. An app would set these on its ApplicationWindow.
    Binding { target: root.Window.window ? root.Window.window.Ant : null; property: "theme"; value: root.Ant.theme }
    Binding { target: root.Window.window ? root.Window.window.Ant : null; property: "compact"; value: root.Ant.compact }
    Binding { target: root.Window.window ? root.Window.window.Ant : null; property: "primaryColor"; value: root.Ant.primaryColor }
    Binding { target: root.Window.window ? root.Window.window.Ant : null; property: "borderRadius"; value: root.Ant.borderRadius }

    background: Rectangle { color: root.Ant.token.colorBgLayout }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        Rectangle {
            visible: !root.bare
            Layout.fillHeight: true
            Layout.preferredWidth: 220
            color: root.Ant.token.colorBgContainer

            Rectangle {
                anchors.right: parent.right
                width: root.Ant.token.lineWidth
                height: parent.height
                color: root.Ant.token.colorSplit
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 8
                spacing: 4

                RowLayout {
                    Layout.margins: 12
                    Layout.bottomMargin: 16
                    spacing: 8
                    Icon { name: "AntDesignOutlined"; size: 22; color: root.Ant.token.colorPrimary }
                    Label { text: "Facet"; font.pixelSize: 18; font.weight: Font.DemiBold }
                    Label { text: "Ant Design"; color: root.Ant.token.colorTextSecondary }
                }

                Repeater {
                    model: root.pages
                    // antd inline menu item: 40px, radius LG, selected = primary bg + text.
                    delegate: Rectangle {
                        id: item
                        required property var modelData
                        readonly property bool selected: root.currentPage === modelData.name
                        Layout.fillWidth: true
                        implicitHeight: 40
                        radius: root.Ant.token.borderRadiusLG
                        color: selected ? root.Ant.token.colorPrimaryBg
                             : area.containsMouse ? root.Ant.token.colorBgTextHover : "transparent"
                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 16
                            spacing: 10
                            Icon {
                                name: item.modelData.icon
                                color: item.selected ? root.Ant.token.colorPrimary : root.Ant.token.colorText
                            }
                            Label {
                                Layout.fillWidth: true
                                text: item.modelData.name
                                color: item.selected ? root.Ant.token.colorPrimary : root.Ant.token.colorText
                            }
                        }
                        MouseArea {
                            id: area
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.page = item.modelData.name
                        }
                    }
                }

                Item { Layout.fillHeight: true }

                Button {
                    Layout.fillWidth: true
                    Layout.margins: 8
                    text: "Blueprint gallery"
                    icon.name: "SwapOutlined"
                    onClicked: GalleryApp.switchDesign("blueprint", root.Ant.dark ? "dark" : "light")
                }
                Switch {
                    Layout.margins: 8
                    Layout.topMargin: 0
                    text: "Dark theme"
                    checked: root.Ant.dark
                    onToggled: root.themeName = checked ? "dark" : "light"
                }
            }
        }

        Loader {
            Layout.fillWidth: true
            Layout.fillHeight: true
            source: Qt.resolvedUrl("pages/Ant" + root.currentPage + "Page.qml")
        }
    }
}
