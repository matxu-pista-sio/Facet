// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Layout.Content: the main area of a page layout. It paints
// antd's bodyBg (colorBgLayout), which in antd comes from the surrounding
// Layout. Add padding and a colorBgContainer panel as in the antd demos:
//
//     LayoutContent {
//         Layout.fillWidth: true; Layout.fillHeight: true
//         padding: 24
//         Rectangle { anchors.fill: parent; color: Ant.token.colorBgContainer; radius: Ant.token.borderRadiusLG }
//     }
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.Pane {
    id: control

    // antd Layout bodyBg.
    property color color: Ant.token.colorBgLayout

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            contentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             contentHeight + topPadding + bottomPadding)
    padding: 0
    font.pixelSize: Ant.token.fontSize

    background: Rectangle {
        color: control.color
    }
}
