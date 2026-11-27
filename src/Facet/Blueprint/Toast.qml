// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// One Blueprint toast (spec section 21). Usually created by a Toaster's
// show(), but it can also be used on its own:
//
//     Toast {
//         message: "Copied to clipboard"
//         iconName: "tick"
//         Blueprint.intent: Blueprint.Success
//         timeout: 0
//     }
import QtQuick
import QtQuick.Effects
import Facet.Blueprint

Item {
    id: root

    property string message
    property string iconName
    // Text of an optional action button.
    property string actionText
    // Milliseconds before the toast dismisses itself; 0 keeps it open.
    // The countdown pauses while the pointer is over the toast.
    property int timeout: 5000
    // Shows the close button.
    property bool closable: true

    // dismissed(timedOut): the close button was pressed or the timeout expired.
    signal dismissed(bool timedOut)
    signal actionTriggered()

    readonly property int intent: Blueprint.intent
    readonly property bool dark: Blueprint.dark
    readonly property bool __tinted: intent !== Blueprint.NoIntent
    readonly property color __background: !__tinted ? (dark ? Colors.darkGray4 : Colors.white)
                                         : intent === Blueprint.Warning ? Colors.orange5
                                         : Tokens.intentColor(intent)
    readonly property color __text: !__tinted ? Tokens.of(dark).text
                                   : intent === Blueprint.Warning ? Colors.darkGray1 : Colors.white
    readonly property color __icon: !__tinted ? Tokens.of(dark).icon : Tokens.alpha(__text, 0.7)

    implicitWidth: Math.max(300, Math.min(500, row.implicitWidth))
    implicitHeight: Math.max(40, text.height, buttons.implicitHeight)

    // Light theme shadow: inset 1px ring + two soft drops.
    Item {
        anchors.fill: parent
        visible: !root.dark
        RectangularShadow {
            anchors.fill: parent
            offset.y: 2
            blur: 4
            radius: Tokens.radius
            color: Tokens.alpha(Colors.black, 0.2)
        }
        RectangularShadow {
            anchors.fill: parent
            offset.y: 8
            blur: 24
            radius: Tokens.radius
            color: Tokens.alpha(Colors.black, 0.2)
        }
        Rectangle {
            anchors.fill: parent
            radius: Tokens.radius
            color: root.__background
            border.width: 1
            border.color: Tokens.alpha(Colors.black, 0.2)
        }
    }
    // Dark theme: elevation 3 surface.
    SurfaceBackground {
        anchors.fill: parent
        visible: root.dark
        dark: true
        elevation: 3
        radius: Tokens.radius
        color: root.__background
    }

    HoverHandler { id: hover }

    Timer {
        interval: root.timeout
        running: root.timeout > 0 && !hover.hovered && root.visible
        onTriggered: root.dismissed(true)
    }

    // Layout: [12 icon 0] [11 message 11] [action][close] 5
    Item {
        id: row
        anchors.fill: parent
        implicitWidth: (icon.visible ? 28 : 0) + text.implicitWidth + buttons.implicitWidth
        implicitHeight: Math.max(text.implicitHeight, buttons.implicitHeight)

        Icon {
            id: icon
            visible: root.iconName.length > 0
            x: 12
            y: 12
            name: root.iconName
            color: root.__icon
        }
        Text {
            id: text
            x: icon.visible ? 28 : 0
            width: Math.max(0, root.width - x - buttons.width)
            padding: 11
            text: root.message
            font.pixelSize: Tokens.fontSize
            lineHeight: 18
            lineHeightMode: Text.FixedHeight
            color: root.__text
            wrapMode: Text.Wrap
        }
        Row {
            id: buttons
            anchors.right: parent.right
            // ButtonGroup.minimal padding 5 5 5 0
            rightPadding: 5
            topPadding: 5
            bottomPadding: 5

            ToastButton {
                visible: root.actionText.length > 0
                text: root.actionText
                toastIntent: root.intent
                toastText: root.__text
                toastIcon: root.__icon
                onClicked: root.actionTriggered()
            }
            ToastButton {
                visible: root.closable
                icon.name: "cross"
                toastIntent: root.intent
                toastText: root.__text
                toastIcon: root.__icon
                Accessible.name: qsTr("Close")
                onClicked: root.dismissed(false)
            }
        }
    }
}
