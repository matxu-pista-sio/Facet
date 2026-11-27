// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint Card: a bounded surface for grouping related content.
//
//     Card {
//         elevation: 1
//         ColumnLayout { Heading { level: 5; text: "Title" } Label { text: "Body" } }
//     }
//     Card { interactive: true; onClicked: open(); Label { text: "Clickable" } }
//     Card { selected: true; compact: true; Label { text: "Selected" } }
//
// elevation goes from 0 to 4. An interactive card rises to elevation 3 on
// hover and drops to 1 while pressed. Spec section 14.
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.Frame {
    id: control

    property int elevation: 0
    property bool interactive
    property bool selected
    property bool compact
    readonly property bool pressed: tap.pressed
    signal clicked()

    readonly property bool __dark: Blueprint.dark

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            contentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             contentHeight + topPadding + bottomPadding)

    padding: compact ? 16 : 20
    hoverEnabled: interactive
    font.pixelSize: Tokens.fontSize

    background: Item {
        TapHandler {
            id: tap
            enabled: control.interactive
            onTapped: control.clicked()
        }
        HoverHandler {
            enabled: control.interactive
            cursorShape: Qt.PointingHandCursor
        }

        // Selected: 3px soft ring plus a 1px solid ring.
        Rectangle {
            visible: control.selected
            anchors.fill: parent
            anchors.margins: -3
            radius: Tokens.radius + 3
            color: control.__dark ? Tokens.alpha("#8cbbff", 0.4) : Tokens.alpha(Colors.blue4, 0.2)
        }
        SurfaceBackground {
            anchors.fill: parent
            dark: control.__dark
            color: Tokens.of(control.__dark).surface
            radius: Tokens.radius
            elevation: !control.interactive ? control.elevation
                     : control.pressed ? 1
                     : control.hovered ? 3 : control.elevation
        }
        Rectangle {
            visible: control.selected
            anchors.fill: parent
            anchors.margins: -1
            radius: Tokens.radius + 1
            color: "transparent"
            border.width: 1
            border.color: control.__dark ? "#8cbbff" : Colors.blue4
        }
    }
}
