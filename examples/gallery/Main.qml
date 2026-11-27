// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
import QtQuick
import QtQuick.Controls

ApplicationWindow {
    id: root
    property alias page: content.page
    property alias themeName: content.themeName
    property alias bare: content.bare
    width: 1200
    height: 800
    visible: true
    title: qsTr("Facet Gallery")

    GalleryContent {
        id: content
        anchors.fill: parent
    }
}
