// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint NonIdealState: an empty, error or loading state with an icon,
// a title, a description and an optional action.
//
//     NonIdealState {
//         anchors.centerIn: parent
//         icon: "search"
//         title: "No search results"
//         description: "Your search didn't match any files."
//         Button { text: "New file"; icon.name: "plus"; Blueprint.variant: Blueprint.Outlined }
//     }
//
// Spec section 28.
import QtQuick
import QtQuick.Layouts
import Facet.Blueprint

Item {
    id: root

    property string icon
    property int iconSize: 48
    property string title
    property string description
    // Children (usually a Button) are shown below the description.
    default property alias action: actionSlot.data

    readonly property ThemeTokens __t: Tokens.of(Blueprint.dark)

    implicitWidth: Math.min(400, column.implicitWidth)
    implicitHeight: column.implicitHeight

    ColumnLayout {
        id: column
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(root.width, 400)
        spacing: 0

        Icon {
            visible: root.icon.length > 0
            Layout.alignment: Qt.AlignHCenter
            Layout.bottomMargin: 20
            name: root.icon
            size: root.iconSize
            // Blueprint's muted visual: a faint gray3 glyph.
            color: Tokens.alpha(Colors.gray3, root.Blueprint.dark ? 0.45 : 0.6)
        }
        Text {
            visible: root.title.length > 0
            Layout.fillWidth: true
            Layout.bottomMargin: 8
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            text: root.title
            font.pixelSize: 18
            font.weight: Font.DemiBold
            color: root.__t.textMuted
        }
        Text {
            visible: root.description.length > 0
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            text: root.description
            font.pixelSize: Tokens.fontSize
            color: root.__t.textMuted
        }
        Item {
            id: actionSlot
            visible: children.length > 0
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 20
            implicitWidth: childrenRect.width
            implicitHeight: childrenRect.height
        }
    }
}
