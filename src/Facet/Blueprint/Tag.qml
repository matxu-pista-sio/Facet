// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint Tag: a small label for categorizing or marking items.
//
//     Tag { text: "Default" }
//     Tag { text: "Minimal"; Blueprint.variant: Blueprint.Minimal; Blueprint.intent: Blueprint.Primary }
//     Tag { text: "Removable"; icon.name: "tag"; removable: true; onRemoved: model.remove(index) }
//     Tag { text: "Round"; round: true; interactive: true; onClicked: console.log("hi") }
//     Tag { text: "Large"; Blueprint.size: Blueprint.Large; Blueprint.rightIcon: "caret-down" }
//
// Spec section 12.
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.AbstractButton {
    id: control

    // Pill shape.
    property bool round
    // Hover and pressed feedback.
    property bool interactive
    // Shows a small-cross button; clicking it emits removed().
    property bool removable
    signal removed()

    readonly property bool __large: Blueprint.size === Blueprint.Large
    readonly property bool __minimal: Blueprint.variant !== Blueprint.Solid
    readonly property int __intent: Blueprint.intent
    readonly property bool __dark: Blueprint.dark
    readonly property string __state: !interactive ? "rest" : down ? "pressed" : hovered ? "hover" : "rest"

    readonly property var __darkMinimalText: ({
        [Blueprint.Primary]: ["#7bb9ff", "#9dd3ff"],
        [Blueprint.Success]: ["#8dcfa4", "#b2e5c3"],
        [Blueprint.Warning]: ["#fdb370", "#ffd099"],
        [Blueprint.Danger]: ["#ff8b88", "#ffaca7"]
    })

    readonly property color __background: {
        const s = __state
        const i = __intent
        if (!__minimal) {
            if (i === Blueprint.NoIntent)
                return s === "pressed" ? Colors.darkGray4 : s === "hover" ? Colors.darkGray5 : Colors.gray1
            if (i === Blueprint.Warning)
                return s === "pressed" ? "#c98a4f" : s === "hover" ? "#e19e61" : "#ffb261"
            return s === "pressed" ? Tokens.intentPressedColor(i)
                 : s === "hover" ? Tokens.intentHoverColor(i) : Tokens.intentColor(i)
        }
        if (i === Blueprint.NoIntent)
            return Tokens.alpha("#8e9bad", s === "pressed" ? 0.35 : s === "hover" ? 0.3 : 0.15)
        const base = __dark ? 0.2 : 0.1
        return Tokens.alpha(Tokens.intentColor(i), s === "rest" ? base : base + 0.1)
    }
    readonly property color __foreground: {
        const i = __intent
        const active = __state !== "rest"
        if (!__minimal)
            return i === Blueprint.Warning ? "#1c1f24" : Colors.white
        if (i === Blueprint.NoIntent)
            return __dark ? (active ? Colors.white : Colors.lightGray5) : (active ? Colors.black : Colors.darkGray1)
        if (__dark)
            return __darkMinimalText[i][active ? 1 : 0]
        return active ? Tokens.intentPressedColor(i) : Tokens.intentTextColor(i, false)
    }
    // Minimal tag icons keep the rest color on hover.
    readonly property color __iconColor: {
        if (!__minimal)
            return __foreground
        if (__intent === Blueprint.NoIntent)
            return Tokens.of(__dark).icon
        return __dark ? __darkMinimalText[__intent][0] : Tokens.intentTextColor(__intent, false)
    }

    hoverEnabled: interactive
    focusPolicy: interactive ? Qt.StrongFocus : Qt.NoFocus
    opacity: enabled ? 1 : 0.5

    implicitWidth: Math.max(implicitBackgroundWidth, implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight, implicitContentHeight + topPadding + bottomPadding)

    topPadding: __large ? 6 : 2
    bottomPadding: topPadding
    leftPadding: __large || round ? 8 : 6
    rightPadding: removable ? (__large ? 4 : 2) : leftPadding
    spacing: __large ? 8 : 4
    font.pixelSize: __large ? Tokens.fontSize : Tokens.fontSizeSmall

    contentItem: Item {
        id: content
        readonly property bool hasIcon: control.icon.name.length > 0
        readonly property bool hasRight: control.Blueprint.rightIcon.length > 0
        readonly property real fixedWidth: (hasIcon ? Tokens.iconSize + control.spacing : 0)
                                           + (hasRight ? Tokens.iconSize + control.spacing : 0)
                                           + (control.removable ? Tokens.iconSize + control.spacing : 0)
        // From implicit sizes only, so the label can elide without a binding loop.
        implicitWidth: label.text.length > 0 ? fixedWidth + label.implicitWidth
                                             : Math.max(0, fixedWidth - control.spacing)
        implicitHeight: Math.max(Tokens.iconSize, label.implicitHeight)

        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: control.spacing

            Icon {
                visible: content.hasIcon
                anchors.verticalCenter: parent.verticalCenter
                name: control.icon.name
                color: control.__iconColor
            }
            Text {
                id: label
                visible: text.length > 0
                anchors.verticalCenter: parent.verticalCenter
                width: Math.max(0, Math.min(implicitWidth, control.availableWidth - content.fixedWidth))
                text: control.text
                font: control.font
                color: control.__foreground
                elide: Text.ElideRight
            }
            Icon {
                visible: content.hasRight
                anchors.verticalCenter: parent.verticalCenter
                name: control.Blueprint.rightIcon
                color: control.__iconColor
            }
            T.AbstractButton {
                id: removeButton
                visible: control.removable
                anchors.verticalCenter: parent.verticalCenter
                implicitWidth: Tokens.iconSize
                implicitHeight: Tokens.iconSize
                focusPolicy: Qt.NoFocus
                hoverEnabled: true
                onClicked: control.removed()
                Accessible.name: qsTr("Remove")
                contentItem: Icon {
                    name: "small-cross"
                    color: control.__minimal ? Tokens.of(control.__dark).icon
                                             : Tokens.alpha(control.__foreground, removeButton.hovered ? 1 : 0.7)
                }
            }
        }
    }

    background: Rectangle {
        implicitWidth: control.__large ? 30 : 20
        implicitHeight: control.__large ? 30 : 20
        radius: control.round ? height / 2 : Tokens.radius
        color: control.__background

        FocusRing {
            visible: control.visualFocus
            targetRadius: parent.radius
            border.color: Tokens.of(control.__dark).focus
        }
    }
}
