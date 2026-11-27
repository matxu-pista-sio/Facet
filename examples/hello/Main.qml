// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Facet.Blueprint   // only needed for Blueprint.* attached properties and extra components

ApplicationWindow {
    width: 420
    height: 220
    visible: true
    title: qsTr("Hello Facet")

    // Follows the OS light/dark setting; try Blueprint.Dark.
    Blueprint.theme: Blueprint.System

    ColumnLayout {
        anchors.centerIn: parent
        spacing: 12

        Label {
            text: qsTr("Plain QtQuick.Controls, drawn by Blueprint.")
        }
        TextField {
            Layout.fillWidth: true
            placeholderText: qsTr("Your name")
        }
        RowLayout {
            spacing: 8
            Button {
                text: qsTr("Cancel")
            }
            Button {
                text: qsTr("Say hello")
                icon.name: "hand"            // any Blueprint icon name
                Blueprint.intent: Blueprint.Primary
            }
        }
    }
}
