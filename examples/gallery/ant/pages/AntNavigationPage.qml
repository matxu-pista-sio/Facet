// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Facet.Ant
import Facet.Gallery

AntGalleryPage {
    id: page
    title: "Navigation"
    description: "TabBar and TabButton as antd Tabs, ToolBar as a light Layout header, ItemDelegate as a menu row, "
               + "ScrollView with quiet overlay scrollbars and SplitView with the Splitter bar."

    AntExample {
        id: tabsExample
        title: "Tabs"
        description: "The 2px ink bar slides to the selected tab. TabBar { card: true } gives antd's card type; "
                   + "Ant.size gives small and large tabs."

        ColumnLayout {
            width: tabsExample.flow.width
            spacing: 24

            TabBar {
                Layout.fillWidth: true
                currentIndex: 1
                TabButton { text: "Tab 1" }
                TabButton { text: "Tab 2" }
                TabButton { text: "Tab 3" }
                TabButton { text: "Disabled"; enabled: false }
            }
            TabBar {
                Layout.fillWidth: true
                TabButton { text: "Apple"; icon.name: "AppleOutlined" }
                TabButton { text: "Android"; icon.name: "AndroidOutlined" }
                TabButton { text: "Windows"; icon.name: "WindowsOutlined" }
            }
            TabBar {
                Layout.fillWidth: true
                card: true
                currentIndex: 0
                TabButton { text: "Tab 1" }
                TabButton { text: "Tab 2" }
                TabButton { text: "Tab 3" }
            }
            RowLayout {
                spacing: 32
                Repeater {
                    model: [Ant.Small, Ant.Middle, Ant.Large]
                    delegate: TabBar {
                        required property int modelData
                        Ant.size: modelData
                        TabButton { text: "Small" }
                        TabButton { text: "Middle" }
                        TabButton { text: "Large" }
                    }
                }
            }
        }
    }

    AntExample {
        id: toolbarExample
        title: "ToolBar"
        description: "A light Layout header: colorBgContainer, controlHeight × 2 high, ToolButtons and a ToolSeparator."

        ToolBar {
            width: toolbarExample.flow.width
            RowLayout {
                anchors.fill: parent
                spacing: 4
                ToolButton { icon.name: "MenuFoldOutlined" }
                Label {
                    text: "Facet Admin"
                    font.pixelSize: 16
                    font.weight: Font.DemiBold
                }
                ToolSeparator { }
                ToolButton { text: "Dashboard"; icon.name: "DashboardOutlined" }
                ToolButton { text: "Reports"; icon.name: "BarChartOutlined" }
                Item { Layout.fillWidth: true }
                ToolButton { icon.name: "SearchOutlined" }
                ToolButton { icon.name: "BellOutlined" }
                ToolButton { icon.name: "UserOutlined" }
            }
        }
    }

    AntExample {
        title: "ItemDelegate"
        description: "Rows in the antd menu-item look; highlighted is the selected row and Ant.danger a danger row."

        Rectangle {
            width: 260
            height: delegates.implicitHeight + 8
            radius: page.Ant.token.borderRadiusLG
            color: page.Ant.token.colorBgContainer
            border.width: page.Ant.token.lineWidth
            border.color: page.Ant.token.colorSplit

            Column {
                id: delegates
                y: 4
                width: parent.width
                ItemDelegate { width: parent.width; text: "Dashboard"; icon.name: "DashboardOutlined" }
                ItemDelegate { width: parent.width; text: "Documents"; icon.name: "FileOutlined"; highlighted: true }
                ItemDelegate { width: parent.width; text: "Team"; icon.name: "TeamOutlined" }
                ItemDelegate { width: parent.width; text: "Archived"; icon.name: "InboxOutlined"; enabled: false }
                ItemDelegate { width: parent.width; text: "Delete"; icon.name: "DeleteOutlined"; Ant.danger: true }
            }
        }
    }

    AntExample {
        id: scrollExample
        title: "ScrollView and SplitView"
        description: "Overlay scrollbars appear while scrolling or hovered; the SplitView bar highlights on hover."

        SplitView {
            width: scrollExample.flow.width
            height: 200

            ScrollView {
                id: scroll
                SplitView.preferredWidth: 320
                clip: true
                ScrollBar.vertical.policy: ScrollBar.AlwaysOn

                Column {
                    width: scroll.availableWidth
                    Repeater {
                        model: 20
                        delegate: Label {
                            required property int index
                            leftPadding: 16
                            height: 28
                            verticalAlignment: Text.AlignVCenter
                            text: "Racing car sprays burning fuel into crowd. #" + (index + 1)
                        }
                    }
                }
            }
            Rectangle {
                color: page.Ant.token.colorFillQuaternary
                Label {
                    anchors.centerIn: parent
                    text: "Drag the bar"
                    color: page.Ant.token.colorTextSecondary
                }
            }
        }
    }
}
