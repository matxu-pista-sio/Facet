// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint dialog footer: buttons at their natural width on the right,
// 8px apart, with 16px margins (no top margin under a dialog body). The
// accept/yes/apply button gets the primary intent.
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.DialogButtonBox {
    id: control

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)
    contentWidth: (contentItem as ListView)?.contentWidth

    spacing: 8
    padding: 16
    topPadding: 0
    alignment: Qt.AlignRight
    // Blueprint puts the primary (accept) action rightmost: Cancel, OK.
    buttonLayout: T.DialogButtonBox.GnomeLayout
    font.pixelSize: Tokens.fontSize

    delegate: Button {
        Blueprint.intent: T.DialogButtonBox.buttonRole === T.DialogButtonBox.AcceptRole
                          || T.DialogButtonBox.buttonRole === T.DialogButtonBox.YesRole
                          || T.DialogButtonBox.buttonRole === T.DialogButtonBox.ApplyRole
                          ? Blueprint.Primary : Blueprint.NoIntent
    }

    contentItem: ListView {
        implicitWidth: contentWidth
        implicitHeight: 30
        model: control.contentModel
        spacing: control.spacing
        orientation: ListView.Horizontal
        boundsBehavior: Flickable.StopAtBounds
        snapMode: ListView.SnapToItem
    }

    background: Item {
        implicitHeight: 30
    }
}
