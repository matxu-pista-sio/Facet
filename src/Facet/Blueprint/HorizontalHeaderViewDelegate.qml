// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Column header cell of a Blueprint table: weight 600, padding 11, no fill.
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.HeaderViewDelegate {
    id: control

    required property int column

    readonly property var __table: headerView ? headerView.syncView : null
    readonly property bool __compact: !!(__table && __table.compact)

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    leftPadding: 11
    rightPadding: 11
    topPadding: __compact ? 6 : 11
    bottomPadding: topPadding
    font.pixelSize: Tokens.fontSize
    font.weight: Font.DemiBold
    highlighted: selected

    background: DataCell {
        implicitHeight: control.__compact ? 30 : 40
        dark: control.Blueprint.dark
        header: true
        column: control.column
        bordered: !!(control.__table && control.__table.bordered)
        selected: control.highlighted
    }

    contentItem: Text {
        text: control.model[control.headerView.textRole] ?? ""
        font: control.font
        color: Tokens.of(control.Blueprint.dark).text
        elide: Text.ElideRight
        verticalAlignment: Text.AlignVCenter
    }
}
