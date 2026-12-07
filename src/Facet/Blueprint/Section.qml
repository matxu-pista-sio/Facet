// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint Section: a card with a header (icon, title, subtitle, right
// element) whose body can be collapsed. Fill it with SectionCards.
//
//     Section {
//         Layout.fillWidth: true
//         title: "Layers"
//         subtitle: "3 visible"
//         icon: "layers"
//         collapsible: true
//         headerRight: [ Tag { text: "New"; Blueprint.intent: Blueprint.Primary } ]
//         SectionCard { Label { text: "First card" } }
//         SectionCard { Label { text: "Second card" } }
//     }
//
// Spec section 26.
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.Control {
    id: control

    property string title
    property string subtitle
    property string icon
    property bool compact
    property bool collapsible
    property bool collapsed
    // Items shown on the right side of the header.
    property alias headerRight: userRight.data
    // Body: usually SectionCards. They stack with 1px separators.
    default property alias content: body.data

    readonly property bool __dark: Blueprint.dark
    readonly property ThemeTokens __t: Tokens.of(__dark)

    implicitWidth: Math.max(header.implicitWidth, body.implicitWidth)
    implicitHeight: header.height + bodyClip.height
    font.pixelSize: Tokens.fontSize

    contentItem: Item {
        Rectangle {
            id: header
            width: parent.width
            height: control.compact ? 40 : 50
            implicitWidth: (control.compact ? 32 : 40) + headerLeft.implicitWidth + rightRow.implicitWidth + 20
            topLeftRadius: Tokens.radius
            topRightRadius: Tokens.radius
            bottomLeftRadius: control.collapsed ? Tokens.radius : 0
            bottomRightRadius: control.collapsed ? Tokens.radius : 0
            color: control.collapsible && headerHover.hovered
                   ? (control.__dark ? Colors.darkGray4 : Colors.lightGray5) : "transparent"

            HoverHandler {
                id: headerHover
                enabled: control.collapsible
                cursorShape: Qt.PointingHandCursor
            }
            TapHandler {
                enabled: control.collapsible
                onTapped: control.collapsed = !control.collapsed
            }

            Row {
                id: headerLeft
                x: control.compact ? 16 : 20
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, parent.width - x - rightRow.width - 2 * x)
                spacing: 8

                Icon {
                    visible: control.icon.length > 0
                    anchors.verticalCenter: parent.verticalCenter
                    name: control.icon
                    color: control.__t.text
                }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2
                    Text {
                        text: control.title
                        font.pixelSize: Tokens.fontSize
                        font.weight: Font.DemiBold
                        color: control.__t.text
                        elide: Text.ElideRight
                    }
                    Text {
                        visible: control.subtitle.length > 0
                        text: control.subtitle
                        font.pixelSize: Tokens.fontSize
                        color: control.__t.textMuted
                        elide: Text.ElideRight
                    }
                }
            }

            Row {
                id: rightRow
                anchors.right: parent.right
                anchors.rightMargin: control.compact ? 16 : 20
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                Row {
                    id: userRight
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8
                }
                Icon {
                    visible: control.collapsible
                    anchors.verticalCenter: parent.verticalCenter
                    name: control.collapsed ? "chevron-down" : "chevron-up"
                    color: control.__t.icon
                }
            }

            Rectangle {
                visible: !control.collapsed
                anchors.bottom: parent.bottom
                width: parent.width
                height: 1
                color: control.__t.divider
            }
        }

        Item {
            id: bodyClip
            anchors.top: header.bottom
            width: parent.width
            height: control.collapsed ? 0 : body.implicitHeight
            clip: true
            Behavior on height {
                NumberAnimation {
                    duration: Tokens.layoutTransitionDuration
                    easing.type: Easing.Bezier
                    easing.bezierCurve: Tokens.easeCurve
                }
            }

            Column {
                id: body
                width: parent.width
            }
        }
    }

    background: SurfaceBackground {
        dark: control.__dark
        color: control.__t.surface
        radius: Tokens.radius
    }
}
