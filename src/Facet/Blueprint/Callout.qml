// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint Callout: a highlighted block of text, optionally with a title and icon.
//
//     Callout { title: "Heads up"; text: "This change cannot be undone." }
//     Callout {
//         Blueprint.intent: Blueprint.Warning
//         title: "Unsaved changes"
//         text: "Your edits will be lost."
//     }
//     Callout { icon: ""; compact: true; text: "No icon, compact." }
//     Callout { title: "Custom body"; Button { text: "Retry" } }   // any content
//
// An intent picks Blueprint's default icon (info-sign, tick, warning-sign,
// error); set `icon` to another name, or to "" to hide it.
// `Blueprint.variant: Blueprint.Minimal` removes the background.
// Spec section 13.
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.Control {
    id: control

    // Children are placed below the title and text.
    default property alias content: extra.data

    property string title
    // Body text, drawn in the callout's (intent) text color.
    property string text
    property string icon: {
        switch (Blueprint.intent) {
        case Blueprint.Primary: return "info-sign"
        case Blueprint.Success: return "tick"
        case Blueprint.Warning: return "warning-sign"
        case Blueprint.Danger: return "error"
        }
        return ""
    }
    property bool compact

    readonly property bool __dark: Blueprint.dark
    readonly property int __intent: Blueprint.intent
    readonly property bool __hasIcon: icon.length > 0 && BlueprintIcons.contains(icon)
    readonly property color __textColor: Tokens.intentTextColor(__intent, __dark)
    readonly property int __pad: compact ? 8 : 16

    implicitWidth: Math.max(titleLabel.visible ? titleLabel.implicitWidth : 0,
                            bodyText.visible ? bodyText.implicitWidth : 0,
                            extra.childrenRect.width) + leftPadding + rightPadding
    implicitHeight: column.implicitHeight + topPadding + bottomPadding

    topPadding: __pad
    bottomPadding: __pad
    rightPadding: __pad
    leftPadding: __hasIcon ? (compact ? 32 : 40) : __pad

    font.pixelSize: Tokens.fontSize

    contentItem: Item {
        Column {
            id: column
            width: parent.width
            spacing: 0

            Text {
                id: titleLabel
                visible: control.title.length > 0
                width: parent.width
                topPadding: 2
                bottomPadding: bodyText.visible || extra.children.length > 0 ? 4 : 0
                text: control.title
                font.pixelSize: Tokens.fontSizeLarge
                font.weight: Font.DemiBold
                color: control.__textColor
                wrapMode: Text.Wrap
            }
            Text {
                id: bodyText
                visible: control.text.length > 0
                width: parent.width
                text: control.text
                font: control.font
                color: control.__textColor
                wrapMode: Text.Wrap
                lineHeight: 1.5
                textFormat: Text.AutoText
                onLinkActivated: link => Qt.openUrlExternally(link)
            }
            Item {
                id: extra
                width: parent.width
                height: childrenRect.height
            }
        }
    }

    background: Rectangle {
        radius: Tokens.radius
        color: control.Blueprint.variant !== Blueprint.Solid ? "transparent"
             : control.__intent === Blueprint.NoIntent ? Tokens.alpha(Colors.gray3, control.__dark ? 0.2 : 0.15)
             : Tokens.alpha(Tokens.intentColor(control.__intent), control.__dark ? 0.2 : 0.1)

        Icon {
            visible: control.__hasIcon
            x: control.compact ? 8 : 16
            y: control.compact ? 10 : 18
            name: control.icon
            color: control.__intent === Blueprint.NoIntent ? Tokens.of(control.__dark).icon : control.__textColor
        }
    }
}
