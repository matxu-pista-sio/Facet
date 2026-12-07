// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Layout.Footer: the bottom bar of a page layout, padding
// 24px 50px on antd's footerBg (colorBgLayout).
//
//     LayoutFooter {
//         Layout.fillWidth: true
//         Label { anchors.horizontalCenter: parent.horizontalCenter; text: "©2026 Facet" }
//     }
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.Pane {
    id: control

    // antd Layout footerBg.
    property color color: Ant.token.colorBgLayout

    readonly property AntToken __t: Ant.token

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            contentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             contentHeight + topPadding + bottomPadding)
    topPadding: __t.controlHeightSM
    bottomPadding: __t.controlHeightSM
    leftPadding: Math.round(__t.controlHeightLG * 1.25)
    rightPadding: leftPadding
    font.pixelSize: __t.fontSize

    background: Rectangle {
        color: control.color
    }
}
