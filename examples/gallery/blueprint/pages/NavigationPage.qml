// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Facet.Blueprint
import Facet.Gallery

GalleryPage {
    id: page
    title: "Navigation"
    description: "TabBar and TabButton as Blueprint Tabs, ToolBar as a Blueprint Navbar, MenuBar, "
               + "ItemDelegate and SwipeDelegate rows, PanelStack and StackView, ScrollView with the quiet "
               + "overlay scrollbar, and SplitView."

    Example {
        title: "Tabs"
        description: "The 3px indicator slides to the selected tab. Blueprint.size: Blueprint.Large gives large tabs."
        flow.width: page.width - 104

        ColumnLayout {
            spacing: 16
            TabBar {
                TabButton { text: "Overview" }
                TabButton { text: "Files"; icon.name: "folder-close" }
                TabButton { text: "Settings"; icon.name: "cog" }
                TabButton { text: "Archived"; enabled: false }
            }
            TabBar {
                Blueprint.size: Blueprint.Large
                currentIndex: 1
                TabButton { text: "Mercury" }
                TabButton { text: "Venus" }
                TabButton { text: "Earth" }
            }
        }
    }

    Example {
        title: "ToolBar (Navbar)"
        description: "50px high on the surface color at elevation 1, with minimal ToolButtons and a ToolSeparator divider."
        flow.width: page.width - 104

        ToolBar {
            width: parent.width
            RowLayout {
                anchors.fill: parent
                spacing: 4
                Label {
                    text: "Blueprint"
                    font.pixelSize: 16
                    Layout.rightMargin: 12
                }
                ToolSeparator { }
                ToolButton { text: "Home"; icon.name: "home" }
                ToolButton { text: "Files"; icon.name: "document" }
                Item { Layout.fillWidth: true }
                ToolButton { icon.name: "search" }
                ToolButton { icon.name: "notifications" }
                ToolSeparator { }
                ToolButton { icon.name: "user" }
                ToolButton { icon.name: "cog" }
            }
        }
    }

    Example {
        title: "MenuBar"
        flow.width: page.width - 104

        MenuBar {
            width: parent.width
            Menu {
                title: "File"
                MenuItem { text: "New"; icon.name: "new-object" }
                MenuItem { text: "Open…"; icon.name: "folder-open" }
                MenuSeparator { }
                MenuItem { text: "Quit" }
            }
            Menu {
                title: "Edit"
                MenuItem { text: "Copy"; icon.name: "duplicate" }
                MenuItem { text: "Paste"; icon.name: "clipboard" }
            }
            Menu {
                title: "View"
                MenuItem { text: "Zoom in"; icon.name: "zoom-in" }
                MenuItem { text: "Zoom out"; icon.name: "zoom-out" }
                MenuItem { text: "Full screen"; icon.name: "fullscreen"; checkable: true }
            }
        }
    }

    Example {
        title: "ItemDelegate"
        description: "Rows in the menu-item look. highlighted is the active row; Blueprint.intent colors a row."
        flow.width: page.width - 104

        Frame {
            width: 260
            padding: 4
            Column {
                width: parent.width
                ItemDelegate { width: parent.width; text: "Dashboard"; icon.name: "dashboard" }
                ItemDelegate { width: parent.width; text: "Documents"; icon.name: "document"; highlighted: true }
                ItemDelegate { width: parent.width; text: "Layers"; icon.name: "layers" }
                ItemDelegate { width: parent.width; text: "Starred"; icon.name: "star"; enabled: false }
                ItemDelegate { width: parent.width; text: "Trash"; icon.name: "trash"; Blueprint.intent: Blueprint.Danger }
            }
        }
    }

    Example {
        title: "SwipeDelegate"
        description: "Opaque menu-item rows; swipe one to the left to reveal its action."
        flow.width: page.width - 104

        Frame {
            width: 300
            padding: 4
            Column {
                width: parent.width
                Repeater {
                    model: [
                        { text: "Inbox", icon: "inbox" },
                        { text: "Drafts", icon: "document" },
                        { text: "Archive", icon: "archive" }
                    ]
                    delegate: SwipeDelegate {
                        id: swipeRow
                        required property var modelData
                        width: parent.width
                        text: modelData.text
                        icon.name: modelData.icon
                        swipe.right: Rectangle {
                            width: 80
                            height: parent.height
                            anchors.right: parent.right
                            color: Colors.red3
                            Label {
                                anchors.centerIn: parent
                                text: "Delete"
                                color: "white"
                            }
                            TapHandler { onTapped: swipeRow.swipe.close() }
                        }
                    }
                }
            }
        }
    }

    Example {
        title: "PanelStack and StackView"
        description: "PanelStack adds Blueprint's panel header: the title and a back button to the previous panel. "
                   + "StackView pages slide and fade the same way: 400 ms, the page below moves half a width."
        flow.width: page.width - 104

        Frame {
            width: 320
            height: 200
            padding: 0
            PanelStack {
                id: panels
                anchors.fill: parent
                initialTitle: "Settings"
                initialPanel: settingsPanel
                Component.onCompleted: push(networkPanel, { }, "Network", StackView.Immediate)
            }
        }

        Component {
            id: settingsPanel
            Item {
                ColumnLayout {
                    x: 16
                    y: 16
                    spacing: 8
                    Label { text: "General settings" }
                    Button {
                        text: "Network"
                        Blueprint.rightIcon: "chevron-right"
                        onClicked: panels.push(networkPanel, { }, "Network")
                    }
                }
            }
        }

        Component {
            id: networkPanel
            Item {
                ColumnLayout {
                    x: 16
                    y: 16
                    spacing: 8
                    Switch { text: "Wi-Fi"; checked: true }
                    Switch { text: "Bluetooth" }
                    Button {
                        text: "Advanced"
                        Blueprint.rightIcon: "chevron-right"
                        onClicked: panels.push(advancedPanel, { }, "Advanced")
                    }
                }
            }
        }

        Component {
            id: advancedPanel
            Item {
                Label { x: 16; y: 16; text: "Proxy, DNS and VPN" }
            }
        }

        Frame {
            width: 320
            height: 160
            padding: 0
            StackView {
                id: stack
                anchors.fill: parent
                clip: true
                initialItem: stackPage
            }
        }

        Component {
            id: stackPage
            Pane {
                id: stackPane
                padding: 16
                ColumnLayout {
                    spacing: 8
                    Label { text: "Page " + (stackPane.StackView.index + 1) }
                    RowLayout {
                        spacing: 8
                        Button { text: "Push"; icon.name: "arrow-right"; onClicked: stack.push(stackPage) }
                        Button { text: "Pop"; enabled: stack.depth > 1; onClicked: stack.pop() }
                    }
                }
            }
        }
    }

    Example {
        title: "ScrollView and SplitView"
        description: "Blueprint leaves scrollbars to the browser; Facet uses a quiet 8px overlay thumb. "
                   + "The SplitView handle is a divider that turns blue while dragged."
        flow.width: page.width - 104

        Frame {
            width: 300
            height: 200
            padding: 0
            ScrollView {
                anchors.fill: parent
                ScrollBar.vertical.policy: ScrollBar.AlwaysOn
                Label {
                    width: 280
                    padding: 16
                    wrapMode: Text.Wrap
                    text: "Blueprint is a React-based UI toolkit for the web. It is optimized for building "
                          + "complex, data-dense web interfaces for desktop applications. " .repeat(6)
                }
            }
        }

        Frame {
            width: 360
            height: 200
            padding: 0
            SplitView {
                anchors.fill: parent
                Item {
                    SplitView.preferredWidth: 140
                    Label { anchors.centerIn: parent; text: "Left" }
                }
                Item {
                    SplitView.fillWidth: true
                    Label { anchors.centerIn: parent; text: "Right" }
                }
            }
        }
    }
}
