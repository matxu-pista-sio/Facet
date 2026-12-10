// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// A row of the Select family's lists: a Blueprint MenuItem in its
// "listoption" form (spec sections 15 and 39). 30px high, padding 4 8 with
// the text 20px in so a "small-tick" fits on the left of selected rows, an
// optional icon, the muted label on the right, the active (keyboard) row in
// blue and hover / pressed fills. Rows never take focus: the input keeps it.
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.ItemDelegate {
    id: row

    // The keyboard-active row (Blueprint's `active`).
    property bool active
    // Shows the tick (Blueprint's `selected` on a listoption item).
    property bool selected
    // Leaves room for the tick (20px); plain rows start at 8.
    property bool selectable: true
    // Muted text on the right (Blueprint's `label`).
    property string label
    property string iconName

    readonly property ThemeTokens __t: Tokens.of(Blueprint.dark)
    readonly property bool __dark: Blueprint.dark
    readonly property color __textColor: !enabled ? __t.textDisabled
                                       : active ? (__dark ? Colors.blue5 : Colors.blue2) : __t.text
    readonly property color __iconColor: !enabled ? __t.textDisabled
                                       : active || hovered ? __textColor : __t.icon
    // An active row's label takes the active color in the light theme only.
    readonly property color __labelColor: !enabled ? __t.textDisabled
                                        : active && !__dark ? __textColor : __t.textMuted

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    leftPadding: mirrored ? 8 : (selectable ? 20 : 8)
    rightPadding: mirrored ? (selectable ? 20 : 8) : 8
    topPadding: 4
    bottomPadding: 4
    spacing: 8
    focusPolicy: Qt.NoFocus
    hoverEnabled: true
    font.pixelSize: Tokens.fontSize

    Accessible.role: Accessible.ListItem
    Accessible.name: text
    Accessible.selected: selected

    contentItem: Item {
        id: content

        readonly property bool hasIcon: row.iconName.length > 0 && BlueprintIcons.contains(row.iconName)
        readonly property bool hasLabel: row.label.length > 0
        readonly property real iconSpace: hasIcon ? Tokens.iconSize + row.spacing : 0
        readonly property real labelSpace: hasLabel ? labelText.implicitWidth + row.spacing : 0

        implicitWidth: iconSpace + mainText.implicitWidth + labelSpace
        implicitHeight: 22

        Icon {
            visible: content.hasIcon
            name: row.iconName
            x: row.mirrored ? content.width - width : 0
            y: (content.height - height) / 2
            color: row.__iconColor
        }
        Text {
            id: mainText
            x: row.mirrored ? content.labelSpace : content.iconSpace
            width: Math.max(0, content.width - content.iconSpace - content.labelSpace)
            height: content.height
            text: row.text
            font: row.font
            color: row.__textColor
            elide: Text.ElideRight
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: row.mirrored ? Text.AlignRight : Text.AlignLeft
        }
        Text {
            id: labelText
            visible: content.hasLabel
            x: row.mirrored ? 0 : content.width - width
            height: content.height
            text: row.label
            font: row.font
            color: row.__labelColor
            verticalAlignment: Text.AlignVCenter
        }
    }

    // The selected tick, 2px from the row's edge.
    indicator: Icon {
        visible: row.selected && row.selectable
        x: row.mirrored ? row.width - width - 2 : 2
        y: (row.height - height) / 2
        name: "small-tick"
        color: row.active ? row.__textColor : row.enabled ? row.__t.icon : row.__t.textDisabled
    }

    background: Rectangle {
        implicitWidth: 100
        implicitHeight: 30
        radius: Tokens.radius
        color: {
            if (!row.enabled)
                return "transparent"
            if (row.active)
                return Tokens.alpha(Colors.blue3, row.__dark ? 0.2 : 0.1)
            if (row.down)
                return row.__t.rowPressed
            if (row.hovered)
                return row.__t.rowHover
            return "transparent"
        }
    }
}
