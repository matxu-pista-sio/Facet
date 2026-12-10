// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// One antd Table header cell (table/style/index.js, sorter.js): the DataCell
// background with the title (fontWeightStrong, colorTextHeading). Sortable
// columns put the DataSorter at the end of the title area (marginXXS before
// it); the header turns headerSortHoverBg on hover and headerSortActiveBg
// while sorted, its title turns colorPrimary on keyboard focus, and the
// sorter tooltip ("Click to sort ascending", ...) shows on hover. Clicking
// (or Space / Enter) asks the Table for the next sort order.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.AbstractButton {
    id: control

    required property AntToken token
    required property var column
    property int cellIndex
    property int cellCount: 1
    property bool bordered
    property bool rounded: true
    property real padH
    property real rowHeight
    // This column's sort order ("ascend", "descend" or "") and the one a
    // click would set next.
    property string sortOrder
    property string nextSortOrder
    property var sortDirections: ["ascend", "descend"]
    property bool showSorterTooltip: true

    readonly property bool sortable: {
        const s = column ? column.sorter : undefined
        return s === true || typeof s === "function" || (!!s && typeof s.compare === "function")
    }
    readonly property bool __hover: sortable && hovered
    readonly property int __alignment: !column ? Text.AlignLeft
                                     : column.align === "right" ? Text.AlignRight
                                     : column.align === "center" ? Text.AlignHCenter : Text.AlignLeft
    // The title area ends before the sorter.
    readonly property real __sorterWidth: sortable ? sorter.implicitWidth + token.marginXXS : 0
    readonly property real __titleEnd: width - padH

    implicitHeight: rowHeight
    hoverEnabled: sortable
    focusPolicy: sortable ? Qt.TabFocus : Qt.NoFocus
    padding: 0

    Accessible.role: Accessible.ColumnHeader
    Accessible.name: title.text

    Keys.onReturnPressed: event => {
        if (sortable)
            clicked()
        else
            event.accepted = false
    }
    Keys.onEnterPressed: event => {
        if (sortable)
            clicked()
        else
            event.accepted = false
    }

    background: DataCell {
        token: control.token
        header: true
        column: control.cellIndex
        columns: control.cellCount
        bordered: control.bordered
        rounded: control.rounded
        hovered: control.__hover
        sortActive: control.sortOrder.length > 0
    }

    contentItem: Item {
        Text {
            id: title
            x: control.mirrored ? control.width - control.__titleEnd + control.__sorterWidth : control.padH
            width: Math.max(0, control.__titleEnd - control.padH - control.__sorterWidth)
            height: parent.height - control.token.lineWidth
            verticalAlignment: Text.AlignVCenter
            horizontalAlignment: control.__alignment
            text: control.column ? (control.column.title ?? "") : ""
            font.pixelSize: control.token.fontSize
            font.weight: control.token.fontWeightStrong
            color: control.visualFocus ? control.token.colorPrimary : control.token.colorTextHeading
            elide: Text.ElideRight
        }

        DataSorter {
            id: sorter
            visible: control.sortable
            x: control.mirrored ? control.width - control.__titleEnd : control.__titleEnd - width
            y: Math.round((parent.height - control.token.lineWidth - height) / 2)
            token: control.token
            order: control.sortOrder
            hovered: control.__hover
            showUp: control.sortDirections.indexOf("ascend") >= 0
            showDown: control.sortDirections.indexOf("descend") >= 0
        }
    }

    // antd's showSorterTooltip (target: the whole header).
    ToolTip {
        visible: control.sortable && control.showSorterTooltip && control.hovered
        text: control.nextSortOrder === "ascend" ? qsTr("Click to sort ascending")
            : control.nextSortOrder === "descend" ? qsTr("Click to sort descending")
            : qsTr("Click to cancel sorting")
    }
}
