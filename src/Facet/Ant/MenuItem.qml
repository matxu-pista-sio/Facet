// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// A row of an antd Dropdown menu: controlHeight tall, borderRadiusSM,
// controlItemBgHover on hover. A checked checkable item gets antd's
// "selected" look (colorPrimary on controlItemBgActive). `Ant.danger: true`
// (on the MenuItem or its Action) makes it red, filled red on hover. A string
// Action.shortcut is shown as the muted right-hand label, and submenus show
// a RightOutlined arrow.
//
//     MenuItem { text: "Settings"; icon.name: "SettingOutlined" }
//     MenuItem { text: "Delete"; Ant.danger: true }
//     Action { text: "Save"; shortcut: "Ctrl+S" }
import QtQuick
import QtQuick.Controls.impl
import QtQuick.Templates as T
import Facet.Ant

T.MenuItem {
    id: control

    readonly property AntToken __t: Ant.token
    readonly property bool __danger: Ant.danger || (action !== null && action.Ant.danger)
    readonly property bool __active: enabled && (highlighted || hovered || (subMenu !== null && subMenu.visible))
    readonly property bool __selected: checkable && checked
    readonly property string __extra: action !== null && typeof action.shortcut === "string" ? action.shortcut : ""
    readonly property color __textColor: !enabled ? __t.colorTextDisabled
                                       : __danger ? (__active ? __t.colorTextLightSolid : __t.colorError)
                                       : __selected ? __t.colorPrimary : __t.colorText

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    topPadding: 0
    bottomPadding: 0
    leftPadding: !mirrored || subMenu === null ? __t.controlPaddingHorizontal
                                               : __t.controlPaddingHorizontal + __t.fontSizeSM
    rightPadding: mirrored || subMenu === null ? __t.controlPaddingHorizontal
                                               : __t.controlPaddingHorizontal + __t.fontSizeSM
    spacing: __t.marginXS
    font.pixelSize: __t.fontSize
    icon.width: __t.fontSizeSM
    icon.height: __t.fontSizeSM
    icon.color: __textColor

    contentItem: Item {
        id: content

        readonly property bool hasAntIcon: control.icon.name.length > 0 && AntIcons.contains(control.icon.name)
        readonly property bool hasImageIcon: !hasAntIcon && (control.icon.source.toString().length > 0
                                                             || control.icon.name.length > 0)
        readonly property bool showIcon: control.display !== T.AbstractButton.TextOnly && (hasAntIcon || hasImageIcon)
        // antd: the icon sits in a min-width (fontSize) box, then marginXS.
        readonly property real iconBox: showIcon ? Math.max(control.__t.fontSize, control.icon.width) + control.spacing : 0
        readonly property real extraBox: control.__extra.length > 0 ? control.__t.padding + extra.implicitWidth : 0

        implicitWidth: iconBox + label.implicitWidth + extraBox
        implicitHeight: Math.max(label.implicitHeight, control.icon.height)

        Icon {
            visible: content.showIcon && content.hasAntIcon
            x: control.mirrored ? content.width - width : 0
            anchors.verticalCenter: parent.verticalCenter
            name: control.icon.name
            size: control.icon.width
            color: control.icon.color
        }
        IconImage {
            visible: content.showIcon && content.hasImageIcon
            x: control.mirrored ? content.width - width : 0
            anchors.verticalCenter: parent.verticalCenter
            name: content.hasAntIcon ? "" : control.icon.name
            source: control.icon.source
            sourceSize.width: control.icon.width
            sourceSize.height: control.icon.height
            color: control.icon.color
        }
        Text {
            id: label
            x: control.mirrored ? content.extraBox : content.iconBox
            width: Math.max(0, content.width - content.iconBox - content.extraBox)
            anchors.verticalCenter: parent.verticalCenter
            visible: control.display !== T.AbstractButton.IconOnly
            text: control.text
            font: control.font
            color: control.__textColor
            elide: Text.ElideRight
            horizontalAlignment: control.mirrored ? Text.AlignRight : Text.AlignLeft
        }
        Text {
            id: extra
            x: control.mirrored ? 0 : content.width - width
            anchors.verticalCenter: parent.verticalCenter
            visible: control.__extra.length > 0
            text: control.__extra
            font.pixelSize: control.__t.fontSizeSM
            color: !control.enabled ? control.__t.colorTextDisabled
                 : control.__danger && control.__active ? control.__t.colorTextLightSolid
                 : control.__t.colorTextDescription
        }
    }

    // antd selectable menus mark selection with the selected look, not a tick.
    indicator: null

    arrow: Icon {
        x: control.mirrored ? control.__t.paddingXS : control.width - width - control.__t.paddingXS
        y: (control.height - height) / 2
        visible: control.subMenu !== null
        name: control.mirrored ? "LeftOutlined" : "RightOutlined"
        size: control.__t.fontSizeIcon
        color: control.enabled ? (control.__danger && control.__active ? control.__t.colorTextLightSolid
                                                                       : control.__t.colorIcon)
                               : control.__t.colorTextDisabled
    }

    background: Rectangle {
        implicitHeight: control.__t.controlHeight
        radius: control.__t.borderRadiusSM
        color: {
            const t = control.__t
            if (!control.enabled)
                return "transparent"
            if (control.__danger)
                return control.__active ? t.colorError : "transparent"
            if (control.__selected)
                return control.__active ? t.controlItemBgActiveHover : t.controlItemBgActive
            return control.__active ? t.controlItemBgHover : "transparent"
        }
        Behavior on color {
            ColorAnimation { duration: control.__t.motionDurationMid }
        }
    }
}
