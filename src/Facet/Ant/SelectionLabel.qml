// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The label of a checkbox, radio or switch: one antd line box
// (fontSize * lineHeight, 22px) high, or nothing when there is no text, so
// a label-less switch keeps the track's own height.
import QtQuick

Item {
    id: root

    property string text
    property font font
    property color color
    property real lineHeight: 1.5714
    property real leftPadding
    property real rightPadding

    readonly property bool hasText: text.length > 0

    // The paddings hold the indicator, so they count even without text.
    implicitWidth: leftPadding + (hasText ? label.implicitWidth : 0) + rightPadding
    implicitHeight: hasText ? Math.max(Math.ceil(font.pixelSize * lineHeight), label.implicitHeight) : 0

    Text {
        id: label
        x: root.leftPadding
        width: Math.max(0, root.width - root.leftPadding - root.rightPadding)
        height: root.height
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        text: root.text
        font: root.font
        color: root.color
    }
}
