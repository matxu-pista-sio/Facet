// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// An Ant Design icon, by its React component name.
//
//     Icon { name: "SearchOutlined" }
//     Icon { name: "HeartFilled"; color: "#eb2f96"; size: 20 }
//     Icon { name: "CheckCircleTwoTone"; twoToneColor: "#52c41a" }
//     Icon { name: "LoadingOutlined"; spin: true }
//
// Like antd, the default size is the font size (14px) and the color is the
// surrounding text color. Browse all 848 names in the gallery's Icons page.
import QtQuick
import Facet.Ant

Item {
    id: root

    property string name
    property int size: Ant.token.fontSize
    property color color: Ant.token.colorText
    // TwoTone icons: primary color; the light layer is derived from it like antd.
    property color twoToneColor: Ant.token.colorPrimary
    property color twoToneSecondaryColor: Colors.generate(twoToneColor)[0]
    property bool spin: false
    property real rotate: 0

    readonly property bool valid: name.length > 0 && AntIcons.contains(name)
    readonly property bool twoTone: valid && AntIcons.isTwoTone(name)

    implicitWidth: valid ? size : 0
    implicitHeight: valid ? size : 0
    Accessible.ignored: true

    Item {
        id: glyphs
        anchors.fill: parent
        rotation: root.rotate

        Text {
            visible: root.twoTone
            anchors.fill: parent
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            lineHeightMode: Text.FixedHeight
            lineHeight: root.size
            text: root.twoTone ? AntIcons.glyph(root.name) : ""
            font.family: AntIcons.secondaryFamily
            font.pixelSize: root.size
            font.hintingPreference: Font.PreferNoHinting
            color: root.twoToneSecondaryColor
        }
        Text {
            anchors.fill: parent
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            lineHeightMode: Text.FixedHeight
            lineHeight: root.size
            text: AntIcons.glyph(root.name)
            font.family: AntIcons.family
            font.pixelSize: root.size
            font.hintingPreference: Font.PreferNoHinting
            color: root.twoTone ? root.twoToneColor : root.color
        }

        RotationAnimator on rotation {
            running: root.spin && root.visible
            from: root.rotate
            to: root.rotate + 360
            duration: 1000
            loops: Animation.Infinite
        }
    }
}
