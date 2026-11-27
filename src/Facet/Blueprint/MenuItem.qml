// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint MenuItem (spec section 15): 30px rows with radius 4, a muted
// 16px icon that takes the text color on hover, a caret for submenus, a tick
// column for checkable items and intent colors via Blueprint.intent.
//
//     MenuItem { text: "Delete"; icon.name: "trash"; Blueprint.intent: Blueprint.Danger }
//
// An Action's shortcut, when given as a string, shows as the muted label.
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.MenuItem {
    id: control

    readonly property ThemeTokens __t: Tokens.of(Blueprint.dark)
    readonly property int __intent: Blueprint.intent
    readonly property bool __hasIntent: __intent !== Blueprint.NoIntent
    readonly property bool __hover: enabled && (highlighted || hovered || (subMenu !== null && subMenu.visible))
    readonly property bool __down: enabled && down
    readonly property color __textColor: !enabled ? __t.textDisabled
        : __hasIntent ? (__down ? Tokens.intentPressedTextColor(__intent, Blueprint.dark)
                                : Tokens.intentTextColor(__intent, Blueprint.dark))
        : __t.text
    readonly property color __iconColor: !enabled ? __t.textDisabled
        : __hasIntent || __hover ? __textColor : __t.icon
    readonly property string __label: action && typeof action.shortcut === "string" ? action.shortcut : ""
    readonly property int __height: Tokens.controlHeight(Blueprint.size)

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding,
                             implicitIndicatorHeight + topPadding + bottomPadding)

    topPadding: Blueprint.size === Blueprint.Small ? 2 : Blueprint.size === Blueprint.Large ? 9 : 4
    bottomPadding: topPadding
    leftPadding: 8
    rightPadding: 8
    spacing: 8
    font.pixelSize: Tokens.fontSizeFor(Blueprint.size)
    icon.width: Tokens.iconSize
    icon.height: Tokens.iconSize
    icon.color: __iconColor

    contentItem: Item {
        readonly property real leading: control.checkable ? Tokens.iconSize + control.spacing : 0
        readonly property real trailingWidth: trailing.implicitWidth > 0 ? trailing.implicitWidth + control.spacing : 0

        implicitWidth: leading + content.implicitWidth + trailingWidth
        implicitHeight: Math.max(content.implicitHeight, Tokens.iconSize)

        ButtonContent {
            id: content
            x: parent.leading
            width: parent.width - parent.leading - parent.trailingWidth
            height: parent.height
            alignment: Qt.AlignLeft
            text: control.text
            font: control.font
            color: control.__textColor
            iconName: control.icon.name
            iconSource: control.icon.source
            iconColor: control.icon.color
            iconSize: control.icon.width
            display: control.display
            spacing: control.spacing
        }

        Row {
            id: trailing
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: control.spacing
            Text {
                visible: control.__label.length > 0
                text: control.__label
                font: control.font
                color: control.enabled ? (control.__hasIntent ? control.__textColor : control.__t.textMuted)
                                       : control.__t.textDisabled
            }
            Icon {
                visible: control.subMenu !== null
                name: "caret-right"
                color: control.enabled ? (control.__hasIntent ? control.__textColor : control.__t.icon)
                                       : control.__t.textDisabled
            }
        }
    }

    // Checkable items: a tick column on the left (Blueprint "selectable" items).
    indicator: Icon {
        x: control.mirrored ? control.width - width - control.leftPadding : control.leftPadding
        y: control.topPadding + (control.availableHeight - height) / 2
        visible: control.checkable && control.checked
        name: "tick"
        color: control.__iconColor
    }

    arrow: null

    background: Rectangle {
        implicitWidth: 172
        implicitHeight: control.__height
        radius: Tokens.radius
        color: {
            if (!control.enabled)
                return "transparent"
            const d = control.Blueprint.dark
            if (control.__hasIntent) {
                const c = Tokens.intentColor(control.__intent)
                if (control.__down)
                    return Tokens.alpha(c, d ? 0.3 : 0.2)
                if (control.__hover)
                    return Tokens.alpha(c, d ? 0.2 : 0.1)
                return "transparent"
            }
            if (control.__down)
                return control.__t.rowPressed
            if (control.__hover)
                return control.__t.rowHover
            return "transparent"
        }

        // Drawn on the row (not outside it) so the menu's clipping keeps it.
        FocusRing {
            visible: control.visualFocus
            offset: -2
            targetRadius: 2
            border.color: control.__t.focus
        }
    }
}
