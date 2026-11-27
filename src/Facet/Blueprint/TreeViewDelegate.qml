// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// TreeView rows drawn like Blueprint's Tree (spec section 25): 30px rows,
// 22px indent per level, a chevron caret in a 30px hit box that turns
// over 200 ms, row hover and blue selected rows.
//
// Optional model roles:
//   - `decoration`: a Blueprint icon name shown before the label
//     ("folder-close" switches to "folder-open" when expanded);
//   - `secondaryLabel`: muted text at the right end of the row.
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.TreeViewDelegate {
    id: control

    required property int row
    required property var model

    readonly property ThemeTokens __t: Tokens.of(Blueprint.dark)
    readonly property real __contentIndent: !isTreeNode ? 0 : depth * indentation + 30
    readonly property string __iconName: {
        const d = control.model.decoration
        if (typeof d !== "string" || !BlueprintIcons.contains(d))
            return ""
        return d === "folder-close" && control.expanded ? "folder-open" : d
    }
    readonly property string __secondary: {
        const s = control.model.secondaryLabel
        return s === undefined || s === null ? "" : String(s)
    }
    readonly property color __textColor: !enabled ? __t.textDisabled
                                       : highlighted ? Colors.white : __t.text

    implicitWidth: leftPadding + implicitContentWidth + rightPadding
    implicitHeight: 30

    indentation: 22
    leftMargin: 0
    rightMargin: 0
    spacing: 0
    leftPadding: !mirrored ? __contentIndent : 4
    rightPadding: !mirrored ? 4 : __contentIndent
    topPadding: 0
    bottomPadding: 0
    font.pixelSize: Tokens.fontSize

    highlighted: control.selected
                 || ((control.treeView.selectionBehavior === TableView.SelectRows
                      || control.treeView.selectionBehavior === TableView.SelectionDisabled)
                     && control.row === control.treeView.currentRow
                     && !control.treeView.selectionModel)

    indicator: Item {
        readonly property real __indent: control.depth * control.indentation
        x: !control.mirrored ? __indent : control.width - __indent - width
        implicitWidth: 30
        implicitHeight: 30
        visible: control.isTreeNode && control.hasChildren

        HoverHandler { id: caretHover }

        Icon {
            anchors.centerIn: parent
            name: "chevron-right"
            rotation: control.expanded ? 90 : (control.mirrored ? 180 : 0)
            color: control.highlighted ? Colors.white
                 : caretHover.hovered ? control.__t.text : control.__t.icon
            Behavior on rotation {
                NumberAnimation {
                    duration: Tokens.layoutTransitionDuration
                    easing.type: Easing.Bezier
                    easing.bezierCurve: Tokens.easeCurve
                }
            }
        }
    }

    background: Rectangle {
        implicitHeight: 30
        color: control.highlighted ? Colors.blue3
             : control.hovered && control.enabled ? (control.Blueprint.dark ? Tokens.alpha(Colors.gray1, 0.3)
                                                                            : Tokens.alpha(Colors.gray3, 0.15))
             : "transparent"

        FocusRing {
            visible: control.current && control.treeView.activeFocus
            offset: -2
            targetRadius: 0
            border.color: control.__t.focus
        }
    }

    contentItem: Item {
        implicitWidth: (icon.visible ? icon.implicitWidth + row.spacing : 0) + label.implicitWidth
                       + (secondary.visible ? secondary.implicitWidth + 8 + row.spacing : 0)
        implicitHeight: 30
        visible: !control.editing

        Row {
            id: row
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            spacing: 8

            Icon {
                id: icon
                anchors.verticalCenter: parent.verticalCenter
                visible: control.__iconName.length > 0
                name: control.__iconName
                color: control.highlighted ? Colors.white : control.__t.icon
            }
            Text {
                id: label
                anchors.verticalCenter: parent.verticalCenter
                width: Math.max(0, Math.min(implicitWidth,
                                            row.width - (icon.visible ? icon.width + row.spacing : 0)
                                            - (secondary.visible ? secondary.implicitWidth + 8 + row.spacing : 0)))
                text: control.model.display ?? ""
                font: control.font
                color: control.__textColor
                elide: Text.ElideRight
            }
        }
        Text {
            id: secondary
            anchors.right: parent.right
            anchors.rightMargin: 4
            anchors.verticalCenter: parent.verticalCenter
            visible: control.__secondary.length > 0
            text: control.__secondary
            font: control.font
            color: control.highlighted ? Colors.white : control.__t.textMuted
        }
    }
}
