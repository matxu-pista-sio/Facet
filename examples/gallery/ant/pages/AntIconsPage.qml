// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Facet.Ant

Item {
    id: page

    property string theme: "Outlined"
    readonly property var shown: {
        const q = search.text.trim().toLowerCase()
        return AntIcons.names.filter(n => n.endsWith(page.theme) && (q.length === 0 || n.toLowerCase().indexOf(q) >= 0))
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: 32
        anchors.rightMargin: 32
        anchors.topMargin: 24
        spacing: 16

        Label {
            text: "Icons"
            font.pixelSize: page.Ant.token.fontSizeHeading2
            font.weight: Font.DemiBold
            color: page.Ant.token.colorTextHeading
        }
        Label {
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            color: page.Ant.token.colorTextSecondary
            text: "The " + AntIcons.names.length + " Ant Design icons, bundled as fonts. Use them by their "
                  + "React component name: Icon { name: \"SearchOutlined\" } or icon.name: \"SearchOutlined\" on any button."
        }
        RowLayout {
            spacing: 12
            TextField {
                id: search
                Layout.preferredWidth: 320
                placeholderText: "Search icons…"
            }
            Repeater {
                model: ["Outlined", "Filled", "TwoTone"]
                delegate: Button {
                    required property string modelData
                    text: modelData
                    checkable: true
                    checked: page.theme === modelData
                    Ant.type: checked ? Ant.Primary : Ant.Default
                    onClicked: page.theme = modelData
                }
            }
        }
        GridView {
            id: grid
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            cellWidth: 140
            cellHeight: 96
            model: page.shown
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: ScrollBar { }
            delegate: Item {
                id: cell
                required property string modelData
                width: grid.cellWidth
                height: grid.cellHeight
                ColumnLayout {
                    anchors.centerIn: parent
                    width: parent.width - 8
                    spacing: 10
                    Icon {
                        Layout.alignment: Qt.AlignHCenter
                        name: cell.modelData
                        size: 32
                    }
                    Label {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        text: cell.modelData
                        elide: Text.ElideMiddle
                        font.pixelSize: page.Ant.token.fontSizeSM
                        color: page.Ant.token.colorTextSecondary
                    }
                }
            }
        }
    }
}
