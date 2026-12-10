// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// GroupBox drawn as a Blueprint Section: a card with a 50px header holding
// the title (14px, semibold), a 1px divider under it and a 20px padded body.
//
//     GroupBox {
//         title: "Network"
//         ColumnLayout { CheckBox { text: "Use proxy" } TextField { placeholderText: "Host" } }
//     }
//     GroupBox { title: "Compact"; compact: true; Label { text: "16px padding, 40px header" } }
//
// `compact` is a Facet.Blueprint addition (as on Section and Card). Without a
// title the box is a plain card. Spec sections 26 and 40.
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.GroupBox {
    id: control

    // Blueprint's compact Section: 40px header, 16px padding.
    property bool compact

    readonly property bool __dark: Blueprint.dark
    readonly property ThemeTokens __t: Tokens.of(__dark)
    readonly property bool __hasTitle: title.length > 0
    readonly property int __headerHeight: compact ? 40 : 50

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding,
                            implicitLabelWidth)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    spacing: 0
    padding: compact ? 16 : 20
    topPadding: (__hasTitle ? __headerHeight : 0) + padding
    font.pixelSize: Tokens.fontSize

    label: Item {
        width: control.width
        height: control.__headerHeight
        implicitWidth: titleText.implicitWidth + 2 * control.padding
        implicitHeight: control.__headerHeight
        visible: control.__hasTitle

        Text {
            id: titleText
            x: control.mirrored ? parent.width - width - control.padding : control.padding
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, parent.width - 2 * control.padding)
            text: control.title
            font.pixelSize: Tokens.fontSize
            font.weight: Font.DemiBold
            color: control.enabled ? control.__t.text : control.__t.textDisabled
            elide: Text.ElideRight
        }

        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 1
            color: control.__t.divider
        }
    }

    background: SurfaceBackground {
        implicitWidth: 200
        dark: control.__dark
        color: control.__t.surface
        radius: Tokens.radius
    }
}
