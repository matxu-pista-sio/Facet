// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Blueprint has no menu bar; this one is a navbar-colored strip of minimal
// buttons (40px high) with a divider line at the bottom.
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.MenuBar {
    id: control

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    padding: 5
    leftPadding: 8
    rightPadding: 8
    spacing: 2
    font.pixelSize: Tokens.fontSize

    delegate: MenuBarItem { }

    contentItem: Row {
        spacing: control.spacing
        Repeater {
            model: control.contentModel
        }
    }

    background: Rectangle {
        implicitHeight: 40
        color: Tokens.of(control.Blueprint.dark).surface
        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 1
            color: Tokens.of(control.Blueprint.dark).divider
        }
    }
}
