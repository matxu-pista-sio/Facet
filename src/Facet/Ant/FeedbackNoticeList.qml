// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// One list of notices at one placement: antd's (rc-)notification list, shared
// by MessageHost and NotificationHost. It fills its parent and positions the
// notices from `placement`, with the gap between them, the collapsed "stack"
// (newest in front, older ones peeking stackOffset px behind it, scaled down;
// it expands while hovered or when there are at most stackThreshold notices)
// and the enter / leave motion (fade plus a motionOffset slide).
pragma ComponentBehavior: Bound
import QtQuick
import Facet.Ant

Item {
    id: root

    // "message" or "notification": what each notice looks like.
    property string kind: "notification"
    // top, bottom, topLeft, topRight, bottomLeft or bottomRight.
    property string placement: "topRight"
    // Distance of the first notice from the top / bottom edge (antd top / bottom).
    property real offset: 24
    // Distance from the left / right edge (notificationMarginEdge).
    property real edgeMargin: 24
    property real gap: 16
    property bool stack: false
    property int stackThreshold: 3
    property real stackOffset: 8
    property real motionOffset: 64
    // Fixed notice width (notification 384); 0 sizes notices to their content.
    property real noticeWidth: 0

    readonly property ListModel notices: ListModel { }
    readonly property bool listHovered: __hoveredCount > 0
    readonly property bool expanded: !stack || listHovered || __liveCount <= stackThreshold

    signal noticeClicked(string key)
    signal noticeClosed(string key)
    signal actionTriggered(string key, int action)

    // Starts the leave motion of the notice with `key`.
    function dismiss(key: string): bool {
        for (let i = 0; i < notices.count; ++i) {
            if (notices.get(i).key === key && !notices.get(i).leaving) {
                notices.setProperty(i, "leaving", true)
                __countLive()
                return true
            }
        }
        return false
    }
    function dismissAll() {
        for (let i = 0; i < notices.count; ++i)
            notices.setProperty(i, "leaving", true)
        __countLive()
    }
    function indexOf(key: string): int {
        for (let i = 0; i < notices.count; ++i) {
            if (notices.get(i).key === key && !notices.get(i).leaving)
                return i
        }
        return -1
    }
    function relayout() {
        Qt.callLater(root.__relayout)
    }

    property int __hoveredCount: 0
    property int __liveCount: 0
    // Distance of each notice (model order) from the placement edge.
    property var __positions: []

    function __countLive() {
        let live = 0
        for (let i = 0; i < notices.count; ++i) {
            if (!notices.get(i).leaving)
                ++live
        }
        __liveCount = live
        relayout()
    }

    // rc-notification's useListPosition: walk from the newest notice to the
    // oldest; expanded notices follow each other with `gap`, collapsed ones
    // end stackOffset px past the previous one.
    function __relayout() {
        const positions = new Array(notices.count).fill(0)
        const collapsed = !expanded
        let offsetY = 0
        let index = 0
        for (let i = notices.count - 1; i >= 0; --i) {
            const item = repeater.itemAt(i) as FeedbackNotice
            if (!item)
                continue
            const h = item.height
            const y = collapsed && index > 0 ? offsetY + stackOffset - h : offsetY
            positions[i] = y
            offsetY = collapsed ? y + h : offsetY + h + gap
            item.stackIndex = index
            ++index
        }
        __positions = positions
    }

    onExpandedChanged: relayout()
    onWidthChanged: relayout()

    Repeater {
        id: repeater
        model: root.notices
        onItemAdded: root.__countLive()
        onItemRemoved: root.__countLive()

        delegate: FeedbackNotice {
            list: root
        }
    }
}
