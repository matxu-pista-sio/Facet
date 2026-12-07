// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Typography.Link: a clickable text link.
//
//     Link { text: "Ant Design"; href: "https://ant.design" }
//     Link { text: "Open settings"; onClicked: settings.open() }
//     Link { text: "Disabled"; enabled: false }
//     Link { text: "Delete"; type: Typography.Danger }
//
// Colors: colorLink, colorLinkHover on hover, colorLinkActive while pressed,
// colorTextDisabled when disabled; `type` recolors it like Typography.
// Clicking emits clicked() and, when `href` is set, opens it.
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.AbstractButton {
    id: control

    property url href
    property int type: Typography.Default
    property bool underline
    property bool strong
    property bool italic

    readonly property AntToken __t: Ant.token
    readonly property color __color: {
        const t = __t
        if (!enabled)
            return t.colorTextDisabled
        switch (type) {
        case Typography.Secondary: return t.colorTextDescription
        case Typography.Success: return t.colorSuccessText
        case Typography.Warning: return t.colorWarningText
        case Typography.Danger:
            return down ? t.colorErrorTextActive : hovered ? t.colorErrorTextHover : t.colorErrorText
        }
        return down ? t.colorLinkActive : hovered ? t.colorLinkHover : t.colorLink
    }

    implicitWidth: implicitContentWidth + leftPadding + rightPadding
    implicitHeight: implicitContentHeight + topPadding + bottomPadding
    padding: 0
    hoverEnabled: true
    focusPolicy: Qt.TabFocus

    onClicked: {
        if (href.toString().length > 0)
            Qt.openUrlExternally(href)
    }

    HoverHandler {
        cursorShape: control.enabled ? Qt.PointingHandCursor : Qt.ForbiddenCursor
    }

    contentItem: Text {
        text: control.text
        color: control.__color
        lineHeightMode: Text.FixedHeight
        lineHeight: Math.round(control.__t.fontSize * control.__t.lineHeight)
        verticalAlignment: Text.AlignVCenter
        font.pixelSize: control.__t.fontSize
        font.underline: control.underline
        font.italic: control.italic
        font.weight: control.strong ? control.__t.fontWeightStrong : Font.Normal

        Behavior on color {
            ColorAnimation { duration: control.__t.motionDurationSlow }
        }
    }

    background: Item {
        FocusOutline {
            visible: control.visualFocus
            targetRadius: control.__t.borderRadiusSM
            lineWidth: control.__t.lineWidthFocus
            border.color: control.__t.colorPrimaryBorder
        }
    }
}
