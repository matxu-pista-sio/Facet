// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// A scrollable Ant gallery page: a title, a description and AntExample boxes.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Facet.Ant

Flickable {
    id: root

    property string title
    property string description
    default property alias content: column.data

    clip: true
    contentWidth: width
    contentHeight: column.implicitHeight + 48
    boundsBehavior: Flickable.StopAtBounds

    ColumnLayout {
        id: column
        x: 32
        y: 24
        width: root.width - 64
        spacing: 24

        ColumnLayout {
            spacing: 8
            Label {
                text: root.title
                font.pixelSize: root.Ant.token.fontSizeHeading2
                font.weight: Font.DemiBold
                color: root.Ant.token.colorTextHeading
            }
            Label {
                visible: text.length > 0
                Layout.fillWidth: true
                text: root.description
                wrapMode: Text.Wrap
                color: root.Ant.token.colorTextSecondary
            }
        }
    }

    ScrollBar.vertical: ScrollBar { }
}
