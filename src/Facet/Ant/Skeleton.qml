// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// antd Skeleton: a placeholder (avatar, title and paragraph lines) shown
// while content loads.
//
//     Skeleton { }                                   // title + 3 lines
//     Skeleton { avatar: true; rows: 4; active: true }
//     Skeleton {
//         loading: busy                              // children show once loaded
//         Label { text: "Loaded content" }
//     }
//
// widths sets the paragraph line widths (pixels, or strings like "61%");
// by default the last line is 61% wide. round: true gives pill lines.
pragma ComponentBehavior: Bound
import QtQuick
import Facet.Ant

Item {
    id: root

    property bool active: false
    property bool loading: true
    property bool avatar: false
    // "circle" or "square"; antd squares the avatar when there is no paragraph.
    property string avatarShape: paragraph ? "circle" : "square"
    property bool title: true
    property bool paragraph: true
    property int rows: avatar && title ? 2 : 3
    property var widths: []
    property bool round: false
    default property alias content: contentHolder.data

    readonly property AntToken __t: Ant.token
    property real __phase: -3

    // avatar size "large" (controlHeightLG), header padding-right 16.
    readonly property real __avatarSize: __t.controlHeightLG
    readonly property real __lineHeight: __t.controlHeight / 2          // titleHeight, paragraphLiHeight
    readonly property real __blockRadius: round ? __lineHeight / 2 : __t.borderRadiusSM
    readonly property real __contentX: avatar ? __avatarSize + __t.padding : 0
    readonly property real __contentWidth: Math.max(0, width - __contentX)
    readonly property real __titleTop: avatar ? __t.marginSM : 0
    readonly property real __paragraphTop: title ? __titleTop + __lineHeight + __t.marginLG + __t.marginXXS : 0

    function __rowWidth(index: int): real {
        const w = root.widths
        let value
        if (Array.isArray(w))
            value = w[index]
        else if (index === root.rows - 1)
            value = w
        if (value === undefined && index === root.rows - 1 && (!(root.avatar && root.title) || root.rows >= 3))
            value = "61%"
        if (typeof value === "number")
            return Math.min(value, root.__contentWidth)
        if (typeof value === "string" && value.endsWith("%"))
            return root.__contentWidth * parseFloat(value) / 100
        return root.__contentWidth
    }

    implicitWidth: 320
    implicitHeight: loading
                    ? Math.max(avatar ? __avatarSize : 0,
                               paragraph ? __paragraphTop + rows * __lineHeight + (rows - 1) * __t.padding
                                         : (title ? __titleTop + __lineHeight : 0))
                    : contentHolder.childrenRect.height

    NumberAnimation on __phase {
        from: -3
        to: 0
        duration: 1400
        loops: Animation.Infinite
        running: root.active && root.loading && root.visible
        easing.type: Easing.Bezier
        easing.bezierCurve: [0.25, 0.1, 0.25, 1, 1, 1]   // CSS "ease"
    }

    Item {
        visible: root.loading
        anchors.fill: parent

        DataSkeletonBlock {
            visible: root.avatar
            width: root.__avatarSize
            height: root.__avatarSize
            radius: root.avatarShape === "circle" ? width / 2 : root.__t.borderRadiusSM
            token: root.__t
            active: root.active
            phase: root.__phase
        }
        DataSkeletonBlock {
            visible: root.title
            x: root.__contentX
            y: root.__titleTop
            width: root.__contentWidth * (root.avatar && root.paragraph ? 0.5 : root.paragraph ? 0.38 : 1)
            height: root.__lineHeight
            radius: root.__blockRadius
            token: root.__t
            active: root.active
            phase: root.__phase
        }
        Repeater {
            model: root.paragraph ? root.rows : 0
            delegate: DataSkeletonBlock {
                required property int index
                x: root.__contentX
                y: root.__paragraphTop + index * (root.__lineHeight + root.__t.padding)
                width: root.__rowWidth(index)
                height: root.__lineHeight
                radius: root.__blockRadius
                token: root.__t
                active: root.active
                phase: root.__phase
            }
        }
    }

    Item {
        id: contentHolder
        visible: !root.loading
        width: parent.width
        height: childrenRect.height
    }
}
