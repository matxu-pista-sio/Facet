// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import Facet.Blueprint

Page {
    id: root
    property string page
    property string themeName: "system"
    property bool bare

    Blueprint.theme: themeName === "dark" ? Blueprint.Dark
                   : themeName === "light" ? Blueprint.Light : Blueprint.System

    Column {
        anchors.centerIn: parent
        spacing: 10
        Text { text: BlueprintIcons.glyph("cog") + " " + BlueprintIcons.glyph("tick"); font.family: BlueprintIcons.family16; font.pixelSize: 32; color: Colors.blue3 }
        Button { text: "Hello" }
        Item { width: 120; height: 60; RectangularShadow { anchors.fill: r; radius: 4; blur: 24; offset.y: 8; color: "#a0000000" } Rectangle { id: r; anchors.fill: parent; radius: 4; color: "white" } }
    }
}
