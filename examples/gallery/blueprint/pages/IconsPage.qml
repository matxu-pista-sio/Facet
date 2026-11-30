// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Facet.Blueprint
import Facet.Gallery

Item {
    id: page

    readonly property var allNames: BlueprintIcons.names
    readonly property var shown: {
        const q = search.text.trim().toLowerCase()
        return q.length === 0 ? allNames : allNames.filter(n => n.indexOf(q) >= 0)
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: 32
        anchors.rightMargin: 32
        anchors.topMargin: 24
        spacing: 16

        Label {
            text: "Icons"
            font.pixelSize: 28
            font.weight: Font.DemiBold
        }
        Label {
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            color: Tokens.of(page.Blueprint.dark).textMuted
            text: "The " + page.allNames.length + " Blueprint icons, bundled as a font. Use them with "
                  + "Icon { name: \"cog\" } or icon.name: \"cog\" on any button."
        }
        TextField {
            id: search
            Layout.preferredWidth: 320
            placeholderText: "Filter icons…"
        }
        GridView {
            id: grid
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            cellWidth: 120
            cellHeight: 76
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
                    spacing: 8
                    Icon {
                        Layout.alignment: Qt.AlignHCenter
                        name: cell.modelData
                        size: 20
                        color: Tokens.of(cell.Blueprint.dark).text
                    }
                    Label {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        text: cell.modelData
                        elide: Text.ElideMiddle
                        font.pixelSize: 12
                        color: Tokens.of(cell.Blueprint.dark).textMuted
                    }
                }
            }
        }
    }
}
