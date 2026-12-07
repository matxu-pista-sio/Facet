// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Empty: the placeholder shown when there is no data.
//
//     Empty { }
//     Empty { image: "simple" }
//     Empty { description: "No customers yet"; Button { text: "Create Now"; Ant.type: Ant.Primary } }
//     Empty { image: "none"; description: "Nothing here" }
//
// image: "default" (antd's illustration, 100px high), "simple" (the small
// box, 40px high, as in tables and selects) or "none". Children are shown
// below the description (antd's footer). The illustrations take their colors
// from the theme.
import QtQuick
import QtQuick.Layouts
import Facet.Ant

Item {
    id: root

    property string image: "default"
    property string description: qsTr("No data")
    // Height of the illustration; antd uses controlHeightLG * 2.5 / controlHeightLG.
    property real imageHeight: image === "simple" ? __t.controlHeightLG : __t.controlHeightLG * 2.5
    default property alias footer: footerRow.data

    readonly property AntToken __t: Ant.token

    implicitWidth: Math.max(picture.visible ? picture.width : 0,
                            descriptionLabel.visible ? descriptionLabel.implicitWidth : 0,
                            footerRow.implicitWidth) + 2 * __t.marginXS
    implicitHeight: layout.implicitHeight

    ColumnLayout {
        id: layout
        x: root.__t.marginXS
        width: root.width - 2 * root.__t.marginXS
        spacing: 0

        Item {
            id: picture
            visible: root.image !== "none"
            Layout.alignment: Qt.AlignHCenter
            Layout.bottomMargin: root.__t.marginXS
            implicitWidth: art.implicitWidth * scaleFactor
            implicitHeight: root.imageHeight

            readonly property real scaleFactor: root.imageHeight / art.implicitHeight
            readonly property Item art: root.image === "simple" ? simple : illustration

            DisplayEmptyImage {
                id: illustration
                visible: root.image !== "simple"
                token: root.__t
                transformOrigin: Item.TopLeft
                scale: picture.scaleFactor
                opacity: root.__t.opacityImage
            }
            DisplayEmptySimpleImage {
                id: simple
                visible: root.image === "simple"
                token: root.__t
                transformOrigin: Item.TopLeft
                scale: picture.scaleFactor
                opacity: root.__t.opacityImage
            }
        }
        Text {
            id: descriptionLabel
            visible: root.description.length > 0
            Layout.alignment: Qt.AlignHCenter
            Layout.maximumWidth: layout.width
            text: root.description
            wrapMode: Text.Wrap
            horizontalAlignment: Text.AlignHCenter
            color: root.__t.colorTextDescription
            font.pixelSize: root.__t.fontSize
            lineHeightMode: Text.FixedHeight
            lineHeight: Math.round(root.__t.fontSize * root.__t.lineHeight)
        }
        Row {
            id: footerRow
            visible: children.length > 0
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: root.__t.margin
            spacing: root.__t.marginXS
        }
    }
}
