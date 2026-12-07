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

    readonly property var presets: ["blue", "purple", "cyan", "green", "magenta", "pink", "red",
                                    "orange", "gold", "lime", "volcano", "geekblue"]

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
