// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Facet.Blueprint
import Facet.Gallery

GalleryPage {
    id: page
    title: "Overlays"
    description: "Menu, Popup (Blueprint Popover), ToolTip, Dialog, HotkeysDialog, MultistepDialog and Drawer. "
               + "Popups inherit Blueprint.theme from the item they belong to. The examples below are pinned open; "
               + "the buttons open real, interactive ones."

    // A placeholder that keeps a pinned popup open only while it is scrolled into view.
    // Popups are placed when they open, so wait until the layouts have
    // positioned the stage before opening them.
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

    Example {
        title: "Menu"
        description: "Icons use icon.name, submenus show a caret, checkable items a tick, and "
                   + "Blueprint.intent colors an item. A string Action.shortcut becomes the right label."

        Stage {
            id: menuStage
            width: 230
            height: 300
            Menu {
                visible: menuStage.inView
                closePolicy: Popup.NoAutoClose
                Action { text: "New"; icon.name: "new-object"; shortcut: "Ctrl+N" }
                Action { text: "Open…"; icon.name: "folder-open"; shortcut: "Ctrl+O" }
                Action { text: "Save"; icon.name: "floppy-disk"; shortcut: "Ctrl+S" }
                MenuSeparator { }
                MenuItem { text: "Show hidden files"; checkable: true; checked: true }
                MenuItem { text: "Show previews"; checkable: true }
                Menu {
                    title: "Export"
                    MenuItem { text: "PDF" }
                    MenuItem { text: "PNG" }
                }
                MenuItem { text: "Print"; icon.name: "print"; enabled: false }
                MenuSeparator { }
                MenuItem { text: "Delete"; icon.name: "trash"; Blueprint.intent: Blueprint.Danger }
            }
        }

        Button {
            text: "Open menu"
            icon.name: "share"
            Blueprint.rightIcon: "caret-down"
            onClicked: dropdown.open()
            Menu {
                id: dropdown
                y: parent.height + 4
                MenuItem { text: "Copy link"; icon.name: "link" }
                MenuItem { text: "Duplicate"; icon.name: "duplicate" }
                MenuItem { text: "History"; icon.name: "history" }
                MenuSeparator { }
                MenuItem { text: "Archive"; icon.name: "archive"; Blueprint.intent: Blueprint.Warning }
            }
        }
    }

    Example {
        title: "Popover and ToolTip"
        description: "Popup is drawn as a Blueprint Popover (elevation 3). ToolTip is inverted in the dark theme."

        Stage {
            id: popoverStage
            width: 300
            height: 170
            Popup {
                visible: popoverStage.inView
                closePolicy: Popup.NoAutoClose
                width: 280
                ColumnLayout {
                    anchors.fill: parent
                    spacing: 12
                    Label {
                        text: "Confirm deletion"
                        font.weight: Font.DemiBold
                        font.pixelSize: 16
                    }
                    Label {
                        Layout.fillWidth: true
                        wrapMode: Text.Wrap
                        text: "Are you sure you want to delete these items?"
                    }
                    RowLayout {
                        Layout.alignment: Qt.AlignRight
                        spacing: 8
                        Button { text: "Cancel" }
                        Button { text: "Delete"; Blueprint.intent: Blueprint.Danger }
                    }
                }
            }
        }

        Stage {
            id: tooltipStage
            width: 380
            height: 170
            Button {
                y: 60
                text: "Hover target"
                ToolTip { visible: tooltipStage.inView; text: "A Blueprint tooltip" }
            }
            Button {
                x: 200
                y: 60
                text: "Intent"
                Blueprint.intent: Blueprint.Primary
                ToolTip {
                    visible: tooltipStage.inView
                    text: "Saved"
                    Blueprint.intent: Blueprint.Success
                }
            }
            Button {
                y: 120
                text: "Hover me"
                ToolTip.visible: hovered
                ToolTip.text: "Shown on hover"
                ToolTip.delay: 100
            }
        }
    }

    Example {
        title: "Dialog"
        description: "A white header with an optional icon (iconName) and a close button, 16px body margins "
                   + "and right-aligned footer buttons; the accept button is primary."

        Stage {
            id: dialogStage
            width: 580
            height: 190
            Dialog {
                visible: dialogStage.inView
                modal: false
                closePolicy: Popup.NoAutoClose
                title: "Rename project"
                iconName: "edit"
                standardButtons: Dialog.Ok | Dialog.Cancel
                ColumnLayout {
                    anchors.fill: parent
                    spacing: 8
                    Label {
                        Layout.fillWidth: true
                        wrapMode: Text.Wrap
                        text: "Choose a new name for the project. Links to the old name keep working."
                    }
                    Label {
                        text: "Dialogs open with Blueprint's 300 ms bounce."
                        color: Tokens.of(page.Blueprint.dark).textMuted
                    }
                }
            }
        }

        ColumnLayout {
            spacing: 12
            Button {
                text: "Open modal dialog"
                Blueprint.intent: Blueprint.Primary
                onClicked: modalDialog.open()
            }
            Button {
                text: "Open drawer"
                icon.name: "properties"
                onClicked: drawer.open()
            }
        }
    }

    Example {
        title: "HotkeysDialog"
        description: "Blueprint's keyboard shortcut dialog: hotkeys grouped under headings, global ones first. "
                   + "Press ? (or the button) to open a real one."

        Stage {
            id: hotkeysStage
            width: 520
            height: 330
            HotkeysDialog {
                visible: hotkeysStage.inView
                modal: false
                closePolicy: Popup.NoAutoClose
                hotkeys: page.hotkeys
            }
        }

        Button {
            text: "Keyboard shortcuts"
            icon.name: "key-command"
            onClicked: hotkeysDialog.open()
        }
    }

    Example {
        title: "MultistepDialog"
        description: "Steps on the left (visited ones can be revisited), the current panel on the right and "
                   + "Back / Next / final buttons in the footer."

        Stage {
            id: multistepStage
            width: 820
            height: 230
            MultistepDialog {
                visible: multistepStage.inView
                modal: false
                closePolicy: Popup.NoAutoClose
                title: "Create project"
                finalButtonText: "Create"
                currentIndex: 1
                lastViewedIndex: 1
                DialogStep { title: "Template"; Label { text: "Pick a template for the project." } }
                DialogStep { title: "Details"; Label { text: "Name the project and choose who can see it." } }
                DialogStep { title: "Confirm"; Label { text: "Ready to create the project." } }
            }
        }

        Button {
            text: "Open multistep dialog"
            onClicked: multistepDialog.open()
        }
    }

    MultistepDialog {
        id: multistepDialog
        anchors.centerIn: Overlay.overlay
        modal: true
        title: "Create project"
        finalButtonText: "Create"
        DialogStep {
            title: "Template"
            ColumnLayout {
                spacing: 8
                RadioButton { text: "Empty project"; checked: true }
                RadioButton { text: "From a template" }
            }
        }
        DialogStep {
            title: "Details"
            ColumnLayout {
                spacing: 8
                TextField { placeholderText: "Project name"; Layout.preferredWidth: 300 }
                CheckBox { text: "Private" }
            }
        }
        DialogStep { title: "Confirm"; Label { text: "Ready to create the project." } }
    }

    readonly property var hotkeys: [
        { combo: "shift+?", label: "Show keyboard shortcuts", global: true },
        { combo: "mod+k", label: "Search", global: true },
        { combo: "mod+s", label: "Save", group: "Editor" },
        { combo: "mod+shift+z", label: "Redo", group: "Editor" }
    ]

    HotkeysDialog {
        id: hotkeysDialog
        anchors.centerIn: Overlay.overlay
        hotkeys: page.hotkeys
    }
    Shortcut {
        sequence: "?"
        onActivated: hotkeysDialog.open()
    }

    // Keep the page as the dialog's parent (so it follows the page's theme)
    // and center it in the window's overlay.
    Dialog {
        id: modalDialog
        anchors.centerIn: Overlay.overlay
        modal: true
        title: "Delete project?"
        iconName: "trash"
        standardButtons: Dialog.Yes | Dialog.No
        Label {
            width: parent.width
            wrapMode: Text.Wrap
            text: "This permanently deletes the project and its 24 files. This cannot be undone."
        }
    }

    // A Drawer lives in the window overlay, so it follows the window's theme;
    // bind it to the page's theme because this gallery themes the page.
    Drawer {
        id: drawer
        Blueprint.theme: page.Blueprint.theme
        edge: Qt.RightEdge
        width: 360
        height: page.height
        ColumnLayout {
            anchors.fill: parent
            spacing: 12
            Label {
                text: "Properties"
                font.pixelSize: 18
                font.weight: Font.DemiBold
            }
            Label {
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                text: "Drawers slide in from an edge in 200 ms and dim the rest of the window."
            }
            Item { Layout.fillHeight: true }
            Button {
                Layout.alignment: Qt.AlignRight
                text: "Close"
                onClicked: drawer.close()
            }
        }
    }
}
