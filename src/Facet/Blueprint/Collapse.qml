// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint Collapse: shows or hides its content with a 200 ms height
// animation; the content slides down as it opens (spec section 34).
//
//     Button { text: "Details"; onClicked: details.open = !details.open }
//     Collapse {
//         id: details
//         width: parent.width
//         Label { text: "Hidden until the button is pressed." }
//     }
import QtQuick
import Facet.Blueprint

Item {
    id: root

    property bool open
    property int transitionDuration: Tokens.layoutTransitionDuration
    default property alias content: body.data

    clip: true
    implicitWidth: body.implicitWidth
    implicitHeight: open ? body.implicitHeight : 0
    visible: height > 0

    Behavior on implicitHeight {
        NumberAnimation {
            duration: root.transitionDuration
            easing.type: Easing.Bezier
            easing.bezierCurve: Tokens.easeCurve
        }
    }

    Item {
        id: body
        width: root.width
        implicitWidth: childrenRect.width
        implicitHeight: childrenRect.height
        height: implicitHeight
        // Slide with the reveal, like Blueprint's translateY on the body.
        y: root.height - height
    }
}
