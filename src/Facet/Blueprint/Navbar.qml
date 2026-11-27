// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint Navbar: a 50px application bar made of NavbarGroups.
//
//     Navbar {
//         Layout.fillWidth: true
//         NavbarGroup {
//             NavbarHeading { text: "Blueprint" }
//             NavbarDivider { }
//             ToolButton { icon.name: "home"; text: "Home" }
//             ToolButton { icon.name: "document"; text: "Files" }
//         }
//         NavbarGroup {
//             align: Qt.AlignRight
//             ToolButton { icon.name: "user" }
//             ToolButton { icon.name: "cog" }
//         }
//     }
//
// It works as an ApplicationWindow header too. Spec section 22.
import QtQuick
import QtQuick.Layouts
import Facet.Blueprint

Item {
    id: root

    default property alias groups: layout.data

    implicitWidth: layout.implicitWidth + 32
    implicitHeight: 50
    z: 10

    SurfaceBackground {
        anchors.fill: parent
        dark: root.Blueprint.dark
        color: Tokens.of(root.Blueprint.dark).surface
        radius: 0
        elevation: 1
    }

    RowLayout {
        id: layout
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 16
        spacing: 0
    }
}
