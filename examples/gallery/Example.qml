// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// One titled example box on a gallery page. Children flow left to right.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Facet.Blueprint

ColumnLayout {
    id: root

    property string title
    property string description
    default property alias content: flow.data
    property alias flow: flow

    Layout.fillWidth: true
    spacing: 8

    Label {
        text: root.title
        font.pixelSize: 16
        font.weight: Font.DemiBold
    }
    Label {
        visible: text.length > 0
        Layout.fillWidth: true
        text: root.description
        wrapMode: Text.Wrap
        color: Tokens.of(root.Blueprint.dark).textMuted
    }
    Frame {
        Layout.fillWidth: true
        Flow {
            id: flow
            width: parent.width
            spacing: 12
        }
    }
}
