// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// antd Timeline (antd 6 API): a vertical list of events, each with a dot
// on a rail.
//
//     Timeline {
//         items: [
//             { content: "Create a services site 2015-09-01" },
//             { content: "Solve initial network problems", color: "green" },
//             { content: "Technical testing", color: "red" },
//             { content: "Custom icon", icon: "ClockCircleOutlined" },
//             { content: "Recording...", loading: true }
//         ]
//     }
//     Timeline {
//         mode: "alternate"                  // "left" (default), "right" or "alternate"
//         items: [ { title: "2015-09-01", content: "Create a services site" } ]
//         pending: "Recording..."            // a last, loading item
//         reverse: true
//     }
//
// color takes "blue" (default), "green", "red", "gray" or any color.
// (QtQuick.Timeline also has a Timeline type: import that module with a
// qualifier when you use both in one file.)
pragma ComponentBehavior: Bound
import QtQuick
import Facet.Ant

Item {
    id: root

    // [{ title (or label), content (or children), color, icon, loading }]
    property var items: []
    // "left" / "start", "right" / "end", or "alternate".
    property string mode: "left"
    // Content of an extra, last item with a loading dot (antd's pending).
    property string pending
    property bool reverse: false

    readonly property AntToken __t: Ant.token
    readonly property bool __alternate: mode === "alternate"
    readonly property bool __end: mode === "right" || mode === "end"
    readonly property var __entries: {
        const list = []
        for (const it of (root.items || [])) {
            list.push({
                title: String(it.title ?? it.label ?? ""),
                content: String(it.content ?? it.children ?? ""),
                color: it.color ?? "blue",
                icon: it.icon ?? it.dot ?? "",
                loading: !!it.loading
            })
        }
        if (root.pending.length > 0)
            list.push({ title: "", content: root.pending, color: "blue", icon: "", loading: true })
        if (root.reverse)
            list.reverse()
        return list
    }

    // The 10px dot and its 2px ring (dotBorderWidth = lineWidthBold).
    readonly property real __dot: 10
    // Gap between the dot column and the text.
    readonly property real __gap: __t.padding
    // Alternate layout gap: margin * 2 + the steps dot-icon-size (8) = 40.
    readonly property real __alternateGap: 2 * __t.margin + 8

    function __color(name: var): color {
        switch (name) {
        case "blue": return root.__t.colorPrimary
        case "green": return root.__t.colorSuccess
        case "red": return root.__t.colorError
        case "gray": return root.__t.colorTextDisabled
        }
        return name
    }

    implicitWidth: 320
    implicitHeight: column.implicitHeight

    Column {
        id: column
        width: parent.width

        Repeater {
            model: root.__entries
            delegate: Item {
                id: entryItem
                required property var modelData
                required property int index

                readonly property bool __last: index === root.__entries.length - 1
                // Alternate: even items have the title on the left, odd ones on the right.
                readonly property bool __swap: root.__alternate && index % 2 === 1
                readonly property real __lineHeight: root.__t.fontHeight
                readonly property real __sideWidth: (width - root.__alternateGap) / 2
                readonly property real __textWidth: Math.max(0, width - root.__dot - root.__gap)
                readonly property real __sectionHeight: root.__alternate
                    ? Math.max(24, titleText.implicitHeight, contentText.implicitHeight)
                    : 1 + (titleText.visible ? titleText.implicitHeight : 0) + contentText.implicitHeight
                // padding-bottom: 12 (left/right) or itemPaddingBottom 20 (alternate);
                // left/right items are at least 48px.
                readonly property real __itemHeight: root.__alternate
                    ? __sectionHeight + root.__t.padding * 1.25
                    : Math.max(48, __sectionHeight + root.__t.paddingSM)
                readonly property real __dotX: root.__alternate ? Math.round(width / 2 - root.__dot / 2)
                                             : root.__end ? width - root.__dot : 0
                readonly property color __dotColor: entryItem.modelData.loading ? root.__t.colorPrimary
                                                                                : root.__color(entryItem.modelData.color)

                width: column.width
                height: __itemHeight

                // Rail to the next dot (tailColor = colorSplit, tailWidth = 2).
                Rectangle {
                    visible: !entryItem.__last
                    x: entryItem.__dotX + root.__dot / 2 - width / 2
                    y: 7 + root.__dot
                    width: root.__t.lineWidthBold
                    height: entryItem.height - root.__dot
                    color: root.__t.colorSplit
                }

                // Dot: hollow ring, custom icon or the loading spinner.
                Rectangle {
                    visible: !entryItem.modelData.loading && entryItem.modelData.icon.length === 0
                    x: entryItem.__dotX
                    y: 7
                    width: root.__dot
                    height: root.__dot
                    radius: root.__dot / 2
                    color: root.__t.colorBgContainer
                    border.width: root.__t.lineWidthBold
                    border.color: entryItem.__dotColor
                }
                Icon {
                    visible: entryItem.modelData.loading || entryItem.modelData.icon.length > 0
                    x: entryItem.__dotX + root.__dot / 2 - width / 2
                    y: 7 + root.__dot / 2 - height / 2
                    name: entryItem.modelData.loading ? "LoadingOutlined" : entryItem.modelData.icon
                    spin: entryItem.modelData.loading
                    size: entryItem.modelData.loading ? root.__t.fontSizeSM : root.__t.fontSize
                    color: entryItem.__dotColor
                }

                // Title: above the content (left / right), or on its own side (alternate).
                Text {
                    id: titleText
                    visible: entryItem.modelData.title.length > 0
                    x: root.__alternate ? (entryItem.__swap ? entryItem.width - entryItem.__sideWidth : 0)
                                        : root.__end ? 0 : root.__dot + root.__gap
                    y: 0
                    width: root.__alternate ? entryItem.__sideWidth : entryItem.__textWidth
                    horizontalAlignment: root.__alternate ? (entryItem.__swap ? Text.AlignLeft : Text.AlignRight)
                                                          : root.__end ? Text.AlignRight : Text.AlignLeft
                    text: entryItem.modelData.title
                    font.pixelSize: root.__t.fontSize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: entryItem.__lineHeight
                    color: root.__t.colorText
                    wrapMode: Text.Wrap
                }
                Text {
                    id: contentText
                    x: root.__alternate ? (entryItem.__swap ? 0 : entryItem.width - entryItem.__sideWidth)
                                        : root.__end ? 0 : root.__dot + root.__gap
                    y: root.__alternate ? 0 : 1 + (titleText.visible ? titleText.implicitHeight : 0)
                    width: root.__alternate ? entryItem.__sideWidth : entryItem.__textWidth
                    horizontalAlignment: root.__alternate ? (entryItem.__swap ? Text.AlignRight : Text.AlignLeft)
                                                          : root.__end ? Text.AlignRight : Text.AlignLeft
                    text: entryItem.modelData.content
                    font.pixelSize: root.__t.fontSize
                    lineHeightMode: Text.FixedHeight
                    lineHeight: entryItem.__lineHeight
                    color: root.__t.colorText
                    wrapMode: Text.Wrap
                }
            }
        }
    }
}
