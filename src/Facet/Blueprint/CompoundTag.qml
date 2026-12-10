// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint CompoundTag: a tag in two parts, a darker left part (a key or a
// category) and the regular right part (the value).
//
//     CompoundTag { leftText: "Owner"; text: "Jane" }
//     CompoundTag { leftText: "Status"; text: "Active"; Blueprint.intent: Blueprint.Success; round: true }
//     CompoundTag { leftText: "Env"; text: "prod"; Blueprint.variant: Blueprint.Minimal; removable: true }
//     CompoundTag { leftText: "User"; text: "Large"; icon.name: "person"; Blueprint.size: Blueprint.Large }
//
// icon.name goes before the left text and Blueprint.rightIcon after the right
// text. round, interactive and removable (with removed()) work as on Tag;
// Blueprint.variant: Blueprint.Minimal gives the tinted look. Spec section 40.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.AbstractButton {
    id: control

    // Content of the left part.
    property string leftText
    // Pill shape.
    property bool round
    // Hover and pressed feedback.
    property bool interactive
    // Shows a small-cross button at the end; clicking it emits removed().
    property bool removable
    signal removed()

    readonly property bool __large: Blueprint.size === Blueprint.Large
    readonly property bool __minimal: Blueprint.variant !== Blueprint.Solid
    readonly property int __intent: Blueprint.intent
    readonly property bool __dark: Blueprint.dark
    readonly property int __stateIndex: !interactive ? 0 : down ? 2 : hovered ? 1 : 0

    // Solid parts, the same in both themes: [left, right] x [rest, hover, pressed].
    readonly property var __solid: ({
        [Blueprint.NoIntent]: [["#394454", "#333b46", "#30363f"], ["#5f6b7c", "#404854", "#383e47"]],
        [Blueprint.Primary]: [["#1860be", "#074899", "#00367a"], ["#2d72d2", "#215db0", "#184a90"]],
        [Blueprint.Success]: [["#00703e", "#005a2f", "#00411f"], ["#238551", "#1c6e42", "#165a36"]],
        [Blueprint.Warning]: [["#ed9846", "#bd7d3f", "#905c29"], ["#ffb261", "#e19e61", "#c9750b"]],
        [Blueprint.Danger]: [["#b42932", "#9b1c25", "#811b21"], ["#cd4246", "#ac2f33", "#8e292c"]]
    })
    // Minimal text in dark themes: [rest, hover/pressed].
    readonly property var __darkMinimalText: ({
        [Blueprint.Primary]: ["#7bb9ff", "#9dd3ff"],
        [Blueprint.Success]: ["#8dcfa4", "#b2e5c3"],
        [Blueprint.Warning]: ["#fdb370", "#ffd099"],
        [Blueprint.Danger]: ["#ff8b88", "#ffaca7"]
    })

    function __partColor(left: bool): color {
        const s = __stateIndex
        if (!__minimal)
            return __solid[__intent][left ? 0 : 1][s]
        const base = __intent === Blueprint.NoIntent ? Colors.gray1 : Tokens.intentColor(__intent)
        const alphas = __dark ? (left ? [0.4, 0.5, 0.55] : [0.2, 0.3, 0.35])
                              : (left ? [0.2, 0.3, 0.4] : [0.1, 0.2, 0.3])
        return Tokens.alpha(base, alphas[s])
    }

    readonly property color __foreground: {
        const active = __stateIndex > 0
        if (!__minimal)
            return __intent === Blueprint.Warning ? "#1c1f24" : Colors.white
        if (__intent === Blueprint.NoIntent)
            return __dark ? (active ? Colors.white : Colors.lightGray5) : (active ? Colors.black : Colors.darkGray1)
        if (__dark)
            return __darkMinimalText[__intent][active ? 1 : 0]
        return active ? Tokens.intentPressedColor(__intent) : Tokens.intentTextColor(__intent, false)
    }
    readonly property color __iconColor: {
        if (!__minimal)
            return __foreground
        if (__intent === Blueprint.NoIntent)
            return Tokens.of(__dark).icon
        return __dark ? __darkMinimalText[__intent][0] : Tokens.intentTextColor(__intent, false)
    }
    // A minimal interactive tag also tints the whole tag under its parts on
    // hover and press, as Blueprint's Tag rule does.
    readonly property color __outerTint: {
        if (!__minimal || __stateIndex === 0)
            return "transparent"
        if (__intent === Blueprint.NoIntent)
            return Tokens.alpha("#8e9bad", __stateIndex === 2 ? 0.35 : 0.3)
        const a = __dark ? (__stateIndex === 2 ? 0.35 : 0.3) : (__stateIndex === 2 ? 0.3 : 0.2)
        return Tokens.alpha(Tokens.intentColor(__intent), a)
    }

    readonly property real __radius: round ? height / 2 : Tokens.radius
    readonly property int __padH: __large ? 8 : 4
    readonly property int __padOuter: round ? (__large ? 10 : 8) : __padH
    readonly property int __gap: __large ? 8 : 4

    hoverEnabled: interactive
    focusPolicy: interactive ? Qt.StrongFocus : Qt.NoFocus
    opacity: enabled ? 1 : 0.5
    padding: 0
    font.pixelSize: __large ? Tokens.fontSize : Tokens.fontSizeSmall

    implicitWidth: Math.max(implicitBackgroundWidth, implicitContentWidth)
    implicitHeight: Math.max(implicitBackgroundHeight, implicitContentHeight)

    contentItem: Item {
        implicitWidth: leftPart.implicitWidth + rightPart.implicitWidth
        implicitHeight: control.__large ? 30 : 20

        Rectangle {
            id: leftPart
            x: control.mirrored ? parent.width - width : 0
            height: parent.height
            implicitWidth: leftRow.implicitWidth + (control.mirrored ? control.__padH : control.__padOuter)
                           + (control.mirrored ? control.__padOuter : control.__padH)
            width: implicitWidth
            color: control.__partColor(true)
            topLeftRadius: control.mirrored ? 0 : control.__radius
            bottomLeftRadius: control.mirrored ? 0 : control.__radius
            topRightRadius: control.mirrored ? control.__radius : 0
            bottomRightRadius: control.mirrored ? control.__radius : 0

            Row {
                id: leftRow
                x: control.mirrored ? control.__padH : control.__padOuter
                anchors.verticalCenter: parent.verticalCenter
                spacing: control.__gap
                Icon {
                    visible: control.icon.name.length > 0
                    anchors.verticalCenter: parent.verticalCenter
                    name: control.icon.name
                    color: control.__iconColor
                }
                Text {
                    visible: text.length > 0
                    anchors.verticalCenter: parent.verticalCenter
                    text: control.leftText
                    font: control.font
                    color: control.__foreground
                }
            }
        }

        Rectangle {
            id: rightPart
            readonly property real endPadding: control.removable ? 0 : control.__padOuter
            readonly property real startPadding: control.__padH
            x: control.mirrored ? 0 : leftPart.width
            height: parent.height
            // From implicit sizes only, so the label can elide without a binding loop.
            implicitWidth: {
                const widths = []
                if (label.text.length > 0)
                    widths.push(label.implicitWidth)
                if (rightIcon.visible)
                    widths.push(Tokens.iconSize)
                if (removeButton.visible)
                    widths.push(removeButton.implicitWidth)
                const content = widths.reduce((a, b) => a + b, 0) + Math.max(0, widths.length - 1) * control.__gap
                return startPadding + endPadding + content
            }
            width: Math.max(0, parent.width - leftPart.width)
            color: control.__partColor(false)
            topLeftRadius: control.mirrored ? control.__radius : 0
            bottomLeftRadius: control.mirrored ? control.__radius : 0
            topRightRadius: control.mirrored ? 0 : control.__radius
            bottomRightRadius: control.mirrored ? 0 : control.__radius

            Row {
                id: rightRow
                readonly property real fixedWidth: (rightIcon.visible ? Tokens.iconSize + control.__gap : 0)
                                                   + (removeButton.visible ? removeButton.implicitWidth + control.__gap : 0)
                x: control.mirrored ? rightPart.endPadding : rightPart.startPadding
                anchors.verticalCenter: parent.verticalCenter
                spacing: control.__gap

                Text {
                    id: label
                    visible: text.length > 0
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.max(0, Math.min(implicitWidth, rightPart.width - rightPart.startPadding
                                                               - rightPart.endPadding - rightRow.fixedWidth))
                    text: control.text
                    font: control.font
                    color: control.__foreground
                    elide: Text.ElideRight
                }
                Icon {
                    id: rightIcon
                    visible: control.Blueprint.rightIcon.length > 0
                    anchors.verticalCenter: parent.verticalCenter
                    name: control.Blueprint.rightIcon
                    color: control.__iconColor
                }
                // Blueprint: small 18x20 (2px from the text), large 8px from the text.
                T.AbstractButton {
                    id: removeButton
                    visible: control.removable
                    anchors.verticalCenter: parent.verticalCenter
                    implicitWidth: control.__large ? 22 : 18 - (control.__gap - 2)
                    implicitHeight: 20
                    focusPolicy: Qt.NoFocus
                    hoverEnabled: true
                    onClicked: control.removed()
                    Accessible.name: qsTr("Remove")
                    contentItem: Item {
                        Icon {
                            anchors.centerIn: parent
                            name: "small-cross"
                            color: control.__minimal ? Tokens.of(control.__dark).icon
                                                     : Tokens.alpha(control.__foreground, removeButton.hovered ? 1 : 0.7)
                        }
                    }
                }
            }
        }
    }

    background: Rectangle {
        implicitWidth: control.__large ? 30 : 20
        implicitHeight: control.__large ? 30 : 20
        radius: control.__radius
        color: control.__outerTint

        FocusRing {
            visible: control.visualFocus
            targetRadius: parent.radius
            border.color: Tokens.of(control.__dark).focus
        }
    }
}
