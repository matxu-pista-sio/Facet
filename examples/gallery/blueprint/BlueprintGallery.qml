// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The gallery UI. Main.qml shows it in a window; `facet-gallery --grab`
// renders it headless for the README screenshots.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Facet.Blueprint

Page {
    id: root

    property string page
    readonly property string currentPage: page.length > 0 ? page : "Buttons"
    property string themeName: "system"
    property bool bare

    readonly property var pages: [
        { name: "Buttons", icon: "widget-button" },
        { name: "Inputs", icon: "text-highlight" },
        { name: "Select", icon: "properties" },
        { name: "Dates", icon: "calendar" },
        { name: "Selection", icon: "segmented-control" },
        { name: "Overlays", icon: "applications" },
        { name: "Navigation", icon: "menu" },
        { name: "Components", icon: "cube" },
        { name: "Groups", icon: "group-objects" },
        { name: "Data", icon: "th" },
        { name: "Icons", icon: "media" }
    ]

    Blueprint.theme: themeName === "dark" ? Blueprint.Dark
                   : themeName === "light" ? Blueprint.Light : Blueprint.System

    // Popups, menus and tooltips live in the window's overlay and inherit
    // their theme from the window, so apply the gallery theme there too. An
    // app would just set Blueprint.theme on its ApplicationWindow.
    Binding {
        target: root.Window.window ? root.Window.window.Blueprint : null
        property: "theme"
        value: root.Blueprint.theme
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        Rectangle {
            visible: !root.bare
            Layout.fillHeight: true
            Layout.preferredWidth: 220
            color: Tokens.of(root.Blueprint.dark).surface

            Rectangle {
                anchors.right: parent.right
                width: 1
                height: parent.height
                color: Tokens.of(root.Blueprint.dark).divider
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 2

                RowLayout {
                    Layout.margins: 8
                    Layout.bottomMargin: 16
                    spacing: 8
                    Icon { name: "style"; size: 20; Blueprint.intent: Blueprint.Primary }
                    Label { text: "Facet"; font.pixelSize: 18; font.weight: Font.DemiBold }
                    Label { text: "Blueprint"; color: Tokens.of(root.Blueprint.dark).textMuted }
                }

                Repeater {
                    model: root.pages
                    delegate: Button {
                        required property var modelData
                        Layout.fillWidth: true
                        text: modelData.name
                        icon.name: modelData.icon
                        checked: root.currentPage === modelData.name
                        flat: true
                        onClicked: root.page = modelData.name
                        Blueprint.alignText: Qt.AlignLeft
                    }
                }

                Item { Layout.fillHeight: true }

                Button {
                    Layout.fillWidth: true
                    Layout.margins: 8
                    Layout.bottomMargin: 0
                    text: "Ant Design gallery"
                    icon.name: "swap-horizontal"
                    Blueprint.variant: Blueprint.Outlined
                    onClicked: GalleryApp.switchDesign("ant", root.Blueprint.dark ? "dark" : "light")
                }

                Switch {
                    Layout.margins: 8
                    text: "Dark theme"
                    checked: root.Blueprint.dark
                    onToggled: root.themeName = checked ? "dark" : "light"
                }
            }
        }

        Loader {
            Layout.fillWidth: true
            Layout.fillHeight: true
            source: Qt.resolvedUrl("pages/" + root.currentPage + "Page.qml")
        }
    }
}
