// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Content of antd buttons: [loading or icon] gap [text]. `iconName` takes an
// Ant icon name (React component name); any other name or `iconSource` uses
// Qt's theme / image icons.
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
    property real spacing: 8
    property bool loading
    property bool mirrored

    readonly property bool hasAntIcon: iconName.length > 0 && AntIcons.contains(iconName)
    readonly property bool hasImageIcon: !hasAntIcon && (iconSource.toString().length > 0 || iconName.length > 0)
    readonly property bool showIcon: loading || (display !== T.AbstractButton.TextOnly && (hasAntIcon || hasImageIcon))
    readonly property bool showText: display !== T.AbstractButton.IconOnly && text.length > 0
    readonly property bool vertical: display === T.AbstractButton.TextUnderIcon

    implicitWidth: vertical ? Math.max(showIcon ? iconSize : 0, showText ? label.implicitWidth : 0)
                            : (showIcon ? iconSize : 0) + (showText ? label.implicitWidth : 0)
                              + (showIcon && showText ? spacing : 0)
    implicitHeight: vertical ? (showIcon ? iconSize : 0) + (showText ? label.implicitHeight : 0) + (showIcon && showText ? 4 : 0)
                             : Math.max(showIcon ? iconSize : 0, showText ? label.implicitHeight : 0)

    Grid {
        id: grid
        columns: root.vertical ? 1 : 2
        rowSpacing: 4
        columnSpacing: root.spacing
        horizontalItemAlignment: Grid.AlignHCenter
        verticalItemAlignment: Grid.AlignVCenter
        layoutDirection: root.mirrored ? Qt.RightToLeft : Qt.LeftToRight
        x: Math.max(0, Math.round((root.width - width) / 2))
        y: Math.round((root.height - height) / 2)

        Icon {
            visible: root.loading || (root.showIcon && root.hasAntIcon)
            name: root.loading ? "LoadingOutlined" : root.iconName
            spin: root.loading
            size: root.iconSize
            color: root.color
        }
        IconImage {
            visible: !root.loading && root.showIcon && root.hasImageIcon
            name: root.hasAntIcon ? "" : root.iconName
            source: root.iconSource
            sourceSize.width: root.iconSize
            sourceSize.height: root.iconSize
            color: root.color
        }
        Text {
            id: label
            visible: root.showText
            width: Math.max(0, Math.min(implicitWidth, root.width - (root.showIcon && !root.vertical ? root.iconSize + root.spacing : 0)))
            text: root.text
            font: root.font
            color: root.color
            elide: Text.ElideRight
        }
    }
}
