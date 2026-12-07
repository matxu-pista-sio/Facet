// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// antd Pagination (pagination/style, rc-pagination's pager algorithm):
// 32px items 8px apart (24px / 4px with Ant.size: Ant.Small, 40px / 12px
// large); the current page has a colorPrimary border and bold colorPrimary
// text. Jumpers show "•••" and turn into a double arrow on hover; they move
// 5 pages (3 with showLessItems).
//
//     Pagination { total: 500; current: 6; onChanged: page => console.log(page) }
//     Pagination { total: 50; simple: true }
//     Pagination { total: 50; Ant.size: Ant.Small }
//     Pagination { total: 50; enabled: false }
pragma ComponentBehavior: Bound
import QtQuick
import Facet.Ant

Item {
    id: root

    property int total: 0
    property int current: 1
    property int pageSize: 10
    property bool simple: false
    property bool showLessItems: false

    // Emitted with the new page when the user changes it.
    signal changed(int page)

    readonly property int pageCount: Math.max(1, Math.ceil(total / Math.max(1, pageSize)))
    readonly property AntToken __t: Ant.token
    readonly property real __itemSize: Ant.size === Ant.Small ? __t.controlHeightSM
                                     : Ant.size === Ant.Large ? __t.controlHeightLG : __t.controlHeight
    readonly property real __spacing: Ant.size === Ant.Small ? __t.marginXXS
                                    : Ant.size === Ant.Large ? __t.marginSM : __t.marginXS

    // The pager list of rc-pagination: [{ kind: "page", page } | { kind: "jumpPrev" } | { kind: "jumpNext" }]
    readonly property var __pagers: {
        const all = pageCount
        const cur = Math.min(Math.max(1, current), all)
        const buffer = showLessItems ? 1 : 2
        const list = []
        if (all <= 3 + buffer * 2) {
            for (let i = 1; i <= all; ++i)
                list.push({ kind: "page", page: i })
            return list
        }
        let left = Math.max(1, cur - buffer)
        let right = Math.min(cur + buffer, all)
        if (cur - 1 <= buffer)
            right = 1 + buffer * 2
        if (all - cur <= buffer)
            left = all - buffer * 2
        const hasJumpPrev = cur - 1 >= buffer * 2 && cur !== 1 + 2
        const hasJumpNext = all - cur >= buffer * 2 && cur !== all - 2
        if (!showLessItems && hasJumpPrev && right !== all)
            left += 1
        if (!showLessItems && hasJumpNext && left !== 1)
            right -= 1
        for (let i = left; i <= right; ++i)
            list.push({ kind: "page", page: i })
        if (hasJumpPrev)
            list.unshift({ kind: "jumpPrev", page: Math.max(1, cur - (showLessItems ? 3 : 5)) })
        if (hasJumpNext)
            list.push({ kind: "jumpNext", page: Math.min(all, cur + (showLessItems ? 3 : 5)) })
        if (left !== 1)
            list.unshift({ kind: "page", page: 1 })
        if (right !== all)
            list.push({ kind: "page", page: all })
        return list
    }

    function setPage(page: int) {
        const p = Math.min(Math.max(1, page), pageCount)
        if (p === current)
            return
        current = p
        changed(p)
    }

    implicitWidth: row.implicitWidth
    implicitHeight: __itemSize

    Row {
        id: row
        spacing: root.__spacing

        NavPagerItem {
            kind: "prev"
            size: root.__itemSize
            enabled: root.enabled && root.current > 1
            onClicked: root.setPage(root.current - 1)
        }

        Repeater {
            model: root.simple ? [] : root.__pagers
            delegate: NavPagerItem {
                required property var modelData
                kind: modelData.kind
                page: modelData.page
                active: modelData.kind === "page" && modelData.page === root.current
                size: root.__itemSize
                onClicked: root.setPage(modelData.page)
            }
        }

        // Simple mode: [input] / total pages.
        Row {
            visible: root.simple
            height: root.__itemSize

            Rectangle {
                id: simpleBox
                anchors.verticalCenter: parent.verticalCenter
                width: root.Ant.size === Ant.Small ? root.__t.controlHeightLG * 1.1 : root.__t.controlHeightLG * 1.25
                height: root.__itemSize
                radius: root.__t.borderRadius
                color: root.enabled ? root.__t.colorBgContainer : root.__t.colorBgContainerDisabled
                border.width: root.__t.lineWidth
                border.color: !root.enabled ? root.__t.colorBorder
                            : input.activeFocus ? root.__t.colorPrimaryHover
                            : inputHover.hovered ? root.__t.colorPrimary : root.__t.colorBorder

                // Focus: 0 0 2px controlOutline.
                Rectangle {
                    visible: input.activeFocus
                    anchors.fill: parent
                    anchors.margins: -root.__t.controlOutlineWidth
                    radius: parent.radius + root.__t.controlOutlineWidth
                    color: "transparent"
                    border.width: root.__t.controlOutlineWidth
                    border.color: root.__t.controlOutline
                }

                HoverHandler {
                    id: inputHover
                }

                TextInput {
                    id: input
                    anchors.fill: parent
                    anchors.leftMargin: root.__t.marginXXS * 1.5
                    anchors.rightMargin: root.__t.marginXXS * 1.5
                    horizontalAlignment: TextInput.AlignHCenter
                    verticalAlignment: TextInput.AlignVCenter
                    text: root.current
                    font.pixelSize: root.__t.fontSize
                    color: root.enabled ? root.__t.colorText : root.__t.colorTextDisabled
                    selectionColor: root.__t.controlItemBgActiveHover
                    selectedTextColor: root.__t.colorText
                    validator: IntValidator { bottom: 1; top: root.pageCount }
                    readOnly: !root.enabled
                    onEditingFinished: {
                        root.setPage(parseInt(text))
                        text = Qt.binding(() => root.current)
                    }
                }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                leftPadding: root.__t.marginSM
                rightPadding: root.__t.marginSM
                text: "/"
                font.pixelSize: root.__t.fontSize
                color: root.enabled ? root.__t.colorText : root.__t.colorTextDisabled
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.pageCount
                font.pixelSize: root.__t.fontSize
                color: root.enabled ? root.__t.colorText : root.__t.colorTextDisabled
            }
        }

        NavPagerItem {
            kind: "next"
            size: root.__itemSize
            enabled: root.enabled && root.current < root.pageCount
            onClicked: root.setPage(root.current + 1)
        }
    }
}
