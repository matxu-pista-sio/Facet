// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint ControlGroup: inputs, selects and buttons in a row, 2px apart.
//
//     ControlGroup {
//         ComboBox { model: ["Name", "Date"] }
//         TextField { placeholderText: "Search…" }
//         Button { icon.name: "arrow-right" }
//     }
//     ControlGroup { fill: true; Layout.fillWidth: true; ... }   // children share the width
//     ControlGroup { vertical: true; ... }
//
// Spec section 3.
import QtQuick
import QtQuick.Layouts
import Facet.Blueprint

Item {
    id: root

    property bool vertical
    // Stretch every child to share the group's width.
    property bool fill
    default property alias controls: layout.data

    implicitWidth: layout.implicitWidth
    implicitHeight: layout.implicitHeight

    GridLayout {
        id: layout
        anchors.fill: parent
        flow: root.vertical ? GridLayout.TopToBottom : GridLayout.LeftToRight
        columnSpacing: 2
        rowSpacing: 2
        onChildrenChanged: Qt.callLater(root.__update)
    }

    onVerticalChanged: __update()
    onFillChanged: __update()
    Component.onCompleted: __update()

    function __update() {
        for (const c of layout.children) {
            if (root.vertical || root.fill)
                c.Layout.fillWidth = true
            // Focused inputs on top, as in Blueprint.
            if (c.activeFocus !== undefined)
                c.z = Qt.binding(() => c.activeFocus ? 14 : 2)
        }
    }
}
