// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Facet.Ant
import Facet.Gallery

AntGalleryPage {
    id: page
    title: "Display"
    description: "Ant Design's data display components that Qt Quick Controls does not have: Typography "
               + "(Title, Typography, Paragraph, Link), Divider, Tag, Badge, Avatar, Card, Statistic, Empty and Result."

    AntExample {
        title: "Typography"
        description: "Title levels 1–5; Typography is antd's Typography.Text (QtQuick already has a Text type)."

        ColumnLayout {
            width: page.width - 112
            spacing: 4

            RowLayout {
                spacing: 24
                Title { text: "h1. Ant Design" }
                Title { level: 2; text: "h2. Ant Design" }
                Title { level: 3; text: "h3. Ant Design" }
            }
            RowLayout {
                spacing: 24
                Title { level: 4; text: "h4. Ant Design" }
                Title { level: 5; text: "h5. Ant Design" }
            }
            Flow {
                Layout.fillWidth: true
                Layout.topMargin: 12
                spacing: 12
                Typography { text: "Ant Design (default)" }
                Typography { text: "Ant Design (secondary)"; type: Typography.Secondary }
                Typography { text: "Ant Design (success)"; type: Typography.Success }
                Typography { text: "Ant Design (warning)"; type: Typography.Warning }
                Typography { text: "Ant Design (danger)"; type: Typography.Danger }
                Typography { text: "Ant Design (disabled)"; disabled: true }
                Typography { text: "Ant Design (mark)"; mark: true }
                Typography { text: "Ant Design (code)"; code: true }
                Typography { text: "Ant Design (keyboard)"; keyboard: true }
                Typography { text: "Ant Design (underline)"; underline: true }
                Typography { text: "Ant Design (delete)"; deleted: true }
                Typography { text: "Ant Design (strong)"; strong: true }
                Typography { text: "Ant Design (italic)"; italic: true }
                Typography { text: "Copy me"; copyable: true }
                Link { text: "Ant Design (Link)"; href: "https://ant.design" }
                Link { text: "Disabled link"; enabled: false }
            }
            Paragraph {
                Layout.fillWidth: true
                Layout.topMargin: 12
                text: "Ant Design, a design language for background applications, is refined by Ant UED Team. "
                      + "Ant Design aims to uniform the user interface specs for internal background projects, "
                      + "lower the unnecessary cost of design differences and implementation and liberate the "
                      + "resources of design and front-end development."
            }
            Paragraph {
                Layout.preferredWidth: 420
                rows: 2
                type: Typography.Secondary
                text: "Paragraph with rows: 2. In the process of internal desktop applications development, many "
                      + "different design specs and implementations would be involved, which might cause designers "
                      + "and developers difficulties and duplication and reduce the efficiency of development."
            }
        }
    }

    AntExample {
        title: "Divider"
        description: "Horizontal with an optional title (left, center, right), plain and dashed; vertical between inline items."

        ColumnLayout {
            width: page.width - 112
            spacing: 0
            Paragraph { Layout.fillWidth: true; text: "Lorem ipsum dolor sit amet, consectetur adipiscing elit."; bottomMargin: 0 }
            Divider { Layout.fillWidth: true }
            Paragraph { Layout.fillWidth: true; text: "Sed nonne merninisti licere mihi ista probare."; bottomMargin: 0 }
            Divider { Layout.fillWidth: true; dashed: true }
            Divider { Layout.fillWidth: true; text: "Text" }
            Divider { Layout.fillWidth: true; text: "Left Text"; titlePlacement: Qt.AlignLeft }
            Divider { Layout.fillWidth: true; text: "Right Text"; titlePlacement: Qt.AlignRight }
            Divider { Layout.fillWidth: true; text: "Plain Text"; plain: true }
            RowLayout {
                spacing: 0
                Typography { text: "Text" }
                Divider { orientation: Qt.Vertical }
                Link { text: "Link" }
                Divider { orientation: Qt.Vertical }
                Link { text: "Link" }
            }
        }
    }

    AntExample {
        title: "Tag"
        description: "Filled by default as in antd 6; variant Ant.Outlined or Ant.Solid; preset, status and custom colors; closable."

        ColumnLayout {
            spacing: 12
            Flow {
                Layout.preferredWidth: page.width - 112
                spacing: 8
                Tag { text: "Tag 1" }
                Tag { text: "Outlined"; variant: Ant.Outlined }
                Tag { text: "Solid"; variant: Ant.Solid }
                Tag { text: "Closable"; closable: true }
                Tag { text: "Link"; icon.name: "LinkOutlined" }
                Tag { text: "Disabled"; enabled: false }
            }
            Repeater {
                model: [Ant.Filled, Ant.Outlined, Ant.Solid]
                delegate: Flow {
                    id: presetRow
                    required property int modelData
                    Layout.preferredWidth: page.width - 112
                    spacing: 8
                    Repeater {
                        model: ["magenta", "red", "volcano", "orange", "gold", "lime", "green", "cyan", "blue", "geekblue", "purple"]
                        delegate: Tag {
                            required property string modelData
                            text: modelData
                            color: modelData
                            variant: presetRow.modelData
                        }
                    }
                }
            }
            Flow {
                Layout.preferredWidth: page.width - 112
                spacing: 8
                Tag { text: "success"; color: "success"; icon.name: "CheckCircleOutlined" }
                Tag { text: "processing"; color: "processing"; icon.name: "SyncOutlined" }
                Tag { text: "error"; color: "error"; icon.name: "CloseCircleOutlined" }
                Tag { text: "warning"; color: "warning"; icon.name: "ExclamationCircleOutlined" }
                Tag { text: "success"; color: "success"; variant: Ant.Outlined }
                Tag { text: "processing"; color: "processing"; variant: Ant.Solid }
                Tag { text: "#f50"; color: "#f50" }
                Tag { text: "#2db7f5"; color: "#2db7f5"; variant: Ant.Solid }
                Tag { text: "#87d068"; color: "#87d068"; variant: Ant.Outlined }
                Tag { text: "#108ee9"; color: "#108ee9"; variant: Ant.Solid; closable: true }
            }
            Flow {
                Layout.preferredWidth: page.width - 112
                spacing: 8
                Typography { text: "Categories:" }
                Repeater {
                    model: ["Movies", "Books", "Music", "Sports"]
                    delegate: CheckableTag {
                        required property string modelData
                        required property int index
                        text: modelData
                        checked: index === 1
                    }
                }
            }
        }
    }
}
