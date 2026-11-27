// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// TableView cells drawn like Blueprint's HTMLTable (spec section 31).
//
// The table look is read from the TableView:
//   - `alternatingRows: true` gives Blueprint's striped rows;
//   - optional properties `bordered`, `compact`, `interactive` and
//     `hoveredRow` (declare them on your TableView) turn on column lines,
//     30px rows and row hover:
//
//     TableView {
//         property bool bordered: true
//         property bool interactive: true
//         property int hoveredRow: -1
//         alternatingRows: true
//         ...
//     }
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.TableViewDelegate {
    id: control

    required property int column
    required property int row
    required property var model

    readonly property var __view: tableView
    readonly property bool __compact: !!(__view && __view.compact)
    readonly property bool __interactive: !!(__view && __view.interactive && __view.hoveredRow !== undefined)

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    leftPadding: 11
    rightPadding: 11
    topPadding: __compact ? 6 : 11
    bottomPadding: topPadding
    highlighted: selected
    font.pixelSize: Tokens.fontSize

    HoverHandler {
        enabled: control.__interactive
        cursorShape: Qt.PointingHandCursor
        onHoveredChanged: {
            if (hovered)
                control.__view.hoveredRow = control.row
            else if (control.__view.hoveredRow === control.row)
                control.__view.hoveredRow = -1
        }
    }

    background: DataCell {
        implicitHeight: control.__compact ? 30 : 40
        dark: control.Blueprint.dark
        row: control.row
        column: control.column
        bordered: !!(control.__view && control.__view.bordered)
        striped: !!(control.__view && control.__view.alternatingRows)
        rowHovered: control.__interactive && control.__view.hoveredRow === control.row
        selected: control.highlighted

        FocusRing {
            visible: control.current && !!control.__view && control.__view.activeFocus
            offset: -2
            targetRadius: 0
            border.color: Tokens.of(control.Blueprint.dark).focus
        }
    }

    contentItem: Text {
        text: control.model.display ?? ""
        font: control.font
        color: Tokens.of(control.Blueprint.dark).text
        elide: Text.ElideRight
        verticalAlignment: Text.AlignVCenter
        visible: !control.editing
    }

    // The edit delegate is a separate component and does not follow the
    // control rules.
    // qmllint disable attached-property-reuse
    // qmllint disable controls-attached-property-reuse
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
    // qmllint enable controls-attached-property-reuse
}
