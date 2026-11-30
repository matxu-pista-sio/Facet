// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// A bordered container like a borderless-title antd Card: 1px
// colorBorderSecondary, borderRadiusLG, padding 24. Use Card for titles,
// actions and hover effects.
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.Frame {
    id: control

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            contentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             contentHeight + topPadding + bottomPadding)
    padding: Ant.token.paddingLG

    background: Rectangle {
        color: control.Ant.token.colorBgContainer
        radius: control.Ant.token.borderRadiusLG
        border.width: control.Ant.token.lineWidth
        border.color: control.Ant.token.colorBorderSecondary
    }
}
