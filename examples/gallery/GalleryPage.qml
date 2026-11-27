// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// A scrollable gallery page: a title, a description and Example sections.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Facet.Blueprint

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
            spacing: 4
            Label {
                text: root.title
                font.pixelSize: 28
                font.weight: Font.DemiBold
            }
            Label {
                visible: text.length > 0
                Layout.fillWidth: true
                text: root.description
                wrapMode: Text.Wrap
                color: Tokens.of(root.Blueprint.dark).textMuted
            }
        }
    }

    ScrollBar.vertical: ScrollBar { }
}
