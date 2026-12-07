// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Column header cell of an antd Table: colorFillAlter background, weight 600
// colorTextHeading text, the short split line between columns and the
// rounded outer corners (borderRadiusLG). Size and bordered come from the
// synced TableView, like TableViewDelegate.
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.HeaderViewDelegate {
    id: control

    required property int column

    readonly property AntToken __t: Ant.token
    readonly property var __table: headerView ? headerView.syncView : null
    readonly property string __size: {
        const s = __table ? __table.size : undefined
        if (typeof s === "string" && (s === "large" || s === "middle" || s === "small"))
            return s
        return Ant.size === Ant.Small ? "small" : "large"
    }

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    topPadding: __size === "large" ? __t.padding : __size === "middle" ? __t.paddingSM : __t.paddingXS
    bottomPadding: topPadding + __t.lineWidth
    leftPadding: __size === "large" ? __t.padding : __t.paddingXS
    rightPadding: leftPadding
    font.pixelSize: __t.fontSize
    font.weight: __t.fontWeightStrong
    highlighted: selected

    background: DataCell {
        implicitHeight: control.topPadding + control.__t.fontHeight + control.bottomPadding
        token: control.__t
        header: true
        column: control.column
        columns: control.headerView ? control.headerView.columns : 1
        bordered: !!(control.__table && control.__table.bordered)
    }

    contentItem: Text {
        text: control.model[control.headerView.textRole] ?? ""
        font: control.font
        color: control.__t.colorTextHeading
        elide: Text.ElideRight
        verticalAlignment: Text.AlignVCenter
        lineHeightMode: Text.FixedHeight
        lineHeight: control.__t.fontHeight
    }
}
