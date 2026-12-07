// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// One option row of the antd Select / AutoComplete dropdown
// (select/style/dropdown.js): optionHeight = controlHeight, padding
// 5px 12px, borderRadiusSM, hover controlItemBgHover, selected bold on
// controlItemBgActive (controlItemBgActiveHover while also hovered).
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.ItemDelegate {
    id: root

    required property AntToken token
    property bool selected

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(token.controlHeight, implicitContentHeight + topPadding + bottomPadding)

    leftPadding: token.controlPaddingHorizontal
    rightPadding: token.controlPaddingHorizontal
    topPadding: (token.controlHeight - token.fontSize * token.lineHeight) / 2
    bottomPadding: topPadding
    hoverEnabled: true

    font.pixelSize: token.fontSize
    font.weight: selected ? token.fontWeightStrong : Font.Normal

    contentItem: Text {
        text: root.text
        font: root.font
        color: root.enabled ? root.token.colorText : root.token.colorTextDisabled
        elide: Text.ElideRight
        verticalAlignment: Text.AlignVCenter
    }

    background: Rectangle {
        radius: root.token.borderRadiusSM
        color: !root.enabled ? "transparent"
             : root.selected && root.highlighted ? root.token.controlItemBgActiveHover
             : root.selected ? root.token.controlItemBgActive
             : root.highlighted || root.hovered ? root.token.controlItemBgHover : "transparent"

        Behavior on color {
            ColorAnimation { duration: root.token.motionDurationSlow; easing.type: Easing.Bezier; easing.bezierCurve: [0.25, 0.1, 0.25, 1, 1, 1] }
        }
    }
}
