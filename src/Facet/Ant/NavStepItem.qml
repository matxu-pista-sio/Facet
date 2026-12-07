// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// One antd 6 Steps item (steps/style): icon, then a section with the header
// (title, subtitle, rail to the next step) and the description below. The
// rail takes the status of the next step. Laid out by Steps.qml.
pragma ComponentBehavior: Bound
import QtQuick
import Facet.Ant

Item {
    id: root

    required property int index
    required property var item          // { title, subTitle, description, icon, disabled }
    required property string status     // wait | process | finish | error
    required property string railStatus // status of the next step
    required property bool active
    required property bool last
    required property bool clickable
    required property bool small
    required property bool dot
    required property bool vertical
    required property bool outlined

    signal activated(int index)

    readonly property AntToken __t: Ant.token
    readonly property bool titleBelow: dot && !vertical
    readonly property string title: item.title ?? ""
    readonly property string subTitle: item.subTitle ?? ""
    readonly property string description: item.description ?? ""
    readonly property string customIcon: !dot && item.icon ? item.icon : ""
    readonly property bool hoverable: clickable && !active && item.disabled !== true
    readonly property bool hovered: hoverable && area.containsMouse

    // Sizes (steps/style: prepareComponentToken, small.js, progress-dot.js).
    readonly property real iconSize: dot ? (active ? __t.controlHeightLG / 4 : __t.controlHeight / 4)
                                   : small ? __t.fontSizeHeading3 : __t.controlHeight
    readonly property real iconSizeMax: dot ? __t.controlHeightLG / 4 : (small ? __t.fontSizeHeading3 : __t.controlHeight)
    readonly property real railSize: dot ? __t.lineWidthBold : __t.lineWidth
    readonly property real titleHeight: small ? __t.fontHeight : __t.fontHeightLG
    readonly property real headingHeight: titleBelow ? iconSizeMax : Math.max(iconSize, titleHeight)
    readonly property real railMargin: small ? __t.marginXS : __t.margin
    readonly property real wrapperGap: vertical ? __t.margin : __t.marginXS

    // Colors by status (status.js, filled and outlined variants).
    readonly property color titleColor: hovered ? (status === "error" ? __t.colorErrorHover : __t.colorPrimaryHover)
        : status === "error" ? __t.colorError
        : status === "wait" ? __t.colorTextDescription : __t.colorText
    readonly property color contentColor: hovered ? (status === "error" ? __t.colorErrorHover : __t.colorPrimaryHover)
        : status === "error" ? __t.colorError
        : active ? __t.colorText : __t.colorTextDescription
    readonly property color railColor: railStatus === "error" ? __t.colorError
        : railStatus === "wait" ? __t.colorTextDisabled : __t.colorPrimary

    readonly property var iconColors: {
        const t = __t
        const wait = status === "wait", err = status === "error"
        if (dot) {
            const c = err ? t.colorError : wait ? t.colorTextDisabled : t.colorPrimary
            return { bg: outlined ? "transparent" : c, border: outlined ? c : "transparent", text: c }
        }
        if (customIcon.length > 0)
            return { bg: "transparent", border: "transparent",
                     text: err ? t.colorError : wait ? t.colorTextDisabled : t.colorPrimary }
        if (outlined) {
            const line = err ? (hovered ? t.colorErrorHover : t.colorError)
                       : wait ? (hovered ? t.colorPrimaryHover : t.colorTextDisabled)
                       : (hovered ? t.colorPrimaryHover : t.colorPrimary)
            const bg = active ? (err ? t.colorErrorBg : wait ? t.colorFillTertiary : t.colorPrimaryBg)
                     : t.colorBgContainer
            return { bg: bg, border: line, text: line }
        }
        if (active)
            return { bg: err ? t.colorError : t.colorPrimary, border: "transparent", text: t.colorTextLightSolid }
        if (hovered)
            return { bg: err ? t.colorErrorBgFilledHover : t.colorPrimaryBgHover, border: "transparent",
                     text: err ? t.colorError : t.colorPrimary }
        if (err)
            return { bg: t.colorErrorBg, border: "transparent", text: t.colorError }
        if (wait)
            return { bg: t.colorFillTertiary, border: "transparent", text: t.colorTextLabel }
        return { bg: t.colorPrimaryBg, border: "transparent", text: t.colorPrimary }
    }

    // Natural widths, used by Steps to share out the free space.
    readonly property real headerNaturalWidth: titleText.implicitWidth
        + (subTitle.length > 0 ? __t.marginXS + subTitleText.implicitWidth : 0)
        + (!last && !vertical && !titleBelow ? railMargin : 0)
    readonly property real naturalWidth: iconSizeMax + wrapperGap
        + Math.max(headerNaturalWidth, description.length > 0 ? Math.min(descriptionText.implicitWidth, 240) : 0)

    implicitWidth: titleBelow ? Math.max(iconSizeMax, titleText.implicitWidth, descriptionText.implicitWidth) : naturalWidth
    implicitHeight: titleBelow ? belowLayout.y + belowLayout.implicitHeight
                  : vertical ? Math.max(__t.controlHeight * 1.5, section.implicitHeight + (last ? 0 : __t.paddingSM))
                  : Math.max(iconSizeMax, section.implicitHeight)

    // ---- Icon --------------------------------------------------------------
    Rectangle {
        id: iconBox
        x: root.titleBelow ? (root.width - width) / 2
         : (root.iconSizeMax - root.iconSize) / 2
        y: (root.headingHeight - root.iconSize) / 2
        width: root.iconSize
        height: root.iconSize
        radius: root.iconSize / 2
        color: root.iconColors.bg
        border.width: root.dot ? root.__t.lineWidthBold : root.__t.lineWidth
        border.color: root.iconColors.border

        Behavior on color { ColorAnimation { duration: root.__t.motionDurationSlow } }

        Text {
            visible: !root.dot && root.customIcon.length === 0 && root.status !== "finish" && root.status !== "error"
            anchors.centerIn: parent
            text: root.index + 1
            font.pixelSize: root.__t.fontSize
            color: root.iconColors.text
        }
        Icon {
            visible: !root.dot && root.customIcon.length === 0 && (root.status === "finish" || root.status === "error")
            anchors.centerIn: parent
            name: root.status === "error" ? "CloseOutlined" : "CheckOutlined"
            size: root.__t.fontSize
            color: root.iconColors.text
        }
        Icon {
            visible: root.customIcon.length > 0
            anchors.centerIn: parent
            name: root.customIcon
            size: root.__t.controlHeightSM
            color: root.iconColors.text
        }
    }

    // ---- Title beside the icon (horizontal and vertical steps) -----------------
    Item {
        id: section
        visible: !root.titleBelow
        x: root.iconSizeMax + root.wrapperGap
        width: Math.max(0, root.width - x)
        implicitHeight: Math.max(root.headingHeight, header.height) + (root.description.length > 0 ? descriptionText.height : 0)

        Item {
            id: header
            width: parent.width
            height: root.headingHeight

            Row {
                id: headerRow
                anchors.verticalCenter: parent.verticalCenter
                spacing: root.__t.marginXS
                Text {
                    id: titleText
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.title
                    font.pixelSize: root.small ? root.__t.fontSize : root.__t.fontSizeLG
                    color: root.titleColor
                    Behavior on color { ColorAnimation { duration: root.__t.motionDurationSlow } }
                }
                Text {
                    id: subTitleText
                    visible: root.subTitle.length > 0
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.subTitle
                    font.pixelSize: root.__t.fontSize
                    color: root.contentColor
                }
            }
        }

        Text {
            id: descriptionText
            visible: root.description.length > 0
            y: header.height
            width: parent.width
            text: root.description
            wrapMode: Text.Wrap
            font.pixelSize: root.__t.fontSize
            lineHeightMode: Text.FixedHeight
            lineHeight: root.__t.fontHeight
            color: root.contentColor
            Behavior on color { ColorAnimation { duration: root.__t.motionDurationSlow } }
        }
    }

    // Horizontal rail: after the title, centred on the icon.
    Rectangle {
        visible: !root.last && !root.vertical && !root.titleBelow
        x: section.x + headerRow.width + root.railMargin
        y: Math.round(root.iconSizeMax / 2 - root.railSize / 2)
        width: Math.max(0, root.width - x)
        height: root.railSize
        color: root.railColor
        Behavior on color { ColorAnimation { duration: root.__t.motionDurationSlow } }
    }

    // Vertical rail: from below the icon to the next step.
    Rectangle {
        visible: !root.last && root.vertical
        readonly property real railOffset: (root.headingHeight - root.iconSize) / 2
        x: Math.round(root.iconSizeMax / 2 - root.railSize / 2)
        y: root.iconSize + railOffset + root.__t.marginXXS * 1.5
        width: root.railSize
        height: Math.max(0, root.height - y - (root.__t.marginXXS * 1.5 - railOffset))
        color: root.railColor
        Behavior on color { ColorAnimation { duration: root.__t.motionDurationSlow } }
    }

    // ---- Title below the dot (horizontal dot steps) ---------------------------
    Column {
        id: belowLayout
        visible: root.titleBelow
        y: root.headingHeight + (root.small ? root.__t.paddingXS : root.__t.paddingSM)
        width: root.width
        spacing: 0

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: root.title
            wrapMode: Text.Wrap
            font.pixelSize: root.small ? root.__t.fontSize : root.__t.fontSizeLG
            color: root.titleColor
        }
        Text {
            visible: root.subTitle.length > 0
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: root.subTitle
            font.pixelSize: root.__t.fontSize
            color: root.contentColor
        }
        Text {
            visible: root.description.length > 0
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: root.description
            wrapMode: Text.Wrap
            font.pixelSize: root.__t.fontSize
            lineHeightMode: Text.FixedHeight
            lineHeight: root.__t.fontHeight
            color: root.contentColor
        }
    }

    // Dot rail: from this dot to the next item's dot, 4px gap on both ends.
    Rectangle {
        visible: !root.last && root.titleBelow
        x: root.width / 2 + root.iconSize / 2 + root.__t.marginXXS
        y: Math.round(root.iconSizeMax / 2 - root.railSize / 2)
        width: Math.max(0, root.width - root.iconSize - 2 * root.__t.marginXXS)
        height: root.railSize
        color: root.railColor
    }

    MouseArea {
        id: area
        anchors.fill: parent
        enabled: root.hoverable
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.activated(root.index)
    }
}
