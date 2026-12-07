// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Ant Design's signature feature: every token is derived from a small seed.
// Changing Ant.primaryColor / borderRadius / compact / theme on any item
// re-themes everything below it, like antd's ConfigProvider.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Facet.Ant
import Facet.Gallery

AntGalleryPage {
    id: page
    title: "Theme"
    description: "Ant Design derives all of its tokens from a seed. Set Ant.primaryColor, Ant.borderRadius, "
               + "Ant.compact or Ant.theme on any item (usually the ApplicationWindow) and everything below it "
               + "is re-themed, like antd's ConfigProvider. Ant.token exposes the result, like theme.useToken()."

    readonly property var presets: ["blue", "purple", "cyan", "green", "magenta", "red",
                                    "orange", "gold", "lime", "volcano", "geekblue"]

    // The same QML under three seeds (the README screenshot).
    readonly property var seeds: [
        { name: "Default", color: "#1677ff", radius: 6, compact: false, dark: false },
        { name: "#00b96b, radius 2, compact", color: "#00b96b", radius: 2, compact: true, dark: false },
        { name: "#722ed1, radius 12, dark", color: "#722ed1", radius: 12, compact: false, dark: true }
    ]

    component SeedPreview: Rectangle {
        id: preview
        required property var modelData

        Ant.primaryColor: modelData.color
        // antd keeps colorInfo (progress, links, "processing") separate from
        // colorPrimary; set both, like theme.token { colorPrimary, colorInfo }.
        Ant.infoColor: modelData.color
        Ant.borderRadius: modelData.radius
        Ant.compact: modelData.compact
        Ant.theme: modelData.dark ? Ant.Dark : Ant.Light

        implicitWidth: Math.max(272, previewColumn.implicitWidth + 2 * Ant.token.paddingLG)
        implicitHeight: previewColumn.implicitHeight + 2 * Ant.token.paddingLG
        radius: Ant.token.borderRadiusLG
        color: Ant.token.colorBgContainer
        border.width: Ant.token.lineWidth
        border.color: Ant.token.colorBorderSecondary

        ColumnLayout {
            id: previewColumn
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: preview.Ant.token.paddingLG
            spacing: preview.Ant.token.marginSM

            Label {
                text: preview.modelData.name
                font.weight: Font.DemiBold
            }
            RowLayout {
                spacing: preview.Ant.token.marginXS
                Button { text: "Primary"; Ant.type: Ant.Primary }
                Button { text: "Default" }
                Button { text: "Link"; Ant.type: Ant.Link }
            }
            TextField {
                Layout.fillWidth: true
                Layout.preferredWidth: 200
                placeholderText: "Input"
            }
            RowLayout {
                spacing: preview.Ant.token.marginSM
                CheckBox { text: "Checkbox"; checked: true }
                RadioButton { text: "Radio"; checked: true }
                Switch { checked: true }
            }
            Slider { Layout.fillWidth: true; Layout.preferredWidth: 200; value: 0.5 }
            ProgressBar { Layout.fillWidth: true; Layout.preferredWidth: 200; value: 0.7 }
            RowLayout {
                spacing: preview.Ant.token.marginXS
                Tag { text: "Tag" }
                Tag { text: "processing"; color: "processing" }
                Badge { count: 5; Avatar { icon: "UserOutlined"; shape: "square" } }
            }
        }
    }

    AntExample {
        title: "Same QML, three seeds"
        description: "Each card sets only Ant.primaryColor and Ant.infoColor, Ant.borderRadius, Ant.compact and "
                   + "Ant.theme; every color, size and radius in it is derived from that seed. (Like antd, progress, "
                   + "links and processing tags follow infoColor, not primaryColor.)"
        Repeater {
            model: page.seeds
            delegate: SeedPreview { }
        }
    }

    AntExample {
        title: "Seed"
        description: "These controls change the seed of the preview below; the gallery itself keeps its theme."

        ColumnLayout {
            spacing: 16
            RowLayout {
                spacing: 8
                Label { text: "Primary color"; Layout.preferredWidth: 120 }
                Repeater {
                    model: page.presets
                    delegate: Rectangle {
                        id: swatch
                        required property string modelData
                        readonly property color swatchColor: Colors[modelData][5]
                        width: 24
                        height: 24
                        radius: page.Ant.token.borderRadiusSM
                        color: swatchColor
                        border.width: Qt.colorEqual(preview.Ant.primaryColor, swatchColor) ? 2 : 0
                        border.color: page.Ant.token.colorText
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: preview.Ant.primaryColor = swatch.swatchColor
                        }
                    }
                }
            }
            RowLayout {
                spacing: 8
                Label { text: "Border radius"; Layout.preferredWidth: 120 }
                Slider {
                    id: radiusSlider
                    Layout.preferredWidth: 240
                    from: 0
                    to: 16
                    stepSize: 1
                    value: 6
                }
                Label { text: radiusSlider.value + "px" }
            }
            RowLayout {
                spacing: 24
                Switch { id: compact; text: "Compact" }
                Switch { id: dark; text: "Dark" }
            }
        }
    }

    Rectangle {
        id: preview
        Layout.fillWidth: true
        implicitHeight: previewLayout.implicitHeight + 48
        Ant.borderRadius: radiusSlider.value
        Ant.compact: compact.checked
        Ant.theme: dark.checked ? Ant.Dark : Ant.Light
        radius: Ant.token.borderRadiusLG
        color: Ant.token.colorBgContainer
        border.width: Ant.token.lineWidth
        border.color: Ant.token.colorBorderSecondary

        ColumnLayout {
            id: previewLayout
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 24
            spacing: 16

            RowLayout {
                spacing: 8
                Button { text: "Primary"; Ant.type: Ant.Primary }
                Button { text: "Default" }
                Button { text: "Dashed"; Ant.type: Ant.Dashed }
                Button { text: "Text"; Ant.type: Ant.Text }
                Button { text: "Link"; Ant.type: Ant.Link }
                Button { icon.name: "SearchOutlined"; Ant.type: Ant.Primary; Ant.shape: Ant.Circle }
            }
            RowLayout {
                spacing: 8
                TextField { placeholderText: "Input"; Layout.preferredWidth: 200 }
                ComboBox { model: ["Select", "Lucy", "Jack"]; Layout.preferredWidth: 160 }
                CheckBox { text: "Checkbox"; checked: true }
                RadioButton { text: "Radio"; checked: true }
                Switch { checked: true }
            }
            Slider { Layout.preferredWidth: 320; value: 0.4 }
            ProgressBar { Layout.preferredWidth: 320; value: 0.6 }

            GridLayout {
                columns: 6
                columnSpacing: 12
                rowSpacing: 6
                Repeater {
                    model: ["colorPrimary", "colorPrimaryHover", "colorPrimaryActive", "colorPrimaryBg",
                            "colorPrimaryBorder", "colorPrimaryText"]
                    delegate: ColumnLayout {
                        id: tokenCell
                        required property string modelData
                        spacing: 4
                        Rectangle {
                            Layout.preferredWidth: 88
                            Layout.preferredHeight: 32
                            radius: preview.Ant.token.borderRadiusSM
                            color: preview.Ant.token[tokenCell.modelData]
                            border.width: preview.Ant.token.lineWidth
                            border.color: preview.Ant.token.colorBorderSecondary
                        }
                        Label {
                            text: tokenCell.modelData
                            font.pixelSize: preview.Ant.token.fontSizeSM
                            color: preview.Ant.token.colorTextSecondary
                        }
                    }
                }
            }
        }
    }
}
