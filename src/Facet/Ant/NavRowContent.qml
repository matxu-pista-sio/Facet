// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Content of antd menu rows (menu/style): [icon] 10px [label ...] [right].
// Left aligned; the label elides. `iconName` takes an Ant icon name; any
// other name or `iconSource` falls back to Qt's theme / image icons.
import QtQuick
import QtQuick.Controls.impl
import QtQuick.Templates as T
import Facet.Ant

Item {
    id: root

    property string text
    property string iconName
    property url iconSource
    property int display: T.AbstractButton.TextBesideIcon
    property font font
    property color color
    property int iconSize: 14
    property real spacing: 10
    property bool mirrored
    // Reserved room on the trailing side (submenu arrows, shortcuts).
    property real trailing: 0

    readonly property bool hasAntIcon: iconName.length > 0 && AntIcons.contains(iconName)
    readonly property bool hasImageIcon: !hasAntIcon && (iconSource.toString().length > 0 || iconName.length > 0)
    readonly property bool showIcon: display !== T.AbstractButton.TextOnly && (hasAntIcon || hasImageIcon)
    readonly property bool showText: display !== T.AbstractButton.IconOnly && text.length > 0

    implicitWidth: (showIcon ? iconSize : 0) + (showText ? label.implicitWidth : 0)
                   + (showIcon && showText ? spacing : 0) + trailing
    implicitHeight: Math.max(showIcon ? iconSize : 0, showText ? label.implicitHeight : 0)

    Row {
        id: row
        spacing: root.spacing
        layoutDirection: root.mirrored ? Qt.RightToLeft : Qt.LeftToRight
        anchors.verticalCenter: parent.verticalCenter
        x: root.mirrored ? root.width - width : 0

        Icon {
            visible: root.showIcon && root.hasAntIcon
            anchors.verticalCenter: parent.verticalCenter
            name: root.iconName
            size: root.iconSize
            color: root.color
        }
        IconImage {
            visible: root.showIcon && root.hasImageIcon
            anchors.verticalCenter: parent.verticalCenter
            name: root.hasAntIcon ? "" : root.iconName
            source: root.iconSource
            sourceSize.width: root.iconSize
            sourceSize.height: root.iconSize
            color: root.color
        }
        Text {
            id: label
            visible: root.showText
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(0, Math.min(implicitWidth,
                                        root.width - root.trailing - (root.showIcon ? root.iconSize + root.spacing : 0)))
            text: root.text
            font: root.font
            color: root.color
            elide: Text.ElideRight
        }
    }
}
