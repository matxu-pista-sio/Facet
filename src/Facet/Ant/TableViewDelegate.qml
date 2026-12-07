// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// TableView cells drawn like antd's Table (table/style): 16px cell padding
// (55px rows), 1px colorBorderSecondary row lines, row hover and the
// selected row colors.
//
// The table look is read from the TableView, through optional properties
// you declare on it (all optional):
//
//     TableView {
//         property string size: "middle"   // "large" (default), "middle" or "small";
//                                          // without it Ant.size Small picks "small"
//         property bool bordered: true     // column lines and an outer border
//         property int hoveredRow: -1      // declare it to get antd's row hover
//         alternatingRows: true            // Facet extra: faint stripes
//         ...
//     }
//
// Pair it with a HorizontalHeaderView for the header row. For a ready-made
// table with a selection column, title and footer, use the `Table` component.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.TableViewDelegate {
    id: control

    required property int column
    required property int row
    required property var model

    readonly property AntToken __t: Ant.token
    readonly property var __view: tableView
    readonly property string __size: {
        const s = __view ? __view.size : undefined
        if (typeof s === "string" && (s === "large" || s === "middle" || s === "small"))
            return s
        return Ant.size === Ant.Small ? "small" : "large"
    }
    readonly property bool __trackHover: !!__view && __view.hoveredRow !== undefined

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    // cellPaddingBlock / Inline: 16 16, middle 12 8, small 8 8.
    topPadding: __size === "large" ? __t.padding : __size === "middle" ? __t.paddingSM : __t.paddingXS
    bottomPadding: topPadding + __t.lineWidth
    leftPadding: __size === "large" ? __t.padding : __t.paddingXS
    rightPadding: leftPadding
    highlighted: selected
    font.pixelSize: __t.fontSize

    HoverHandler {
        enabled: control.__trackHover
        onHoveredChanged: {
            if (hovered)
                control.__view.hoveredRow = control.row
            else if (control.__view.hoveredRow === control.row)
                control.__view.hoveredRow = -1
        }
    }

    background: DataCell {
        implicitHeight: control.topPadding + control.__t.fontHeight + control.bottomPadding
        token: control.__t
        row: control.row
        column: control.column
        columns: control.__view ? control.__view.columns : 1
        bordered: !!(control.__view && control.__view.bordered)
        striped: !!(control.__view && control.__view.alternatingRows)
        hovered: control.__trackHover && control.__view.hoveredRow === control.row
        selected: control.highlighted

        FocusOutline {
            visible: control.current && !!control.__view && control.__view.activeFocus
            offset: -control.__t.lineWidthFocus
            targetRadius: 0
            lineWidth: control.__t.lineWidthFocus
            border.color: control.__t.colorPrimaryBorder
        }
    }

    contentItem: Text {
        text: control.model.display ?? ""
        font: control.font
        color: control.__t.colorText
        elide: Text.ElideRight
        verticalAlignment: Text.AlignVCenter
        lineHeightMode: Text.FixedHeight
        lineHeight: control.__t.fontHeight
        visible: !control.editing
    }

    // The edit delegate is a separate component and does not follow the
    // control rules.
    // qmllint disable attached-property-reuse
    TableView.editDelegate: FocusScope {
        width: parent.width
        height: parent.height
        TableView.onCommit: {
            const model = control.tableView.model
            if (!model)
                return
            const index = model.index(control.row, control.column)
            if (!model.setData(index, editor.text, Qt.EditRole))
                console.warn("The model does not allow setting the EditRole data.")
        }
        Component.onCompleted: editor.selectAll()
        TextField {
            id: editor
            anchors.fill: parent
            text: control.model.edit ?? control.model.display ?? ""
            focus: true
        }
    }
    // qmllint enable attached-property-reuse
}
