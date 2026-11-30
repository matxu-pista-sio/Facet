// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
import QtQuick
import QtQuick.Controls

ApplicationWindow {
    id: root

    required property string galleryComponent   // "BlueprintGallery" or "AntGallery"
    required property string page
    required property string themeName
    required property bool bare

    width: 1200
    height: 800
    visible: true
    title: qsTr("Facet Gallery")

    Loader {
        anchors.fill: parent
        Component.onCompleted: {
            const props = { themeName: root.themeName, bare: root.bare }
            if (root.page.length > 0)
                props.page = root.page
            setSource(Qt.resolvedUrl((root.galleryComponent === "AntGallery" ? "ant/" : "blueprint/")
                                     + root.galleryComponent + ".qml"), props)
        }
    }
}
