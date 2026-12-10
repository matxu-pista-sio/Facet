// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The shortcut menu at the start of Blueprint's date pickers (spec section
// 38): at least 120px wide, 30px menu rows with radius 4; the chosen
// shortcut has the active (primary) look and shortcuts outside minDate /
// maxDate are disabled.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint
import "DateUtils.js" as DateUtils

Column {
    id: root

    // [{ label, dateRange: [start, end] }]
    property var shortcuts: []
    property int selectedIndex: -1
    property var minDate: null
    property var maxDate: null
    property bool dark
    property font font

    signal activated(int index)

    readonly property ThemeTokens __t: Tokens.of(dark)

    width: Math.max(120, implicitWidth)

    Repeater {
        model: root.shortcuts
        delegate: T.AbstractButton {
            id: row

            required property var modelData
            required property int index

            readonly property bool active: index === root.selectedIndex
            readonly property var range: modelData.dateRange || [null, null]

            width: root.width
            implicitWidth: contentItem.implicitWidth + leftPadding + rightPadding
            implicitHeight: 30
            leftPadding: 8
            rightPadding: 8
            enabled: (!range[0] || DateUtils.isDayInRange(range[0], root.minDate, root.maxDate))
                     && (!range[1] || DateUtils.isDayInRange(range[1], root.minDate, root.maxDate))
            focusPolicy: Qt.TabFocus
            text: modelData.label
            font: root.font
            onClicked: root.activated(index)

            Accessible.role: Accessible.MenuItem
            Accessible.checkable: true
            Accessible.checked: active

            contentItem: Text {
                text: row.text
                font: row.font
                elide: Text.ElideRight
                verticalAlignment: Text.AlignVCenter
                color: !row.enabled ? root.__t.textDisabled
                     : row.active ? Tokens.intentTextColor(Blueprint.Primary, root.dark)
                     : root.__t.text
            }

            background: Rectangle {
                radius: Tokens.radius
                color: !row.enabled ? "transparent"
                     : row.active ? Tokens.alpha(Colors.blue3, root.dark ? 0.2 : 0.1)
                     : row.down ? root.__t.rowPressed
                     : row.hovered ? root.__t.rowHover
                     : "transparent"

                FocusRing {
                    visible: row.visualFocus
                    targetRadius: Tokens.radius
                    border.color: root.__t.focus
                }
            }
        }
    }
}
