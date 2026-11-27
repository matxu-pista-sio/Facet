// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// One <kbd> key of a KeyCombo. Spec section 33.
import QtQuick
import Facet.Blueprint

Item {
    id: root

    property string icon
    property string text
    property bool minimal

    readonly property bool __dark: Blueprint.dark
    readonly property ThemeTokens __t: Tokens.of(__dark)

    implicitWidth: minimal ? row.implicitWidth : Math.max(24, row.implicitWidth + 8)
    implicitHeight: minimal ? Math.max(16, row.implicitHeight) : 24

    SurfaceBackground {
        visible: !root.minimal
        anchors.fill: parent
        dark: root.__dark
        elevation: 1
        color: root.__dark ? Colors.darkGray3 : Colors.white
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 4
        Icon {
            visible: root.icon.length > 0
            anchors.verticalCenter: parent.verticalCenter
            name: root.icon
            color: root.__t.textMuted
        }
        Text {
            visible: root.text.length > 0
            anchors.verticalCenter: parent.verticalCenter
            text: root.text
            font.pixelSize: root.minimal ? Tokens.fontSize : Tokens.fontSizeSmall
            color: root.__t.textMuted
        }
    }
}
