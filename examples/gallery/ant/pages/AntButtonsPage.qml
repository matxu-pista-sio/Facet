// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Facet.Ant
import Facet.Gallery

AntGalleryPage {
    id: page
    title: "Buttons"
    description: "Button, ToolButton, RoundButton and DelayButton from QtQuick.Controls, drawn as antd buttons. "
               + "Set Ant.type (Primary, Default, Dashed, Text, Link), Ant.danger, Ant.ghost, Ant.shape, "
               + "Ant.size and Ant.loading; icon.name takes any Ant icon name. Click a button to see the wave."

    readonly property var types: [
        { name: "Primary", value: Ant.Primary },
        { name: "Default", value: Ant.Default },
        { name: "Dashed", value: Ant.Dashed },
        { name: "Text", value: Ant.Text },
        { name: "Link", value: Ant.Link }
    ]

    AntExample {
        title: "Type"
        description: "Primary for the main action, default for the rest, dashed for adding, text and link for the least emphasis."
        Repeater {
            model: page.types
            delegate: Button {
                required property var modelData
                text: modelData.name + " Button"
                Ant.type: modelData.value
            }
        }
    }

    AntExample {
        title: "Danger"
        description: "Ant.danger: true marks destructive actions, with any type."
        Repeater {
            model: page.types
            delegate: Button {
                required property var modelData
                text: modelData.name
                Ant.type: modelData.value
                Ant.danger: true
            }
        }
    }

    AntExample {
        title: "Icon and shape"
        description: "icon.name takes an Ant icon; Ant.shape gives circle and round buttons."
        Button { icon.name: "SearchOutlined"; Ant.type: Ant.Primary; Ant.shape: Ant.Circle }
        Button { text: "Search"; icon.name: "SearchOutlined"; Ant.type: Ant.Primary }
        Button { icon.name: "SearchOutlined"; Ant.shape: Ant.Circle }
        Button { text: "Search"; icon.name: "SearchOutlined" }
        Button { icon.name: "SearchOutlined"; Ant.type: Ant.Dashed }
        Button { text: "Download"; icon.name: "DownloadOutlined"; Ant.shape: Ant.Round; Ant.type: Ant.Primary }
        RoundButton { icon.name: "HeartFilled"; Ant.danger: true }
        Button { icon.name: "GithubOutlined"; Ant.type: Ant.Text }
        Button { text: "Website"; icon.name: "GlobalOutlined"; Ant.type: Ant.Link }
    }

    AntExample {
        title: "Size"
        description: "Ant.size: Small (24px), Middle (32px, default) and Large (40px). Set it on a container to size every button inside it."
        ColumnLayout {
            spacing: 12
            Repeater {
                model: [Ant.Large, Ant.Middle, Ant.Small]
                delegate: RowLayout {
                    required property int modelData
                    spacing: 8
                    Ant.size: modelData
                    Button { text: "Primary"; Ant.type: Ant.Primary }
                    Button { text: "Default" }
                    Button { text: "Dashed"; Ant.type: Ant.Dashed }
                    Button { icon.name: "DownloadOutlined"; Ant.type: Ant.Primary; Ant.shape: Ant.Circle }
                    Button { text: "Download"; icon.name: "DownloadOutlined"; Ant.type: Ant.Primary; Ant.shape: Ant.Round }
                }
            }
        }
    }

    AntExample {
        title: "Loading and disabled"
        Button { text: "Loading"; Ant.type: Ant.Primary; Ant.loading: true }
        Button { text: "Loading"; Ant.loading: true }
        Button { icon.name: "PoweroffOutlined"; Ant.type: Ant.Primary; Ant.loading: true }
        Button { text: "Primary"; Ant.type: Ant.Primary; enabled: false }
        Button { text: "Default"; enabled: false }
        Button { text: "Dashed"; Ant.type: Ant.Dashed; enabled: false }
        Button { text: "Text"; Ant.type: Ant.Text; enabled: false }
        Button { text: "Link"; Ant.type: Ant.Link; enabled: false }
    }

    AntExample {
        title: "Ghost"
        description: "Ant.ghost: true makes the background transparent, for colored backgrounds."
        Rectangle {
            width: ghostRow.implicitWidth + 48
            height: ghostRow.implicitHeight + 32
            radius: page.Ant.token.borderRadius
            color: "#bec8c8"
            RowLayout {
                id: ghostRow
                anchors.centerIn: parent
                spacing: 8
                Button { text: "Primary"; Ant.type: Ant.Primary; Ant.ghost: true }
                Button { text: "Default"; Ant.ghost: true }
                Button { text: "Dashed"; Ant.type: Ant.Dashed; Ant.ghost: true }
                Button { text: "Danger"; Ant.type: Ant.Primary; Ant.danger: true; Ant.ghost: true }
            }
        }
    }

    AntExample {
        title: "ToolButton and Qt idioms"
        description: "ToolButton is a text button; highlighted: true is the primary type, flat: true the text type."
        ToolButton { icon.name: "MenuOutlined" }
        ToolButton { text: "Edit"; icon.name: "EditOutlined" }
        Button { text: "highlighted"; highlighted: true }
        Button { text: "flat"; flat: true }
        Button { text: "Checkable"; checkable: true; icon.name: "PushpinOutlined" }
    }

    AntExample {
        title: "DelayButton"
        description: "Qt's hold-to-confirm button, drawn as an antd Button that fills while it is held "
                   + "(antd has none). Once full it fires activated() and stays checked; click it again to reset."
        DelayButton { text: "Hold to confirm" }
        DelayButton { text: "Hold to publish"; Ant.type: Ant.Primary; icon.name: "CloudUploadOutlined" }
        DelayButton { text: "Hold to delete"; delay: 1500; Ant.danger: true; icon.name: "DeleteOutlined" }
        DelayButton { text: "60% held"; progress: 0.6 }
        DelayButton { text: "60% held"; progress: 0.6; Ant.type: Ant.Primary }
        DelayButton { text: "Small"; Ant.size: Ant.Small }
        DelayButton { text: "Disabled"; enabled: false }
    }
}
