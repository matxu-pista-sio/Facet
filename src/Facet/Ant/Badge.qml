// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Badge: a count or dot on the corner of its child, or a status dot.
//
//     Badge { count: 5; Avatar { shape: "square"; Ant.size: Ant.Large } }
//     Badge { count: 100; Avatar { } }                    // "99+"
//     Badge { dot: true; Icon { name: "NotificationOutlined"; size: 16 } }
//     Badge { count: 25 }                                  // standalone count
//     Badge { count: 0; showZero: true }
//     Badge { count: 7; color: "#faad14" }
//     Badge { status: "processing"; text: "Processing" }  // status dot + text
//     Badge { count: 5; Ant.size: Ant.Small; Avatar { } }
//
// The count sits on the child's top-right corner (moved by `offset`). It
// hides at 0 unless showZero, and shows overflowCount + "+" above
// overflowCount. status: success, processing (with its ripple), default,
// error or warning. color: a preset name, a status or any color.
pragma ComponentBehavior: Bound
import QtQuick
import Facet.Ant

Item {
    id: root

    // -1 = no count (a lone `dot` then still shows).
    property int count: -1
    property int overflowCount: 99
    property bool dot
    property bool showZero
    property point offset: Qt.point(0, 0)
    property string status
    property string text
    property string color
    // Shown instead of the number when set (antd's count={<node>} for text).
    property string countText
    default property alias content: holder.data

    readonly property AntToken __t: Ant.token
    readonly property DisplayColors __colors: DisplayColors { token: root.__t }
    readonly property bool __hasChild: holder.children.length > 0
    readonly property bool __statusMode: !__hasChild && (status.length > 0
                                         || (color.length > 0 && count < 0 && !dot && countText.length === 0))
    readonly property bool __small: Ant.size === Ant.Small
    readonly property bool __zero: count === 0 && countText.length === 0
    readonly property bool __showDot: dot && !__zero && !__statusMode
    readonly property bool __showCount: !dot && !__statusMode
                                        && (countText.length > 0 || count > 0 || (count === 0 && showZero))
    readonly property string __label: countText.length > 0 ? countText
                                    : count > overflowCount ? overflowCount + "+" : String(count)
    readonly property color __indicatorColor: __colors.badgeColor(color, __t.colorError)

    implicitWidth: __hasChild ? holder.childrenRect.width
                 : __statusMode ? statusRow.implicitWidth
                 : indicator.visible ? indicator.width : 0
    implicitHeight: __hasChild ? holder.childrenRect.height
                  : __statusMode ? statusRow.implicitHeight
                  : indicator.visible ? indicator.height : 0

    Item {
        id: holder
        width: childrenRect.width
        height: childrenRect.height
    }

    // Count or dot. With a child it is centered on the child's top-right
    // corner (antd: top 0, right 0, translate(50%, -50%)).
    Item {
        id: indicator

        readonly property real indicatorHeight: root.__showDot ? root.__t.fontSizeSM / 2
                                              : root.__small ? root.__t.fontSize
                                              : Math.round(root.__t.fontSize * root.__t.lineHeight) - 2 * root.__t.lineWidth
        readonly property bool multiple: root.__label.length > 1

        visible: root.__showDot || root.__showCount
        width: root.__showDot ? indicatorHeight
             : Math.max(indicatorHeight, countLabel.implicitWidth + (multiple ? 2 * root.__t.paddingXS : 0))
        height: indicatorHeight
        x: root.__hasChild ? holder.width - width / 2 + root.offset.x : 0
        y: root.__hasChild ? -height / 2 + root.offset.y : 0
        z: 1

        // 0 0 0 1px colorBorderBg ring.
        Rectangle {
            anchors.fill: parent
            anchors.margins: -root.__t.lineWidth
            radius: height / 2
            color: root.__t.colorBorderBg
        }
        Rectangle {
            anchors.fill: parent
            radius: height / 2
            color: root.__indicatorColor
        }
        Text {
            id: countLabel
            visible: root.__showCount
            anchors.centerIn: parent
            text: root.__label
            color: root.__t.colorTextLightSolid
            font.pixelSize: root.__t.fontSizeSM
        }

        // antd zooms the indicator in (scale 0 -> 1, motionEaseOutBack).
        onVisibleChanged: if (visible) zoom.restart()
        NumberAnimation {
            id: zoom
            target: indicator
            property: "scale"
            from: 0
            to: 1
            duration: root.__t.motionDurationSlow
            easing.type: Easing.Bezier
            easing.bezierCurve: root.__t.motionEaseOutBack
        }
    }

    // Status dot + text.
    Row {
        id: statusRow
        visible: root.__statusMode
        spacing: root.__t.marginXS

        Item {
            width: root.__t.fontSizeSM / 2
            height: statusText.visible ? statusText.height : width
            anchors.verticalCenter: parent.verticalCenter

            Rectangle {
                id: statusDot
                width: parent.width
                height: width
                radius: width / 2
                // antd lifts the dot 1px ("magic number" in its style).
                y: (parent.height - height) / 2 - (statusText.visible ? 1 : 0)
                color: root.__colors.badgeColor(root.status.length > 0 ? root.status : root.color,
                                                root.__t.colorTextPlaceholder)

                // processing: a ring that grows to 2.4x and fades, every 1.2s.
                Rectangle {
                    visible: root.status === "processing"
                    anchors.fill: parent
                    radius: width / 2
                    color: "transparent"
                    border.width: root.__t.lineWidth
                    border.color: root.__t.colorInfo
                    opacity: 0
                    SequentialAnimation on scale {
                        running: root.status === "processing" && root.visible
                        loops: Animation.Infinite
                        NumberAnimation { from: 0.8; to: 2.4; duration: 1200; easing.type: Easing.InOutQuad }
                    }
                    SequentialAnimation on opacity {
                        running: root.status === "processing" && root.visible
                        loops: Animation.Infinite
                        NumberAnimation { from: 0.5; to: 0; duration: 1200; easing.type: Easing.InOutQuad }
                    }
                }
            }
        }
        Text {
            id: statusText
            visible: root.text.length > 0
            anchors.verticalCenter: parent.verticalCenter
            text: root.text
            color: root.__t.colorText
            font.pixelSize: root.__t.fontSize
        }
    }
}
