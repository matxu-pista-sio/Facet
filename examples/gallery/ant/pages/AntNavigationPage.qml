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
        id: editableTabsExample
        title: "Tabs: editable cards"
        description: "TabBar { editable: true } is antd's editable-card type: tabs get a close button (closable: "
                   + "false keeps one) and the bar ends with an add button. closeRequested() and addRequested() "
                   + "let the application change its tabs; Delete or Backspace closes the focused tab."

        ColumnLayout {
            width: editableTabsExample.flow.width
            spacing: 24

            ListModel {
                id: editableTabs
                property int next: 4
                ListElement { title: "Tab 1"; fixed: false }
                ListElement { title: "Tab 2"; fixed: false }
                ListElement { title: "Tab 3"; fixed: true }
            }
            TabBar {
                id: editableBar
                Layout.fillWidth: true
                editable: true
                onAddRequested: {
                    editableTabs.append({ title: "New Tab " + editableTabs.next++, fixed: false })
                    currentIndex = editableTabs.count - 1
                }
                Repeater {
                    model: editableTabs
                    delegate: TabButton {
                        required property int index
                        required property string title
                        required property bool fixed
                        text: title
                        closable: !fixed
                        onCloseRequested: editableTabs.remove(index)
                    }
                }
            }
            TabBar {
                Layout.fillWidth: true
                editable: true
                Ant.size: Ant.Small
                TabButton { text: "Small"; icon.name: "AppleOutlined" }
                TabButton { text: "Tab 2" }
            }
            TabBar {
                Layout.fillWidth: true
                editable: true
                hideAdd: true
                Ant.size: Ant.Large
                TabButton { text: "Large" }
                TabButton { text: "No add button" }
            }
        }
    }

    readonly property var menuItems: [
        { key: "sub1", label: "Navigation One", icon: "MailOutlined", children: [
            { key: "g1", label: "Item 1", type: "group", children: [
                { key: "1", label: "Option 1" },
                { key: "2", label: "Option 2" } ] },
            { key: "g2", label: "Item 2", type: "group", children: [
                { key: "3", label: "Option 3" },
                { key: "4", label: "Option 4" } ] } ] },
        { key: "sub2", label: "Navigation Two", icon: "AppstoreOutlined", children: [
            { key: "5", label: "Option 5" },
            { key: "6", label: "Option 6" },
            { key: "sub3", label: "Submenu", children: [
                { key: "7", label: "Option 7" },
                { key: "8", label: "Option 8" } ] } ] },
        { type: "divider" },
        { key: "sub4", label: "Navigation Three", icon: "SettingOutlined", children: [
            { key: "9", label: "Option 9" },
            { key: "10", label: "Option 10" } ] },
        { key: "grp", label: "Group", type: "group", children: [
            { key: "13", label: "Option 13" },
            { key: "14", label: "Option 14", danger: true } ] }
    ]

    AntExample {
        title: "NavMenu: inline"
        description: "antd Menu for sidebars. Submenus expand in place (openKeys); the selected item has the "
                   + "colorPrimary text on controlItemBgActive. menuTheme: \"dark\" gives the #001529 dark menu."

        NavMenu {
            width: 256
            items: page.menuItems
            selectedKeys: ["1"]
            openKeys: ["sub1"]
        }
        NavMenu {
            width: 256
            menuTheme: "dark"
            items: page.menuItems
            selectedKeys: ["5"]
            openKeys: ["sub2", "sub3"]
        }
        Column {
            spacing: 12
            Button {
                text: collapsedMenu.inlineCollapsed ? "Expand" : "Collapse"
                icon.name: collapsedMenu.inlineCollapsed ? "MenuUnfoldOutlined" : "MenuFoldOutlined"
                Ant.type: Ant.Primary
                onClicked: collapsedMenu.inlineCollapsed = !collapsedMenu.inlineCollapsed
            }
            NavMenu {
                id: collapsedMenu
                width: implicitWidth
                inlineCollapsed: true
                menuTheme: "dark"
                selectedKeys: ["1"]
                items: [
                    { key: "1", label: "Option 1", icon: "PieChartOutlined" },
                    { key: "2", label: "Option 2", icon: "DesktopOutlined" },
                    { key: "3", label: "Option 3", icon: "ContainerOutlined" },
                    { key: "sub1", label: "Navigation One", icon: "MailOutlined", children: [
                        { key: "5", label: "Option 5" },
                        { key: "6", label: "Option 6" } ] },
                    { key: "sub2", label: "Navigation Two", icon: "AppstoreOutlined", children: [
                        { key: "9", label: "Option 9" },
                        { key: "10", label: "Option 10" } ] }
                ]
            }
        }
    }

    AntExample {
        id: horizontalExample
        title: "NavMenu: horizontal and vertical"
        description: "Header menus underline the selected item; hover a submenu to open its popup. "
                   + "mode: NavMenu.Vertical opens submenus to the right."

        ColumnLayout {
            width: horizontalExample.flow.width
            spacing: 24
            NavMenu {
                Layout.fillWidth: true
                mode: NavMenu.Horizontal
                selectedKeys: ["mail"]
                items: [
                    { key: "mail", label: "Navigation One", icon: "MailOutlined" },
                    { key: "app", label: "Navigation Two", icon: "AppstoreOutlined", disabled: true },
                    { key: "sub", label: "Navigation Three - Submenu", icon: "SettingOutlined", children: page.menuItems[0].children },
                    { key: "alipay", label: "Navigation Four - Link" }
                ]
            }
            NavMenu {
                Layout.fillWidth: true
                mode: NavMenu.Horizontal
                menuTheme: "dark"
                selectedKeys: ["2"]
                items: [
                    { key: "1", label: "nav 1" },
                    { key: "2", label: "nav 2" },
                    { key: "3", label: "nav 3" }
                ]
            }
            NavMenu {
                Layout.preferredWidth: 256
                mode: NavMenu.Vertical
                items: page.menuItems
                selectedKeys: ["9"]
            }
        }
    }

    AntExample {
        title: "Breadcrumb"
        description: "Items are links on hover; the last item is the current page."

        Column {
            spacing: 16
            Breadcrumb {
                items: ["Home", "Application Center", "Application List", "An Application"]
            }
            Breadcrumb {
                items: [ { title: "", icon: "HomeOutlined" }, { title: "Application List", icon: "UserOutlined" }, "Application" ]
            }
            Breadcrumb {
                separator: ">"
                items: ["Location", "Application Center", "Application List"]
            }
        }
    }

    AntExample {
        title: "Pagination"
        description: "Jumpers turn into double arrows on hover. simple: true, Ant.size: Ant.Small and enabled: false "
                   + "give the other looks. Above 50 items the \"10 / page\" size changer shows by default."

        Column {
            spacing: 20
            Pagination { total: 50 }
            Pagination { total: 500; current: 6 }
            Pagination { total: 500; current: 6; Ant.size: Ant.Small }
            Pagination { total: 50; current: 2; simple: true }
            Pagination { total: 500; current: 6; enabled: false }
        }
    }

    AntExample {
        id: pagerExtras
        title: "Pagination: size changer, quick jumper and total"
        description: "showSizeChanger, showQuickJumper and showTotal (a function of the total and the page's item "
                   + "range) add antd's options; align places the pager in a wider row."

        Column {
            width: pagerExtras.flow.width
            spacing: 20
            Pagination {
                total: 85
                showSizeChanger: true
                showQuickJumper: true
                showTotal: total => `Total ${total} items`
            }
            Pagination {
                total: 85
                pageSize: 20
                showTotal: (total, range) => `${range[0]}-${range[1]} of ${total} items`
            }
            Pagination {
                total: 50
                Ant.size: Ant.Small
                showSizeChanger: true
                showQuickJumper: true
                showTotal: total => `Total ${total} items`
            }
            Pagination {
                total: 50
                Ant.size: Ant.Large
                showSizeChanger: true
                showQuickJumper: true
            }
            Pagination { total: 50; enabled: false; showSizeChanger: true; showQuickJumper: true }
            Pagination { width: parent.width; total: 50; align: "center" }
            Pagination { width: parent.width; total: 50; align: "end" }
        }
    }

    AntExample {
        id: stepsExample
        title: "Steps"
        description: "Finished steps show a check, the current one is solid colorPrimary. Vertical, small, "
                   + "dot and error variants."

        ColumnLayout {
            width: stepsExample.flow.width
            spacing: 32

            Steps {
                Layout.fillWidth: true
                current: 1
                items: [
                    { title: "Finished", description: "This is a description." },
                    { title: "In Progress", subTitle: "Left 00:00:08", description: "This is a description." },
                    { title: "Waiting", description: "This is a description." }
                ]
            }
            Steps {
                Layout.fillWidth: true
                Ant.size: Ant.Small
                current: 1
                items: [ { title: "Finished" }, { title: "In Progress" }, { title: "Waiting" } ]
            }
            Steps {
                Layout.fillWidth: true
                current: 1
                status: "error"
                items: [
                    { title: "Finished", description: "This is a description." },
                    { title: "In Process", description: "This is a description." },
                    { title: "Waiting", description: "This is a description." }
                ]
            }
            Steps {
                Layout.fillWidth: true
                progressDot: true
                current: 1
                items: [
                    { title: "Finished", description: "This is a description." },
                    { title: "In Progress", description: "This is a description." },
                    { title: "Waiting", description: "This is a description." }
                ]
            }
            RowLayout {
                spacing: 48
                Steps {
                    Layout.preferredWidth: 280
                    orientation: Qt.Vertical
                    current: 1
                    clickable: true
                    items: [
                        { title: "Finished", description: "This is a description." },
                        { title: "In Progress", description: "This is a description." },
                        { title: "Waiting", description: "This is a description." }
                    ]
                }
                Steps {
                    Layout.preferredWidth: 280
                    orientation: Qt.Vertical
                    Ant.size: Ant.Small
                    current: 2
                    items: [
                        { title: "Login", icon: "UserOutlined" },
                        { title: "Verification", icon: "SolutionOutlined" },
                        { title: "Pay", icon: "LoadingOutlined" },
                        { title: "Done", icon: "SmileOutlined" }
                    ]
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
