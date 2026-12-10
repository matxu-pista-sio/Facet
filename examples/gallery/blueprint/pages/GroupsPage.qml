// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Facet.Blueprint
import Facet.Gallery

GalleryPage {
    id: page
    title: "Groups"
    description: "Components that arrange other controls: ButtonStrip (Blueprint's ButtonGroup), ControlGroup, "
               + "SegmentedControl, FormGroup, Qt's GroupBox (drawn as a Section), Navbar and Breadcrumbs."

    Example {
        title: "ButtonStrip"
        description: "Blueprint's ButtonGroup. Blueprint.variant and Blueprint.size on the strip apply to its buttons."
        ButtonStrip {
            Button { icon.name: "align-left"; text: "Left" }
            Button { icon.name: "align-center"; text: "Center"; checked: true }
            Button { icon.name: "align-right"; text: "Right" }
        }
        ButtonStrip {
            Blueprint.variant: Blueprint.Outlined
            Button { icon.name: "database"; text: "Queries" }
            Button { icon.name: "function"; text: "Functions" }
            Button { text: "Options"; Blueprint.rightIcon: "caret-down" }
        }
        ButtonStrip {
            Blueprint.variant: Blueprint.Minimal
            Button { icon.name: "duplicate"; text: "Copy" }
            Button { icon.name: "clipboard"; text: "Paste" }
            Button { icon.name: "cog" }
        }
        ButtonStrip {
            Blueprint.size: Blueprint.Large
            Button { icon.name: "chevron-left" }
            Button { icon.name: "chevron-right" }
        }
        ButtonStrip {
            vertical: true
            Button { icon.name: "plus"; text: "Zoom in" }
            Button { icon.name: "minus"; text: "Zoom out" }
            Button { icon.name: "zoom-to-fit"; text: "Fit" }
        }
    }

    Example {
        title: "ControlGroup"
        description: "Inputs, selects and buttons in a row, 2px apart."
        ControlGroup {
            Button { text: "Filter"; Blueprint.rightIcon: "caret-down" }
            TextField { placeholderText: "Find filters…" }
            Button { icon.name: "arrow-right"; Blueprint.intent: Blueprint.Primary }
        }
        ControlGroup {
            width: 420
            fill: true
            TextField { placeholderText: "From" }
            TextField { placeholderText: "To" }
        }
    }

    Example {
        title: "SegmentedControl"
        SegmentedControl { model: ["List", "Grid", "Gallery"] }
        SegmentedControl {
            currentIndex: 1
            model: [
                { label: "Map", icon: "map" },
                { label: "Table", icon: "th" },
                { label: "Chart", icon: "timeline-line-chart", disabled: true }
            ]
        }
        SegmentedControl {
            Blueprint.intent: Blueprint.Primary
            model: ["Primary", "Off"]
        }
        SegmentedControl {
            Blueprint.size: Blueprint.Small
            model: ["Small", "Segmented"]
        }
    }

    Example {
        title: "FormGroup"
        flow.width: page.width - 104
        GridLayout {
            width: page.width - 104
            columns: 2
            columnSpacing: 32
            rowSpacing: 16
            FormGroup {
                Layout.fillWidth: true
                label: "Email"
                labelInfo: "(required)"
                helperText: "We'll never share your email."
                TextField { Layout.fillWidth: true; placeholderText: "you@example.com" }
            }
            FormGroup {
                Layout.fillWidth: true
                label: "Port"
                helperText: "Must be between 1 and 65535."
                Blueprint.intent: Blueprint.Danger
                TextField { Layout.fillWidth: true; text: "99999"; Blueprint.intent: Blueprint.Danger }
            }
            FormGroup {
                Layout.fillWidth: true
                label: "Inline"
                inline: true
                TextField { Layout.fillWidth: true; placeholderText: "Label on the left" }
            }
            FormGroup {
                Layout.fillWidth: true
                label: "Disabled"
                helperText: "Not editable right now."
                disabled: true
                TextField { Layout.fillWidth: true; placeholderText: "Disabled" }
            }
        }
    }

    Example {
        title: "GroupBox"
        description: "Qt's GroupBox drawn as a Blueprint Section: a titled card with a divider under the header."
        GroupBox {
            title: "Network"
            width: 280
            ColumnLayout {
                anchors.fill: parent
                spacing: 12
                CheckBox { text: "Use a proxy"; checked: true }
                TextField { Layout.fillWidth: true; placeholderText: "proxy.example.com" }
            }
        }
        GroupBox {
            title: "Compact"
            compact: true
            width: 240
            Label { text: "A 40px header, 16px padding." }
        }
        GroupBox {
            title: "Disabled"
            enabled: false
            width: 240
            CheckBox { text: "Not available"; checked: true }
        }
    }

    Example {
        title: "Navbar"
        flow.width: page.width - 104
        Navbar {
            width: page.width - 104
            NavbarGroup {
                NavbarHeading { text: "Blueprint" }
                NavbarDivider { }
                ToolButton { icon.name: "home"; text: "Home" }
                ToolButton { icon.name: "document"; text: "Files" }
            }
            NavbarGroup {
                align: Qt.AlignRight
                ToolButton { icon.name: "user" }
                ToolButton { icon.name: "notifications" }
                ToolButton { icon.name: "cog" }
            }
        }
    }

    Example {
        title: "Breadcrumbs"
        Breadcrumbs {
            model: [
                { text: "All files", icon: "folder-close" },
                { text: "Users", icon: "folder-close" },
                { text: "Janet", icon: "folder-close", disabled: true },
                { text: "Photos", icon: "folder-close" },
                { text: "image.jpg", icon: "document", current: true }
            ]
        }
    }
}
