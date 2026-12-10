// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The antd Table sorter (table/style/sorter.js): CaretUpOutlined over
// CaretDownOutlined (fontSizeIcon each, the second pulled up by 0.3em), the
// active direction in colorPrimary and the others in headerIconColor
// (colorIcon at opacityLoading), headerIconHoverColor while the header is
// hovered, with a motionDurationSlow color transition.
import QtQuick
import Facet.Ant

Item {
    id: root

    required property AntToken token
    // "ascend", "descend" or "" (not sorted).
    property string order
    property bool hovered
    property bool showUp: true
    property bool showDown: true

    readonly property real __size: token.fontSizeIcon
    readonly property color __iconColor: {
        const c = hovered ? token.colorIconHover : token.colorIcon
        return Qt.rgba(c.r, c.g, c.b, c.a * token.opacityLoading)
    }

    implicitWidth: __size
    implicitHeight: showUp && showDown ? 2 * __size - 0.3 * __size : __size

    Icon {
        visible: root.showUp
        name: "CaretUpOutlined"
        size: root.__size
        color: root.order === "ascend" ? root.token.colorPrimary : root.__iconColor
        Behavior on color {
            ColorAnimation { duration: root.token.motionDurationSlow }
        }
    }
    Icon {
        visible: root.showDown
        y: root.showUp ? root.__size * 0.7 : 0
        name: "CaretDownOutlined"
        size: root.__size
        color: root.order === "descend" ? root.token.colorPrimary : root.__iconColor
        Behavior on color {
            ColorAnimation { duration: root.token.motionDurationSlow }
        }
    }
}
