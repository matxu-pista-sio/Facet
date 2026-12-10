// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The suffix of Select-like controls (select/style/select-input.js): a
// fontSizeIcon (12px) icon in colorTextQuaternary -- DownOutlined,
// SearchOutlined while searching, a spinning LoadingOutlined while loading,
// or a custom icon -- that fades out (opacity, motionDurationMid) for the
// allowClear CloseCircleFilled while the control is hovered. The clear icon
// turns colorIcon under the pointer.
import QtQuick
import Facet.Ant

Item {
    id: root

    required property AntToken token
    property string iconName: "DownOutlined"
    property bool spin
    property bool clearVisible

    signal clearClicked()

    implicitWidth: token.fontSizeIcon
    implicitHeight: token.fontSizeIcon

    Icon {
        anchors.centerIn: parent
        name: root.iconName
        spin: root.spin
        size: root.token.fontSizeIcon
        color: root.token.colorTextQuaternary
        opacity: root.clearVisible ? 0 : 1
        visible: opacity > 0

        Behavior on opacity {
            NumberAnimation { duration: root.token.motionDurationMid }
        }
    }

    Icon {
        anchors.centerIn: parent
        name: "CloseCircleFilled"
        size: root.token.fontSizeIcon
        color: clearArea.containsMouse ? root.token.colorIcon : root.token.colorTextQuaternary
        opacity: root.clearVisible ? 1 : 0
        visible: opacity > 0

        Behavior on opacity {
            NumberAnimation { duration: root.token.motionDurationMid }
        }
        Behavior on color {
            ColorAnimation { duration: root.token.motionDurationMid }
        }

        MouseArea {
            id: clearArea
            anchors.fill: parent
            anchors.margins: -4
            enabled: root.clearVisible
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.clearClicked()
        }
    }
}
