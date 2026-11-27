// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// A Blueprint icon, drawn from the bundled icon font.
//
//     Icon { name: "cog" }
//     Icon { name: "warning-sign"; size: 20; Blueprint.intent: Blueprint.Warning }
//
// Browse all 706 names in the gallery's Icons page or at
// https://blueprintjs.com/docs/#icons/icons-list
import QtQuick
import Facet.Blueprint

Item {
    id: root

    // Icon name, e.g. "add", "chevron-right". Unknown names render nothing.
    property string name
    // Pixel size. 16 and 20 have pixel-hinted glyphs; other sizes scale.
    property int size: Tokens.iconSize
    property color color: Blueprint.intent !== Blueprint.NoIntent
                          ? Tokens.intentTextColor(Blueprint.intent, Blueprint.dark)
                          : Tokens.of(Blueprint.dark).icon

    readonly property bool valid: name.length > 0 && BlueprintIcons.contains(name)

    implicitWidth: valid ? size : 0
    implicitHeight: valid ? size : 0
    Accessible.ignored: true

    Text {
        anchors.fill: parent
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        lineHeightMode: Text.FixedHeight
        lineHeight: root.size
        text: BlueprintIcons.glyph(root.name)
        font.family: root.size >= 20 ? BlueprintIcons.family20 : BlueprintIcons.family16
        font.pixelSize: root.size
        font.hintingPreference: Font.PreferNoHinting
        color: root.color
    }
}
