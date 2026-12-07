// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// MenuBar: antd has no menu bar, so this is a colorBgContainer strip with a
// colorSplit bottom line whose items look like text buttons and open antd
// dropdown menus.
//
//     MenuBar {
//         Menu { title: "File"; Action { text: "Open…" } }
//         Menu { title: "Edit"; Action { text: "Undo" } }
//     }
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.MenuBar {
    id: control

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    topPadding: SafeArea.margins.top + Ant.token.paddingXXS
    leftPadding: SafeArea.margins.left + Ant.token.paddingXS
    rightPadding: SafeArea.margins.right + Ant.token.paddingXS
    bottomPadding: SafeArea.margins.bottom + Ant.token.paddingXXS
    spacing: Ant.token.marginXXS
    font.pixelSize: Ant.token.fontSize

    delegate: MenuBarItem { }

    contentItem: Row {
        spacing: control.spacing
        Repeater {
            model: control.contentModel
        }
    }

    background: Rectangle {
        implicitHeight: control.Ant.token.controlHeight + 2 * control.Ant.token.paddingXXS
        color: control.Ant.token.colorBgContainer
        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: control.Ant.token.lineWidth
            color: control.Ant.token.colorSplit
        }
    }
}
