// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// antd Pagination (pagination/style, rc-pagination's pager algorithm):
// 32px items 8px apart (24px / 4px with Ant.size: Ant.Small, 40px / 12px
// large); the current page has a colorPrimary border and bold colorPrimary
// text. Jumpers show "•••" and turn into a double arrow on hover; they move
// 5 pages (3 with showLessItems).
//
//     Pagination { total: 500; current: 6; onChanged: (page, pageSize) => console.log(page) }
//     Pagination { total: 50; simple: true }
//     Pagination { total: 50; Ant.size: Ant.Small }
//     Pagination { total: 50; enabled: false }
//     Pagination {
//         total: 85
//         showSizeChanger: true             // "10 / page" Select; on by default above 50 items
//         showQuickJumper: true             // "Go to [  ] Page"
//         showTotal: (total, range) => `${range[0]}-${range[1]} of ${total} items`
//     }
//     Pagination { Layout.fillWidth: true; total: 50; align: "center" }   // "start", "center", "end"
//
// The size changer lists pageSizeOptions (plus pageSize when missing) and
// keeps the current page when it still exists; showSizeChange(current,
// size) and changed(page, pageSize) follow. The quick jumper shows when
// there is more than one page and goes to the typed page on Enter or when
// it loses focus. showTotal gets the total and the [first, last] item
// numbers of the page. hideOnSinglePage hides the pager when everything
// fits on one page.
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
    property bool hideOnSinglePage: false

    // The "10 / page" Select: shown by default when total is above
    // totalBoundaryShowSizeChanger, like antd.
    property int totalBoundaryShowSizeChanger: 50
    property bool showSizeChanger: total > totalBoundaryShowSizeChanger
    property var pageSizeOptions: [10, 20, 50, 100]
    property bool showQuickJumper: false
    // function(total, range) returning the text before the pager.
    property var showTotal: null
    // Where the pager sits in a wider Pagination: "start", "center" or "end".
    property string align: "start"

    // Emitted with the new page (and page size) when the user changes them.
    signal changed(int page, int pageSize)
    // Emitted with the page before the change and the new page size.
    signal showSizeChange(int current, int size)

    readonly property int pageCount: Math.max(1, Math.ceil(total / Math.max(1, pageSize)))
    // The 1-based numbers of the first and last item on the current page.
    readonly property var range: {
        const cur = Math.min(Math.max(1, current), pageCount)
        return [total === 0 ? 0 : (cur - 1) * pageSize + 1, Math.min(cur * pageSize, total)]
    }

    readonly property AntToken __t: Ant.token
    readonly property real __itemSize: Ant.size === Ant.Small ? __t.controlHeightSM
                                     : Ant.size === Ant.Large ? __t.controlHeightLG : __t.controlHeight
    readonly property real __spacing: Ant.size === Ant.Small ? __t.marginXXS
                                    : Ant.size === Ant.Large ? __t.marginSM : __t.marginXS
    readonly property bool __hidden: hideOnSinglePage && total <= pageSize
    // pageSizeOptions plus the current pageSize, sorted.
    readonly property var __sizeOptions: {
        const options = (root.pageSizeOptions || []).map(Number).filter(n => n > 0)
        if (options.indexOf(root.pageSize) < 0)
            options.push(root.pageSize)
        return options.sort((a, b) => a - b)
    }
    readonly property bool __showJumper: showQuickJumper && total > pageSize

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
        changed(p, pageSize)
    }

    // rc-pagination's changePageSize: keep the current page if it still exists.
    function changePageSize(size: int) {
        if (size <= 0 || size === pageSize)
            return
        const previous = current
        const pages = Math.max(1, Math.ceil(total / size))
        const next = current > pages ? pages : current
        pageSize = size
        current = next
        showSizeChange(previous, size)
        changed(next, size)
    }

    implicitWidth: __hidden ? 0 : pager.implicitWidth
    implicitHeight: __hidden ? 0 : __itemSize

    Row {
        id: pager
        visible: !root.__hidden
        x: {
            const free = Math.max(0, root.width - implicitWidth)
            if (root.align === "center")
                return Math.round(free / 2)
            return (root.align === "end") !== root.LayoutMirroring.enabled ? free : 0
        }
        height: root.__itemSize

        Row {
            spacing: root.__spacing
            height: root.__itemSize

            // showTotal: lineHeight itemSize - 2, marginInlineEnd = item spacing.
            Text {
                objectName: "totalText"
                visible: text.length > 0
                height: root.__itemSize
                verticalAlignment: Text.AlignVCenter
                text: typeof root.showTotal === "function" ? String(root.showTotal(root.total, root.range))
                    : typeof root.showTotal === "string" ? root.showTotal : ""
                font.pixelSize: root.__t.fontSize
                color: root.__t.colorText
            }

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

        // Options: margin (marginXXS / 2 when small) after the pager.
        Row {
            visible: sizeChanger.visible || jumper.visible
            leftPadding: root.LayoutMirroring.enabled ? 0 : root.Ant.size === Ant.Small ? root.__t.marginXXS / 2 : root.__t.margin
            rightPadding: root.LayoutMirroring.enabled ? (root.Ant.size === Ant.Small ? root.__t.marginXXS / 2 : root.__t.margin) : 0
            height: root.__itemSize

            // The size changer: a Select as wide as its value.
            ComboBox {
                id: sizeChanger
                objectName: "sizeChanger"
                visible: root.showSizeChanger
                anchors.verticalCenter: parent.verticalCenter
                width: Math.ceil(currentMetrics.advanceWidth) + leftPadding + rightPadding + 2 * root.__t.lineWidth
                model: root.__sizeOptions.map(n => qsTr("%1 / page").arg(n))
                currentIndex: root.__sizeOptions.indexOf(root.pageSize)
                popup.width: Math.max(width, sizeMetrics.advanceWidth + 2 * root.__t.controlPaddingHorizontal
                                             + 2 * root.__t.paddingXXS)
                Accessible.name: qsTr("Page size")
                onActivated: index => root.changePageSize(root.__sizeOptions[index])

                TextMetrics {
                    id: currentMetrics
                    font: sizeChanger.font
                    text: sizeChanger.displayText
                }
                TextMetrics {
                    id: sizeMetrics
                    font: sizeChanger.font
                    text: qsTr("%1 / page").arg(root.__sizeOptions[root.__sizeOptions.length - 1])
                }
            }

            // The quick jumper: "Go to" [input] "Page", marginXS after the size changer.
            Row {
                id: jumper
                visible: root.__showJumper
                leftPadding: root.LayoutMirroring.enabled ? 0 : root.__t.marginXS
                rightPadding: root.LayoutMirroring.enabled ? root.__t.marginXS : 0
                spacing: root.__spacing
                height: root.__itemSize

                Text {
                    height: root.__itemSize
                    verticalAlignment: Text.AlignVCenter
                    text: qsTr("Go to")
                    font.pixelSize: root.__t.fontSize
                    color: root.__t.colorText
                }
                TextField {
                    id: jumperInput
                    objectName: "quickJumper"
                    anchors.verticalCenter: parent.verticalCenter
                    width: root.Ant.size === Ant.Small ? root.__t.controlHeightLG * 1.1 : root.__t.controlHeightLG * 1.25
                    validator: RegularExpressionValidator { regularExpression: /\d*/ }
                    Accessible.name: qsTr("Page")

                    function go() {
                        if (text.length === 0)
                            return
                        const page = Number(text)
                        text = ""
                        if (page > 0)
                            root.setPage(page)
                    }
                    onAccepted: go()
                    onActiveFocusChanged: {
                        if (!activeFocus)
                            go()
                    }
                }
                Text {
                    height: root.__itemSize
                    verticalAlignment: Text.AlignVCenter
                    text: qsTr("Page")
                    font.pixelSize: root.__t.fontSize
                    color: root.__t.colorText
                }
            }
        }
    }
}
