// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Left-aligned [icon] text of a selection delegate row. `iconName` takes an
// Ant icon name; `iconSource` or other names use Qt's icon lookup. The
// paddings reserve room for the indicator on the right (or left, mirrored).
import QtQuick
import QtQuick.Controls.impl
import Facet.Ant

Item {
    id: root

    property string text
    property string iconName
    property url iconSource
    property font font
    property color color
    property real iconSize: 14
    property real spacing: 8
    property real leftPadding
    property real rightPadding
    property bool mirrored

    readonly property bool hasAntIcon: iconName.length > 0 && AntIcons.contains(iconName)
    readonly property bool hasImageIcon: !hasAntIcon && (iconSource.toString().length > 0 || iconName.length > 0)
    readonly property bool hasIcon: hasAntIcon || hasImageIcon

    implicitWidth: leftPadding + (hasIcon ? iconSize + spacing : 0) + label.implicitWidth + rightPadding
    implicitHeight: Math.max(hasIcon ? iconSize : 0, label.implicitHeight)

    Row {
        x: root.leftPadding
        width: Math.max(0, root.width - root.leftPadding - root.rightPadding)
        height: root.height
        spacing: root.spacing
        layoutDirection: root.mirrored ? Qt.RightToLeft : Qt.LeftToRight

        Icon {
            visible: root.hasAntIcon
            anchors.verticalCenter: parent.verticalCenter
            name: root.iconName
            size: root.iconSize
            color: root.color
        }
        IconImage {
            visible: root.hasImageIcon
            anchors.verticalCenter: parent.verticalCenter
            name: root.hasAntIcon ? "" : root.iconName
            source: root.iconSource
            sourceSize.width: root.iconSize
            sourceSize.height: root.iconSize
            color: root.color
        }
        Text {
            id: label
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(0, parent.width - (root.hasIcon ? root.iconSize + root.spacing : 0))
            text: root.text
            font: root.font
            color: root.color
            elide: Text.ElideRight
            horizontalAlignment: root.mirrored ? Text.AlignRight : Text.AlignLeft
        }
    }
}
