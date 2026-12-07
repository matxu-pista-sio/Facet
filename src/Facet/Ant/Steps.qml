// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// antd 6 Steps (steps/style). Each step is an icon and a title (plus optional
// subtitle and description); a rail joins it to the next step and takes that
// step's status color. Steps before `current` are finished (a check on
// colorPrimaryBg), the current one is a solid colorPrimary circle and later
// ones wait (a number on colorFillTertiary).
//
//     Steps {
//         current: 1
//         items: [ { title: "Finished", description: "This is a description." },
//                  { title: "In Progress", subTitle: "Left 00:00:08" },
//                  { title: "Waiting" } ]
//     }
//     Steps { orientation: Qt.Vertical; ... }
//     Steps { Ant.size: Ant.Small; ... }
//     Steps { progressDot: true; ... }          // antd type="dot"
//     Steps { status: "error"; current: 2; ... }  // the current step failed
//     Steps { clickable: true; onClicked: index => current = index; ... }
//
// An item's own `status` ("wait", "process", "finish", "error") and `icon`
// (an Ant icon name) override the defaults. `variant: "outlined"` draws
// outlined icons instead of antd's default filled ones.
pragma ComponentBehavior: Bound
import QtQuick
import Facet.Ant

Item {
    id: root

    property var items: []
    property int current: 0
    // Status of the current step: "process" (default), "wait", "finish" or "error".
    property string status: "process"
    property int orientation: Qt.Horizontal
    property bool progressDot: false
    property bool clickable: false
    property string variant: "filled"

    signal clicked(int index)

    readonly property AntToken __t: Ant.token
    readonly property bool __vertical: orientation === Qt.Vertical
    readonly property bool __small: Ant.size === Ant.Small
    // Horizontal steps with the title beside the icon are spaced by
    // title-horizontal-item-margin (margin, marginSM when small).
    readonly property real __itemMargin: __small ? __t.marginSM : __t.margin

    function statusOf(i: int): string {
        const item = items[i]
        if (item && typeof item.status === "string" && item.status.length > 0)
            return item.status
        if (i < current)
            return "finish"
        if (i === current)
            return status
        return "wait"
    }

    implicitWidth: __vertical ? column.implicitWidth : row.implicitWidth
    implicitHeight: __vertical ? column.implicitHeight : row.implicitHeight

    // Shares the free width among the steps like flex: 1 1 auto (the last
    // step keeps its natural width), or equally for dot steps (flex: 1 1 0%).
    function __widthOf(index: int, natural: real): real {
        const n = items.length
        if (n === 0)
            return 0
        if (progressDot)
            return width / n
        let used = (n - 1) * __itemMargin
        for (let i = 0; i < repeater.count; ++i) {
            const step = repeater.itemAt(i) as NavStepItem
            if (step)
                used += step.naturalWidth
        }
        const free = Math.max(0, width - used)
        return index === n - 1 ? natural : natural + free / Math.max(1, n - 1)
    }

    Row {
        id: row
        visible: !root.__vertical
        width: root.width
        spacing: root.progressDot ? 0 : root.__itemMargin

        Repeater {
            id: repeater
            model: root.__vertical ? 0 : root.items.length
            // `index` is NavStepItem's own required property, set by the Repeater.
            delegate: NavStepItem {
                item: root.items[index] ?? ({})
                status: root.statusOf(index)
                railStatus: root.statusOf(index + 1)
                active: index === root.current
                last: index === root.items.length - 1
                clickable: root.clickable
                small: root.__small
                dot: root.progressDot
                vertical: false
                outlined: root.variant === "outlined"
                width: root.__widthOf(index, naturalWidth)
                onActivated: i => { root.current = i; root.clicked(i) }
            }
        }
    }

    Column {
        id: column
        visible: root.__vertical
        width: root.width

        Repeater {
            model: root.__vertical ? root.items.length : 0
            delegate: NavStepItem {
                item: root.items[index] ?? ({})
                status: root.statusOf(index)
                railStatus: root.statusOf(index + 1)
                active: index === root.current
                last: index === root.items.length - 1
                clickable: root.clickable
                small: root.__small
                dot: root.progressDot
                vertical: true
                outlined: root.variant === "outlined"
                width: column.width
                onActivated: i => { root.current = i; root.clicked(i) }
            }
        }
    }
}
