// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint Tooltip (spec section 17): dark gray in the light theme and
// inverted (light gray) in the dark theme, padding 8 12, radius 4, a 100 ms
// scale-in from 0.8. Set Blueprint.intent on a ToolTip for intent colors:
//
//     ToolTip { text: "Deleted"; Blueprint.intent: Blueprint.Danger }
import QtQuick
import QtQuick.Effects
import QtQuick.Templates as T
import Facet.Blueprint

T.ToolTip {
    id: control

    readonly property ThemeTokens __t: Tokens.of(Blueprint.dark)
    readonly property bool __hasIntent: Blueprint.intent !== Blueprint.NoIntent

    x: parent ? Math.round((parent.width - implicitWidth) / 2) : 0
    y: -implicitHeight - 8

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    // Popups attach to their window's Blueprint object, so a theme set on a
    // Page would not reach them. Follow the item the popup belongs to instead,
    // like Blueprint's `inheritDarkTheme` (a binding on the popup overrides it).
    Blueprint.theme: parent ? parent.Blueprint.theme : Blueprint.System

    margins: 6
    topPadding: 8
    bottomPadding: 8
    leftPadding: 12
    rightPadding: 12
    font.pixelSize: Tokens.fontSize

    closePolicy: T.Popup.CloseOnEscape | T.Popup.CloseOnPressOutsideParent | T.Popup.CloseOnReleaseOutsideParent

    enter: Transition {
        NumberAnimation { property: "scale"; from: 0.8; to: 1; duration: Tokens.transitionDuration; easing.type: Easing.Bezier; easing.bezierCurve: Tokens.easeCurve }
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Tokens.transitionDuration }
    }
    exit: Transition {
        NumberAnimation { property: "opacity"; from: 1; to: 0; duration: Tokens.transitionDuration }
    }

    contentItem: Text {
        text: control.text
        font: control.font
        wrapMode: Text.Wrap
        color: control.__hasIntent ? Colors.white : control.__t.tooltipText
    }

    background: Item {
        // Light: elevation 3 with its 1px ring. Dark: two soft drop shadows.
        RectangularShadow {
            anchors.fill: parent
            offset.y: control.Blueprint.dark ? 2 : 20
            blur: control.Blueprint.dark ? 4 : 25
            radius: Tokens.radius
            color: control.Blueprint.dark ? Tokens.alpha(Colors.black, 0.4) : Qt.rgba(0, 0, 0, 0.1)
            anchors.margins: control.Blueprint.dark ? 0 : 5
        }
        RectangularShadow {
            anchors.fill: parent
            offset.y: control.Blueprint.dark ? 8 : 10
            blur: control.Blueprint.dark ? 24 : 15
            radius: Tokens.radius
            color: control.Blueprint.dark ? Tokens.alpha(Colors.black, 0.4) : Qt.rgba(0, 0, 0, 0.1)
            anchors.margins: control.Blueprint.dark ? 0 : 3
        }
        Rectangle {
            visible: !control.Blueprint.dark
            anchors.fill: parent
            anchors.margins: -1
            radius: Tokens.radius + 1
            color: Qt.rgba(0, 0, 0, 0.1)
        }
        Rectangle {
            anchors.fill: parent
            radius: Tokens.radius
            color: control.__hasIntent ? Tokens.intentColor(control.Blueprint.intent) : control.__t.tooltip
        }
    }
}
