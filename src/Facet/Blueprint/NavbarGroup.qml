// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// A group of items in a Navbar. `align: Qt.AlignRight` pushes the group to
// the right edge. See Navbar for an example. Spec section 22.
import QtQuick
import QtQuick.Layouts
import Facet.Blueprint

Item {
    id: root

    property int align: Qt.AlignLeft
    default property alias items: row.data

    Layout.fillWidth: align === Qt.AlignRight
    Layout.fillHeight: true
    implicitWidth: row.implicitWidth
    implicitHeight: 50

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: root.align === Qt.AlignRight ? undefined : parent.left
        anchors.right: root.align === Qt.AlignRight ? parent.right : undefined
        spacing: 0
    }
}
