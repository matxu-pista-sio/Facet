// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Content of Blueprint buttons and button-like items: [icon] [text] [right icon],
// with Blueprint's 8px gap, optional TextUnderIcon layout and a loading spinner.
// `iconName` takes a Blueprint icon name; any other name or `iconSource`
// falls back to Qt's theme/image icons.
import QtQuick
import QtQuick.Controls.impl
import QtQuick.Templates as T
import Facet.Blueprint

Item {
    id: root

    property string text
    property string iconName
    property url iconSource
    property string rightIconName
    property int display: T.AbstractButton.TextBesideIcon
    property font font
    property color color
    property color iconColor
    property int iconSize: Tokens.iconSize
    property real spacing: 8
    property int alignment: Qt.AlignHCenter
    property bool loading
    // Spinner colors inside intent buttons follow the text (white on blue).
    property bool tintSpinner
    property int textFormat: Text.AutoText

    readonly property bool hasBlueprintIcon: iconName.length > 0 && BlueprintIcons.contains(iconName)
    readonly property bool hasImageIcon: !hasBlueprintIcon && (iconSource.toString().length > 0 || iconName.length > 0)
    readonly property bool showIcon: display !== T.AbstractButton.TextOnly && (hasBlueprintIcon || hasImageIcon)
    readonly property bool showText: display !== T.AbstractButton.IconOnly && text.length > 0
    readonly property bool showRightIcon: rightIconName.length > 0 && display !== T.AbstractButton.IconOnly
    readonly property bool vertical: display === T.AbstractButton.TextUnderIcon

    // Computed from implicit sizes (not the Grid) so the label can elide
    // without a binding loop.
    readonly property int __parts: (showIcon ? 1 : 0) + (showText ? 1 : 0) + (showRightIcon ? 1 : 0)
    implicitWidth: vertical
        ? Math.max(showIcon ? iconSize : 0, showText ? label.implicitWidth : 0)
        : (showIcon ? iconSize : 0) + (showText ? label.implicitWidth : 0)
          + (showRightIcon ? iconSize : 0) + Math.max(0, __parts - 1) * spacing
    implicitHeight: vertical
        ? (showIcon ? iconSize : 0) + (showText ? label.implicitHeight : 0) + (showIcon && showText ? grid.rowSpacing : 0)
        : Math.max(showIcon || showRightIcon ? iconSize : 0, showText ? label.implicitHeight : 0)

    Grid {
        id: grid
        opacity: root.loading ? 0 : 1
        columns: root.vertical ? 1 : 3
        rowSpacing: 4
        columnSpacing: root.spacing
        horizontalItemAlignment: Grid.AlignHCenter
        verticalItemAlignment: Grid.AlignVCenter
        y: Math.round((root.height - height) / 2)
        x: {
            const free = root.width - width
            if (free <= 0 || root.alignment & Qt.AlignLeft)
                return 0
            if (root.alignment & Qt.AlignRight)
                return free
            return Math.round(free / 2)
        }

        Icon {
            visible: root.showIcon && root.hasBlueprintIcon
            name: root.iconName
            size: root.iconSize
            color: root.iconColor
        }
        IconImage {
            visible: root.showIcon && root.hasImageIcon
            name: root.hasBlueprintIcon ? "" : root.iconName
            source: root.iconSource
            sourceSize.width: root.iconSize
            sourceSize.height: root.iconSize
            color: root.iconColor
        }
        Text {
            id: label
            visible: root.showText
            readonly property real fixedWidth: (root.showIcon ? root.iconSize + root.spacing : 0)
                                                + (root.showRightIcon ? root.iconSize + root.spacing : 0)
            width: root.vertical ? Math.min(implicitWidth, root.width)
                                 : Math.max(0, Math.min(implicitWidth, root.width - fixedWidth))
            text: root.text
            font: root.font
            color: root.color
            elide: Text.ElideRight
            textFormat: root.textFormat
        }
        Icon {
            visible: root.showRightIcon
            name: root.rightIconName
            size: root.iconSize
            color: root.iconColor
        }
    }

    Spinner {
        visible: root.loading
        running: root.loading
        anchors.centerIn: parent
        size: 20
        color: root.tintSpinner ? root.color : Tokens.of(root.Blueprint.dark).meter
        trackColor: root.tintSpinner ? Tokens.alpha(root.color, 0.2) : Tokens.of(root.Blueprint.dark).track
    }
}
