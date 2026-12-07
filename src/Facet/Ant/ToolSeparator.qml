// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// ToolSeparator: antd's vertical Divider (divider/style): a 1px colorSplit
// line 0.9em high with marginXS (8px) on both sides. A horizontal separator
// is a full-width 1px line with 8px above and below.
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.ToolSeparator {
    id: control

    readonly property AntToken __t: Ant.token

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    topPadding: vertical ? 0 : __t.marginXS
    bottomPadding: topPadding
    leftPadding: vertical ? __t.marginXS : 0
    rightPadding: leftPadding

    contentItem: Item {
        implicitWidth: control.vertical ? control.__t.lineWidth : 200
        implicitHeight: control.vertical ? Math.round(control.__t.fontSize * 0.9) : control.__t.lineWidth

        Rectangle {
            anchors.centerIn: parent
            width: control.vertical ? control.__t.lineWidth : parent.width
            height: control.vertical ? parent.implicitHeight : control.__t.lineWidth
            color: control.__t.colorSplit
        }
    }
}
