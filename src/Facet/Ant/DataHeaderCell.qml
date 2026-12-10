// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// One antd Table header cell (table/style/index.js, sorter.js): the DataCell
// background with the title (fontWeightStrong, colorTextHeading). Sortable
// columns put the DataSorter at the end of the title area (marginXXS before
// it); the header turns headerSortHoverBg on hover and headerSortActiveBg
// while sorted, its title turns colorPrimary on keyboard focus, and the
// sorter tooltip ("Click to sort ascending", ...) shows on hover. Clicking
// (or Space / Enter) asks the Table for the next sort order. Filterable
// columns end with the FilterFilled trigger (fontSizeSM, padding 0
// paddingXXS, margins -paddingXXS / marginXXS before / half the cell
// padding into it, borderRadius): headerIconColor, colorTextDescription on
// a headerFilterHoverBg (colorFillContent) while hovered, colorPrimary while
// a filter applies. It opens the DataFilterDropdown.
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
    // The values of the filters applied to this column.
    property var filteredValues: []

    // The user applied the dropdown's selection.
    signal filterConfirmed(var values)

    readonly property bool sortable: {
        const s = column ? column.sorter : undefined
        return s === true || typeof s === "function" || (!!s && typeof s.compare === "function")
    }
    readonly property bool filterable: !!column && !!column.filters && column.filters.length > 0
    readonly property bool filtered: (filteredValues || []).length > 0
    readonly property bool __hover: sortable && hovered
    readonly property int __alignment: !column ? Text.AlignLeft
                                     : column.align === "right" ? Text.AlignRight
                                     : column.align === "center" ? Text.AlignHCenter : Text.AlignLeft
    // The title area ends before the filter trigger; the sorter ends it.
    readonly property real __triggerWidth: token.fontSizeSM + 2 * token.paddingXXS
    readonly property real __sorterWidth: sortable ? sorter.implicitWidth + token.marginXXS : 0
    readonly property real __titleEnd: width - padH
                                       - (filterable ? token.marginXXS + __triggerWidth - padH / 2 : 0)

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

        // The filter trigger: as tall as the title line plus paddingXXS
        // above and below, half the cell padding from the edge.
        T.AbstractButton {
            id: trigger
            objectName: "filterTrigger"
            visible: control.filterable
            width: control.__triggerWidth
            height: control.token.fontHeight + 2 * control.token.paddingXXS
            x: control.mirrored ? control.padH / 2 : control.width - control.padH / 2 - width
            y: Math.round((parent.height - control.token.lineWidth - height) / 2)
            hoverEnabled: true
            focusPolicy: Qt.TabFocus
            Accessible.name: qsTr("Filter")
            Accessible.role: Accessible.ButtonDropDown

            onClicked: dropdown.opened ? dropdown.close() : dropdown.open()

            background: Rectangle {
                radius: control.token.borderRadius
                color: trigger.hovered ? control.token.colorFillContent : "transparent"
                Behavior on color {
                    ColorAnimation { duration: control.token.motionDurationSlow }
                }
                FocusOutline {
                    visible: trigger.visualFocus
                    targetRadius: control.token.borderRadius
                    lineWidth: control.token.lineWidthFocus
                    border.color: control.token.colorPrimaryBorder
                }
            }
            contentItem: Item {
                Icon {
                    anchors.centerIn: parent
                    name: "FilterFilled"
                    size: control.token.fontSizeSM
                    color: {
                        const t = control.token
                        if (control.filtered)
                            return t.colorPrimary
                        if (trigger.hovered)
                            return t.colorTextDescription
                        return Qt.rgba(t.colorIcon.r, t.colorIcon.g, t.colorIcon.b, t.colorIcon.a * t.opacityLoading)
                    }
                    Behavior on color {
                        ColorAnimation { duration: control.token.motionDurationSlow }
                    }
                }
            }

            DataFilterDropdown {
                id: dropdown
                objectName: "filterDropdown"
                filters: control.column ? control.column.filters : []
                multiple: !control.column || control.column.filterMultiple !== false
                values: control.filteredValues || []
                onConfirmed: selected => control.filterConfirmed(selected)
            }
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
