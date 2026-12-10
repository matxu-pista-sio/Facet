// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// A selected value in a multiple / tags Select (select/style/
// select-input-multiple.js): multipleItemHeight high (controlHeightSM,
// controlHeightXS small, controlHeight large), a 1px transparent border,
// multipleItemBg (colorFillSecondary) and borderRadiusSM (XS small, the
// base radius large), padding 0 4 0 8 around the label and a 10px
// CloseOutlined in colorIcon (colorIconHover when hovered). The filled
// variant uses colorBgContainer with a colorSplit border.
import QtQuick
import Facet.Ant

Item {
    id: root

    required property AntToken token
    property string text
    property bool closable: true
    property bool filled
    property real itemHeight: token.controlHeightSM
    property real radius: token.borderRadiusSM
    property real fontPixelSize: token.fontSize
    property real maximumWidth: Infinity
    property bool mirrored

    signal removeClicked()

    readonly property real __border: token.lineWidth
    readonly property real __removeSize: 10
    readonly property real __naturalWidth: __border * 2 + token.paddingXS + label.implicitWidth + token.paddingXXS
                                           + (closable ? __removeSize : 0) + token.paddingXXS

    implicitWidth: Math.min(__naturalWidth, maximumWidth)
    implicitHeight: itemHeight

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.filled && root.enabled ? root.token.colorBgContainer : root.token.colorFillSecondary
        border.width: root.__border
        border.color: root.filled && root.enabled ? root.token.colorSplit : "transparent"
    }

    Text {
        id: label
        x: root.mirrored ? root.width - width - root.__border - root.token.paddingXS
                         : root.__border + root.token.paddingXS
        width: Math.max(0, root.width - (root.__naturalWidth - implicitWidth))
        anchors.verticalCenter: parent.verticalCenter
        text: root.text
        elide: Text.ElideRight
        font.pixelSize: root.fontPixelSize
        color: root.enabled ? root.token.colorText : root.token.colorTextDisabled
    }

    Icon {
        id: remove
        visible: root.closable
        x: root.mirrored ? root.__border + root.token.paddingXXS
                         : root.width - root.__border - root.token.paddingXXS - width
        anchors.verticalCenter: parent.verticalCenter
        name: "CloseOutlined"
        size: root.__removeSize
        color: removeArea.containsMouse ? root.token.colorIconHover : root.token.colorIcon

        Behavior on color {
            ColorAnimation { duration: root.token.motionDurationMid }
        }

        MouseArea {
            id: removeArea
            anchors.fill: parent
            anchors.margins: -3
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.removeClicked()
        }
    }
}
