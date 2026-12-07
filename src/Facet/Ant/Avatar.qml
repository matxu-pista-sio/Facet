// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Avatar: a picture, icon or initials for a person or object.
//
//     Avatar { icon: "UserOutlined" }
//     Avatar { text: "U"; color: "#f56a00" }
//     Avatar { text: "USER"; size: 64 }                 // text scales to fit
//     Avatar { source: "qrc:/me.png"; shape: "square" }
//     Avatar { icon: "UserOutlined"; Ant.size: Ant.Large }
//
// Sizes follow Ant.size: 24 (Small), 32 (Middle), 40 (Large), or set `size`
// in pixels. shape: "circle" (default) or "square". `color` is the
// background (colorTextPlaceholder by default), `textColor` the foreground.
// Like antd, text shrinks to keep a `gap` of 4px on each side.
import QtQuick
import QtQuick.Effects
import Facet.Ant

Item {
    id: root

    property string text
    property string icon
    property url source
    property real size: -1
    property string shape: "circle"
    property color color: __t.colorTextPlaceholder
    property color textColor: __t.colorTextLightSolid
    property real gap: 4
    // AvatarGroup draws a ring in colorBorderBg around each avatar.
    property color borderColor: "transparent"

    readonly property AntToken __t: Ant.token
    readonly property bool __custom: size > 0
    readonly property real __size: __custom ? size
                                  : Ant.size === Ant.Small ? __t.controlHeightSM
                                  : Ant.size === Ant.Large ? __t.controlHeightLG : __t.controlHeight
    readonly property real __radius: shape === "square"
                                     ? (!__custom && Ant.size === Ant.Small ? __t.borderRadiusSM
                                        : !__custom && Ant.size === Ant.Large ? __t.borderRadiusLG : __t.borderRadius)
                                     : __size / 2
    readonly property int __iconSize: __custom ? Math.round(__size / 2)
                                    : Ant.size === Ant.Small ? __t.fontSize
                                    : Ant.size === Ant.Large ? __t.fontSizeHeading3
                                    : Math.round((__t.fontSizeLG + __t.fontSizeXL) / 2)
    readonly property bool __hasImage: source.toString().length > 0 && image.status === Image.Ready

    implicitWidth: __size
    implicitHeight: __size

    Rectangle {
        id: disc
        anchors.fill: parent
        radius: root.__radius
        color: root.__hasImage ? "transparent" : root.color
        visible: !root.__hasImage
    }

    // Images are clipped to the avatar's shape with a mask.
    Image {
        id: image
        anchors.fill: parent
        visible: false
        source: root.source
        fillMode: Image.PreserveAspectCrop
        sourceSize.width: root.__size * 2
        sourceSize.height: root.__size * 2
    }
    Rectangle {
        id: mask
        anchors.fill: parent
        visible: false
        layer.enabled: true
        radius: root.__radius
        color: "black"
    }
    MultiEffect {
        anchors.fill: parent
        visible: root.__hasImage
        source: image
        maskEnabled: true
        maskSource: mask
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1
    }

    Icon {
        visible: !root.__hasImage && root.icon.length > 0
        anchors.centerIn: parent
        name: root.icon
        size: root.__iconSize
        color: root.textColor
    }

    Text {
        id: label
        visible: !root.__hasImage && root.icon.length === 0 && root.text.length > 0
        anchors.centerIn: parent
        text: root.text
        color: root.textColor
        font.pixelSize: root.__custom ? 18 : root.__t.fontSize
        // antd scales the string down so it keeps `gap` on each side.
        scale: implicitWidth > 0 && root.gap * 2 < root.width
               ? Math.min(1, (root.width - root.gap * 2) / implicitWidth) : 1
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: -1
        visible: root.borderColor.a > 0
        radius: root.__radius + 1
        color: "transparent"
        border.width: root.__t.lineWidth
        border.color: root.borderColor
    }
}
