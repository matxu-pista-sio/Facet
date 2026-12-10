// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Qt.labs.qmlmodels
import Facet.Blueprint
import Facet.Gallery

GalleryPage {
    id: page
    title: "Data"
    description: "TreeView, TableView and HeaderView delegates drawn like Blueprint's Tree and HTMLTable, "
               + "plus HtmlTable, Toaster, Alert and Collapse."

    readonly property real boxWidth: width - 64 - 42
    readonly property list<string> projectColumns: ["Project", "Description", "Technologies", "Contributors"]
    readonly property var projectRows: [
        ["Blueprint", "CSS framework and UI toolkit", "Sass, TypeScript, React", 268],
        ["TSLint", "Static analysis linter for TypeScript", "TypeScript", 403],
        ["Plottable", "Composable charting library built on top of D3", "SVG, TypeScript, D3", 737]
    ]

    Example {
        title: "Tree"
        description: "TreeView with the style's TreeViewDelegate. The model's decoration role takes a Blueprint "
                   + "icon name, and an optional secondaryLabel role adds muted text on the right."

        TreeView {
            id: tree
            width: 420
            height: 330
            clip: true
            // Blueprint tree rows span the whole width.
            columnWidthProvider: () => tree.width
            model: GalleryTreeModel { }
            selectionModel: ItemSelectionModel { }
            delegate: TreeViewDelegate { }
            Component.onCompleted: {
                expandRecursively()
                selectionModel.select(index(2, 0), ItemSelectionModel.ClearAndSelect | ItemSelectionModel.Rows)
            }
        }
    }

    Example {
        title: "HtmlTable"
        description: "A small table whose columns size to their content. striped, bordered, compact and "
                   + "interactive match Blueprint's HTMLTable modifiers."

        ColumnLayout {
            spacing: 24
            HtmlTable {
                columns: page.projectColumns
                rows: page.projectRows
            }
            HtmlTable {
                columns: page.projectColumns
                rows: page.projectRows
                striped: true
                bordered: true
                compact: true
                interactive: true
            }
        }
    }

    Example {
        title: "TableView with HorizontalHeaderView"
        description: "Any TableView gets Blueprint cells. alternatingRows gives stripes; bordered, compact and "
                   + "interactiveRows are optional properties declared on the TableView. Drag across cells to "
                   + "select them: SelectionRectangle shows primary-colored handles."

        ColumnLayout {
            spacing: 0
            HorizontalHeaderView {
                syncView: table
                model: ["Name", "Role", "Location"]
                clip: true
            }
            TableView {
                id: table
                property bool bordered: true
                property bool interactiveRows: true
                property int hoveredRow: -1
                implicitWidth: 520
                implicitHeight: 160
                alternatingRows: true
                clip: true
                columnWidthProvider: column => [140, 220, 160][column]
                selectionModel: ItemSelectionModel { }
                model: TableModel {
                    TableModelColumn { display: "name" }
                    TableModelColumn { display: "role" }
                    TableModelColumn { display: "location" }
                    rows: [
                        { name: "Ada", role: "Engineer", location: "London" },
                        { name: "Grace", role: "Admiral", location: "Arlington" },
                        { name: "Linus", role: "Maintainer", location: "Portland" },
                        { name: "Margaret", role: "Director", location: "Cambridge" }
                    ]
                }
                delegate: TableViewDelegate { }
            }
            SelectionRectangle {
                target: table
                Layout.preferredHeight: 0
            }
        }
    }

    Example {
        title: "Toaster"
        description: "toaster.show({ message, intent, icon, action, timeout }) stacks toasts with a 20px gap. "
                   + "These are shown with timeout 0 so they stay open."

        Item {
            width: page.boxWidth
            height: 300

            Toaster {
                id: toaster
                anchors.fill: parent
                position: Qt.AlignTop | Qt.AlignHCenter
                Component.onCompleted: {
                    show({ message: "Danger! Something went wrong.", intent: Blueprint.Danger, icon: "warning-sign", timeout: 0 })
                    show({ message: "Your changes could not be synced.", intent: Blueprint.Warning, icon: "refresh",
                           action: { text: "Retry", onClicked: () => {} }, timeout: 0 })
                    show({ message: "Settings saved.", intent: Blueprint.Success, icon: "tick", timeout: 0 })
                    show({ message: "Moved 6 files to Trash.", icon: "trash",
                           action: { text: "Undo", onClicked: () => {} }, timeout: 0 })
                }
            }
        }
        Button {
            text: "Show toast"
            icon.name: "notifications"
            onClicked: toaster.show({ message: "Hello from Facet.", intent: Blueprint.Primary, icon: "info-sign" })
        }
    }

    Example {
        title: "Alert"
        description: "Alert is a modal dialog with an icon, a message and confirm / cancel buttons. "
                   + "The one below is opened non-modal for the screenshot."

        Button {
            text: "Open alert"
            icon.name: "warning-sign"
            onClicked: modalAlert.open()
        }
        Item {
            id: alertHost
            width: 440
            height: staticAlert.height + 40

            Alert {
                id: staticAlert
                parent: alertHost
                anchors.centerIn: parent
                // Popups inherit Blueprint.theme from their window; this demo
                // sets the theme on the page, so pass it on explicitly.
                Blueprint.theme: page.Blueprint.dark ? Blueprint.Dark : Blueprint.Light
                modal: false
                dim: false
                closePolicy: Popup.NoAutoClose
                Blueprint.intent: Blueprint.Danger
                iconName: "trash"
                text: "Are you sure you want to move filename to Trash? You will be able to restore it later, but it will become private to you."
                confirmButtonText: "Move to Trash"
                cancelButtonText: "Cancel"
                // Open after the page is laid out: a popup keeps the scene
                // position it had when it opened.
                Component.onCompleted: openTimer.start()
                onClosed: open()
            }
            Timer {
                id: openTimer
                interval: 50
                onTriggered: staticAlert.open()
            }
        }
        Alert {
            id: modalAlert
            Blueprint.theme: page.Blueprint.dark ? Blueprint.Dark : Blueprint.Light
            Blueprint.intent: Blueprint.Primary
            iconName: "info-sign"
            text: "This is a modal alert. Press OK to close it."
        }
    }

    Example {
        title: "Collapse"

        ColumnLayout {
            width: 420
            spacing: 8
            Button {
                text: collapse.open ? "Hide build logs" : "Show build logs"
                Blueprint.rightIcon: collapse.open ? "chevron-up" : "chevron-down"
                onClicked: collapse.open = !collapse.open
            }
            Collapse {
                id: collapse
                Layout.fillWidth: true
                open: true
                Frame {
                    width: parent.width
                    Label {
                        width: parent.width
                        wrapMode: Text.Wrap
                        text: "[11:53:30] Finished 'typescript-bundle-blueprint' after 769 ms\n"
                            + "[11:53:30] Starting 'typescript-typings-blueprint'..."
                        font.family: "monospace"
                    }
                }
            }
        }
    }
}
