// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// The footer of an antd Modal: buttons on the right, marginXS apart, with
// the accept / yes / apply button primary and destructive buttons danger.
// Padded like the modal footer (marginSM above, the modal's content padding
// on the sides and below).
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.DialogButtonBox {
    id: control

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    contentWidth: (contentItem as ListView)?.contentWidth
    spacing: Ant.token.marginXS
    topPadding: Ant.token.marginSM
    leftPadding: Ant.token.paddingContentHorizontalLG
    rightPadding: Ant.token.paddingContentHorizontalLG
    bottomPadding: Ant.token.paddingMD
    alignment: Qt.AlignRight
    // antd puts the primary action last: Cancel, OK.
    buttonLayout: T.DialogButtonBox.GnomeLayout
    font.pixelSize: Ant.token.fontSize

    delegate: Button {
        Ant.type: T.DialogButtonBox.buttonRole === T.DialogButtonBox.AcceptRole
                  || T.DialogButtonBox.buttonRole === T.DialogButtonBox.YesRole
                  || T.DialogButtonBox.buttonRole === T.DialogButtonBox.ApplyRole
                  ? Ant.Primary : Ant.Default
        Ant.danger: T.DialogButtonBox.buttonRole === T.DialogButtonBox.DestructiveRole
    }

    contentItem: ListView {
        implicitWidth: contentWidth
        implicitHeight: control.Ant.token.controlHeight
        model: control.contentModel
        spacing: control.spacing
        orientation: ListView.Horizontal
        boundsBehavior: Flickable.StopAtBounds
        snapMode: ListView.SnapToItem
    }

    background: Item {
        implicitHeight: control.Ant.token.controlHeight
    }
}
