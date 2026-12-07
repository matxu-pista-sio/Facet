// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Facet.Ant
import Facet.Gallery

AntGalleryPage {
    id: page
    title: "Overlays"
    description: "Menu (antd Dropdown), Popup, Popover, ToolTip, Popconfirm, Dialog (antd Modal), "
               + "ModalConfirm and Drawer. Popups follow the theme of the item they are declared in. "
               + "The examples below are pinned open; the buttons open real, interactive ones."

    // A placeholder that keeps a pinned popup open only while it is scrolled
    // into view. Popups are placed when they open, so wait until the layouts
    // have positioned the stage before opening them.
    component Stage: Item {
        id: stage
        property bool laidOut: false
        readonly property bool inView: {
            if (!laidOut || !pinned.checked)
                return false
            // Reading contentY makes this re-evaluate while scrolling.
            const scrolled = page.contentY >= 0
            const p = mapToItem(page, 0, 0)
            return scrolled && p.y > -20 && p.y + height < page.height + 20
        }
        Timer {
            interval: 50
            running: true
            onTriggered: stage.laidOut = true
        }
    }

    Switch {
        id: pinned
        text: "Pin the example overlays open"
        checked: true
    }

    AntExample {
        title: "Dropdown menu"
        description: "Menu is drawn as an antd Dropdown menu. icon.name takes an Ant icon, a string "
                   + "Action.shortcut becomes the muted right label, checked items get the selected look, "
                   + "submenus show an arrow and Ant.danger: true marks a destructive item."

        Stage {
            id: menuStage
            width: 260
            height: 360
            Menu {
                visible: menuStage.inView
                closePolicy: Popup.NoAutoClose
                Action { text: "Copy"; icon.name: "CopyOutlined"; shortcut: "Ctrl+C" }
                Action { text: "Paste"; icon.name: "SnippetsOutlined"; shortcut: "Ctrl+V" }
                MenuItem { text: "Rename"; icon.name: "EditOutlined" }
                MenuSeparator { }
                MenuItem { text: "Show hidden files"; checkable: true; checked: true }
                MenuItem { text: "Show previews"; checkable: true }
                Menu {
                    title: "Share"
                    MenuItem { text: "Email"; icon.name: "MailOutlined" }
                    MenuItem { text: "Link"; icon.name: "LinkOutlined" }
                }
                MenuItem { text: "Print"; icon.name: "PrinterOutlined"; enabled: false }
                MenuSeparator { }
                MenuItem { text: "Delete"; icon.name: "DeleteOutlined"; Ant.danger: true }
            }
        }

        ColumnLayout {
            spacing: 12
            Button {
                text: "Open menu"
                icon.name: "DownOutlined"
                onClicked: dropdown.open()
                Menu {
                    id: dropdown
                    y: parent.height + 4
                    MenuItem { text: "1st menu item"; icon.name: "UserOutlined" }
                    MenuItem { text: "2nd menu item"; icon.name: "UserOutlined" }
                    MenuItem { text: "3rd menu item"; icon.name: "UserOutlined"; Ant.danger: true }
                }
            }
            MenuBar {
                Menu {
                    title: "File"
                    Action { text: "New"; icon.name: "FileAddOutlined"; shortcut: "Ctrl+N" }
                    Action { text: "Open…"; icon.name: "FolderOpenOutlined"; shortcut: "Ctrl+O" }
                    MenuSeparator { }
                    Action { text: "Quit"; shortcut: "Ctrl+Q" }
                }
                Menu {
                    title: "Edit"
                    Action { text: "Undo"; shortcut: "Ctrl+Z" }
                    Action { text: "Redo"; shortcut: "Ctrl+Shift+Z" }
                }
                Menu {
                    title: "Help"
                    Action { text: "About" }
                }
            }
        }
    }

    AntExample {
        title: "Popover"
        description: "A titled popup with an arrow, declared inside the item it points at. "
                   + "trigger is \"hover\" (default), \"click\" or \"manual\"; placement is top, "
                   + "bottom, left, right and their -Left/-Right/-Top/-Bottom variants."

        Stage {
            id: popoverStage
            width: 640
            height: 230
            Button {
                x: 70
                y: 126
                text: "Top"
                Popover {
                    visible: popoverStage.inView
                    trigger: "manual"
                    closePolicy: Popup.NoAutoClose
                    title: "Title"
                    Label { text: "Content" }
                    Label { text: "Content" }
                }
            }
            Button {
                x: 300
                y: 10
                text: "Bottom left"
                Popover {
                    visible: popoverStage.inView
                    trigger: "manual"
                    closePolicy: Popup.NoAutoClose
                    placement: "bottomLeft"
                    title: "Title"
                    Label { text: "Content of a popover" }
                    Label { text: "placed below, aligned left" }
                }
            }
            Button {
                x: 300
                y: 176
                text: "Right"
                Popover {
                    visible: popoverStage.inView
                    trigger: "manual"
                    closePolicy: Popup.NoAutoClose
                    placement: "right"
                    Label { text: "No title, no wrapper" }
                }
            }
        }

        ColumnLayout {
            spacing: 12
            Button {
                text: "Hover me"
                Ant.type: Ant.Primary
                Popover {
                    title: "Title"
                    Label { text: "Content" }
                    Label { text: "Content" }
                }
            }
            Button {
                text: "Click me"
                Popover {
                    trigger: "click"
                    placement: "bottom"
                    title: "Click title"
                    Label { text: "Click the button again to close." }
                }
            }
        }
    }

    AntExample {
        title: "Tooltip"
        description: "colorBgSpotlight with white text, at most 250px wide (longer text wraps), with the "
                   + "arrow pointing at its item. color is a Facet.Ant addition (antd's color prop)."

        Stage {
            id: tooltipStage
            width: 620
            height: 150
            Button {
                x: 30
                y: 90
                text: "Tooltip"
                ToolTip { visible: tooltipStage.inView; text: "prompt text" }
            }
            Button {
                x: 200
                y: 90
                text: "Long text"
                ToolTip {
                    visible: tooltipStage.inView
                    text: "Tooltips wrap their text once it is wider than 250 pixels, like antd."
                }
            }
            Button {
                x: 460
                y: 90
                text: "Colored"
                ToolTip { visible: tooltipStage.inView; text: "geekblue"; color: Colors.geekblue[5] }
            }
        }

        Button {
            text: "Hover me"
            ToolTip.visible: hovered
            ToolTip.text: "Shown on hover"
        }
    }

    AntExample {
        title: "Popconfirm"
        description: "Confirms an action before it runs: a warning icon, a title, an optional description "
                   + "and small Cancel / OK buttons. It opens when its item is clicked."

        Stage {
            id: popconfirmStage
            width: 330
            height: 160
            Button {
                y: 116
                text: "Delete"
                Ant.danger: true
                Popconfirm {
                    visible: popconfirmStage.inView
                    trigger: "manual"
                    closePolicy: Popup.NoAutoClose
                    placement: "topLeft"
                    title: "Delete the task"
                    description: "Are you sure to delete this task?"
                }
            }
        }

        Button {
            text: "Click to confirm"
            Popconfirm {
                title: "Are you sure?"
                okText: "Yes"
                cancelText: "No"
                placement: "bottom"
            }
        }
    }

    AntExample {
        title: "Modal"
        description: "Dialog is drawn as an antd Modal: a fontSizeHeading5 title, the close button, and the "
                   + "footer buttons on the right with OK as the primary button. Modal dialogs dim the "
                   + "window with colorBgMask."

        Stage {
            id: dialogStage
            width: 540
            height: 210
            Dialog {
                visible: dialogStage.inView
                modal: false
                closePolicy: Popup.NoAutoClose
                title: "Basic Modal"
                standardButtons: Dialog.Ok | Dialog.Cancel
                ColumnLayout {
                    anchors.fill: parent
                    spacing: 0
                    Label { text: "Some contents..." }
                    Label { text: "Some contents..." }
                    Label { text: "Some contents..." }
                }
            }
        }

        ColumnLayout {
            spacing: 12
            Button {
                text: "Open Modal"
                Ant.type: Ant.Primary
                onClicked: modalDialog.open()
            }
            Button {
                text: "Open Drawer"
                onClicked: drawer.open()
            }
            Button {
                text: "Open bottom Drawer"
                onClicked: bottomDrawer.open()
            }
        }
    }

    AntExample {
        title: "ModalConfirm"
        description: "antd's Modal.confirm, info, success, error and warning: a status icon, a title and "
                   + "text, and OK (plus Cancel for \"confirm\")."

        Stage {
            id: confirmStage
            width: 440
            height: 190
            ModalConfirm {
                visible: confirmStage.inView
                modal: false
                closePolicy: Popup.NoAutoClose
                type: "confirm"
                title: "Do you want to delete these items?"
                text: "When clicked the OK button, this dialog will be closed after 1 second."
            }
        }

        Flow {
            width: 360
            spacing: 8
            Repeater {
                model: ["confirm", "info", "success", "error", "warning"]
                delegate: Button {
                    required property string modelData
                    text: modelData.charAt(0).toUpperCase() + modelData.slice(1)
                    onClicked: {
                        confirmDialog.type = modelData
                        confirmDialog.open()
                    }
                }
            }
        }
    }

    // Keep the page as the dialog's parent (so it follows the page's theme)
    // and center it in the window's overlay.
    Dialog {
        id: modalDialog
        anchors.centerIn: Overlay.overlay
        modal: true
        title: "Basic Modal"
        standardButtons: Dialog.Ok | Dialog.Cancel
        ColumnLayout {
            anchors.fill: parent
            spacing: 0
            Label { text: "Some contents..." }
            Label { text: "Some contents..." }
            Label { text: "Some contents..." }
        }
    }

    ModalConfirm {
        id: confirmDialog
        anchors.centerIn: Overlay.overlay
        title: "This is a notification message"
        text: "Some contents... some contents... some contents..."
    }

    // Drawers live in the window's overlay and follow the window's theme
    // (the gallery mirrors its theme onto the window).
    Drawer {
        id: drawer
        title: "Basic Drawer"
        edge: Qt.RightEdge
        modal: true
        ColumnLayout {
            anchors.fill: parent
            spacing: 0
            Label { text: "Some contents..." }
            Label { text: "Some contents..." }
            Label { text: "Some contents..." }
            Item { Layout.fillHeight: true }
            RowLayout {
                Layout.alignment: Qt.AlignRight
                spacing: 8
                Button { text: "Cancel"; onClicked: drawer.close() }
                Button { text: "OK"; Ant.type: Ant.Primary; onClicked: drawer.close() }
            }
        }
    }

    Drawer {
        id: bottomDrawer
        title: "Bottom Drawer"
        edge: Qt.BottomEdge
        modal: true
        Label { text: "Drawers slide in from any edge in motionDurationSlow (300ms)." }
    }
}
