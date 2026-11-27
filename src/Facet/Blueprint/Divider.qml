// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint Divider: a 1px separator line with a 4px margin on each side.
//
//     ColumnLayout { Label { text: "Above" } Divider { Layout.fillWidth: true } Label { text: "Below" } }
//     RowLayout { Button { text: "A" } Divider { vertical: true; Layout.fillHeight: true } Button { text: "B" } }
//
// Spec section 24.
import QtQuick
import Facet.Blueprint

Item {
    id: root

    property bool vertical
    property int margin: 4

    implicitWidth: vertical ? 1 + 2 * margin : 2 * margin
    implicitHeight: vertical ? 2 * margin : 1 + 2 * margin

    Rectangle {
        x: root.vertical ? root.margin : 0
        y: root.vertical ? 0 : root.margin
        width: root.vertical ? 1 : root.width
        height: root.vertical ? root.height : 1
        color: Tokens.of(root.Blueprint.dark).divider
    }
}
