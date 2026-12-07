// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Tag.CheckableTag: a tag that toggles like a checkbox.
//
//     CheckableTag { text: "Movies" }
//     CheckableTag { text: "Books"; checked: true }
//     Repeater {
//         model: ["Movies", "Books", "Music", "Sports"]
//         CheckableTag { required property string modelData; text: modelData }
//     }
//
// Unchecked it is plain text (colorPrimary on colorFillSecondary on hover);
// checked it fills with colorPrimary. icon.name adds an Ant icon.
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.AbstractButton {
    id: control

    readonly property AntToken __t: Ant.token
    readonly property color __background: {
        const t = __t
        if (!enabled)
            return checked ? t.colorBgContainerDisabled : "transparent"
        if (down)
            return t.colorPrimaryActive
        if (checked)
            return hovered ? t.colorPrimaryHover : t.colorPrimary
        return hovered ? t.colorFillSecondary : "transparent"
    }
    readonly property color __text: !enabled ? __t.colorTextDisabled
                                  : (checked || down) ? __t.colorTextLightSolid
                                  : hovered ? __t.colorPrimary : __t.colorText

    implicitWidth: implicitContentWidth + leftPadding + rightPadding
    implicitHeight: implicitContentHeight + topPadding + bottomPadding

    checkable: true
    hoverEnabled: true
    leftPadding: 8
    rightPadding: 8
    topPadding: __t.lineWidth
    bottomPadding: __t.lineWidth
    spacing: 8 - __t.lineWidth

    font.pixelSize: __t.fontSizeSM
    icon.width: __t.fontSizeSM
    icon.height: __t.fontSizeSM
    icon.color: __text

    HoverHandler {
        cursorShape: control.enabled ? Qt.PointingHandCursor : Qt.ForbiddenCursor
    }

    contentItem: Row {
        spacing: control.spacing

        Icon {
            visible: control.icon.name.length > 0 && AntIcons.contains(control.icon.name)
            anchors.verticalCenter: parent.verticalCenter
            name: control.icon.name
            size: control.icon.width
            color: control.icon.color
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: control.text
            font: control.font
            color: control.__text
            lineHeightMode: Text.FixedHeight
            lineHeight: Math.round(control.__t.lineHeightSM * control.__t.fontSizeSM)
            verticalAlignment: Text.AlignVCenter
        }
    }

    background: Rectangle {
        radius: control.__t.borderRadiusSM
        color: control.__background

        Behavior on color {
            ColorAnimation { duration: control.__t.motionDurationMid }
        }

        FocusOutline {
            visible: control.visualFocus
            targetRadius: control.__t.borderRadiusSM
            lineWidth: control.__t.lineWidthFocus
            border.color: control.__t.colorPrimaryBorder
        }
    }
}
