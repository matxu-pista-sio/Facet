// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The CSS-drawn arrows of antd's picker header (pickerControlIconSize 7px
// squares with pickerControlIconBorderWidth 1.5px top and start borders,
// rotated -45deg or 135deg); `doubled` adds the second chevron of the
// super (year) buttons, offset by pickerControlIconMargin.
pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: root

    property color color
    property bool doubled
    // Points to the end (next) instead of the start (prev).
    property bool next
    property real size: 7
    property real offset: 4

    // Browsers snap the 1.5px border to whole device pixels.
    readonly property real __dpr: Screen.devicePixelRatio > 0 ? Screen.devicePixelRatio : 1
    readonly property real __line: Math.max(1, Math.floor(1.5 * __dpr)) / __dpr

    implicitWidth: size
    implicitHeight: size
    rotation: next ? 135 : -45

    Repeater {
        model: root.doubled ? 2 : 1

        Item {
            required property int index
            x: index * root.offset
            y: index * root.offset
            width: root.size
            height: root.size

            Rectangle {
                width: root.size
                height: root.__line
                color: root.color
                antialiasing: true
            }
            Rectangle {
                width: root.__line
                height: root.size
                color: root.color
                antialiasing: true
            }
        }
    }
}
