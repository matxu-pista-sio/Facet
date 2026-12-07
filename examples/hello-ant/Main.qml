// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Facet.Ant   // for Ant.* attached properties, Ant.token and extra components

ApplicationWindow {
    width: 460
    height: 240
    visible: true
    title: qsTr("Hello Facet.Ant")

    // The theme seed, like antd's ConfigProvider: everything below derives from it.
    Ant.theme: Ant.System              // follow the OS light/dark setting
    Ant.primaryColor: "#00b96b"
    Ant.borderRadius: 4

    ColumnLayout {
        anchors.centerIn: parent
        spacing: 12

        Label {
            text: qsTr("Plain QtQuick.Controls, drawn by Ant Design.")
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
                icon.name: "SmileOutlined"     // any Ant Design icon name
                Ant.type: Ant.Primary
            }
        }
    }
}
