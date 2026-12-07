// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Row header cell (antd has none): the Table header background with
// centered secondary text, sized like the body rows.
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.HeaderViewDelegate {
    id: control

    required property int row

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
    highlighted: selected

    background: Item {
        implicitWidth: control.__t.controlHeightLG
        implicitHeight: control.topPadding + control.__t.fontHeight + control.bottomPadding

        Rectangle {
            anchors.fill: parent
            color: Qt.tint(control.__t.colorBgContainer, control.__t.colorFillAlter)
        }
        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: control.__t.lineWidth
            color: control.__t.colorBorderSecondary
        }
        Rectangle {
            anchors.right: parent.right
            width: control.__t.lineWidth
            height: parent.height
            color: control.__t.colorBorderSecondary
        }
    }

    contentItem: Text {
        text: control.model[control.headerView.textRole] ?? ""
        font: control.font
        color: control.__t.colorTextSecondary
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        lineHeightMode: Text.FixedHeight
        lineHeight: control.__t.fontHeight
    }
}
