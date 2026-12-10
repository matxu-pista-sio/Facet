// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The suffix of antd's picker inputs (date-picker/style/index.js): the
// calendar / clock icon in colorTextQuaternary, which turns into the clear
// button (CloseCircleFilled, colorIcon on hover) while the picker is
// hovered or focused and has a value; both fade over motionDurationMid.
pragma ComponentBehavior: Bound
import QtQuick
import Facet.Ant

Item {
    id: root

    required property AntToken token
    property string icon: "CalendarOutlined"
    // Show the clear button instead of the icon.
    property bool clearable

    signal cleared()

    implicitWidth: token.fontSize
    implicitHeight: token.fontSize

    Icon {
        anchors.centerIn: parent
        name: root.icon
        size: root.token.fontSize
        color: root.enabled ? root.token.colorTextQuaternary : root.token.colorTextDisabled
        opacity: root.clearable ? 0 : 1

        Behavior on opacity {
            NumberAnimation { duration: root.token.motionDurationMid }
        }
    }

    Icon {
        anchors.centerIn: parent
        name: "CloseCircleFilled"
        size: root.token.fontSize
        color: clearArea.containsMouse ? root.token.colorIcon : root.token.colorTextQuaternary
        opacity: root.clearable ? 1 : 0

        Behavior on opacity {
            NumberAnimation { duration: root.token.motionDurationMid }
        }
        Behavior on color {
            ColorAnimation { duration: root.token.motionDurationMid }
        }
    }

    MouseArea {
        id: clearArea
        anchors.fill: parent
        anchors.margins: -4
        enabled: root.clearable && root.enabled
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.cleared()
    }
}
