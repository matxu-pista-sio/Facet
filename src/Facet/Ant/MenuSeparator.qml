// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// antd dropdown divider: a 1px colorSplit line with marginXXS above and below.
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.MenuSeparator {
    id: control

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    topPadding: Ant.token.marginXXS
    bottomPadding: Ant.token.marginXXS
    leftPadding: 0
    rightPadding: 0

    contentItem: Rectangle {
        implicitWidth: 32
        implicitHeight: control.Ant.token.lineWidth
        color: control.Ant.token.colorSplit
    }
}
