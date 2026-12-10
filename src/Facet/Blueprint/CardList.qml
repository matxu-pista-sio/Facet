// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint CardList: cards stacked as the rows of one bordered card
// (spec section 40). Its children are Cards or control cards
// (CheckboxCard, RadioCard, SwitchCard); each becomes a flat row with a
// muted divider and takes the list's width.
//
//     CardList {
//         width: 320
//         Card { interactive: true; Label { text: "Dataset A" } }
//         Card { interactive: true; selected: true; Label { text: "Dataset B" } }
//         SwitchCard { text: "Notifications" }
//     }
//     CardList { compact: true; bordered: false; Card { Label { text: "Flat" } } }
//
// bordered: false drops the outer card (no radius, no shadow); compact
// gives 16px side padding. Wrap it in a ScrollView to scroll long lists.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.Control {
    id: control

    property bool bordered: true
    property bool compact
    // The rows.
    default property alias cards: column.data

    readonly property bool __dark: Blueprint.dark

    // Rows are laid out at the list's width, so the list's own width comes
    // from their implicit widths.
    implicitWidth: {
        let w = 0
        for (const child of column.children) {
            if (child.visible)
                w = Math.max(w, child.implicitWidth)
        }
        return Math.max(implicitBackgroundWidth + leftInset + rightInset, w + leftPadding + rightPadding)
    }
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             column.implicitHeight + topPadding + bottomPadding)

    // Dark lists keep their rows inside the 1px inset ring.
    padding: __dark ? 1 : 0
    font.pixelSize: Tokens.fontSize

    function __adopt() {
        for (const child of column.children) {
            if (child["__list"] !== undefined)
                child["__list"] = control
            child.width = Qt.binding(() => column.width)
        }
    }

    contentItem: Column {
        id: column
        onChildrenChanged: control.__adopt()
        Component.onCompleted: control.__adopt()
    }

    background: SurfaceBackground {
        visible: control.bordered
        implicitWidth: 200
        dark: control.__dark
        color: Tokens.of(control.__dark).surface
        radius: Tokens.radius
    }
}
