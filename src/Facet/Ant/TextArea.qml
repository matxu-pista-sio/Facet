// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Input.TextArea.
//
//     TextArea { placeholderText: "Comment"; wrapMode: TextArea.Wrap }
//     TextArea { Ant.variant: Ant.Filled; Ant.status: Ant.Warning }
//
// Same variants, statuses and sizes as TextField. Wrap it in a ScrollView
// for long text.
import QtQuick
import QtQuick.Controls.impl
import QtQuick.Templates as T
import Facet.Ant

T.TextArea {
    id: control

    readonly property AntToken __t: Ant.token
    readonly property real __radius: Ant.variant === Ant.Underlined ? 0
                                   : Ant.size === Ant.Small ? __t.borderRadiusSM
                                   : Ant.size === Ant.Large ? __t.borderRadiusLG : __t.borderRadius
    readonly property real __paddingInline: Ant.size === Ant.Small ? __t.controlPaddingHorizontalSM
                                          : Ant.size === Ant.Large ? __t.controlPaddingHorizontal
                                          : __t.paddingSM
    // antd paddingBlock: half of (controlHeight - one line) minus the border,
    // plus the border itself.
    readonly property real __fontSize: Ant.size === Ant.Large ? __t.fontSizeLG : __t.fontSize
    readonly property real __paddingBlock: {
        const t = __t
        if (Ant.size === Ant.Small)
            return Math.max(Math.round((t.controlHeightSM - __fontSize * t.lineHeight) / 2 * 10) / 10 - t.lineWidth, 0) + t.lineWidth
        if (Ant.size === Ant.Large)
            return Math.max(Math.ceil((t.controlHeightLG - __fontSize * t.lineHeightLG) / 2 * 10) / 10 - t.lineWidth, 0) + t.lineWidth
        return Math.max(Math.round((t.controlHeight - __fontSize * t.lineHeight) / 2 * 10) / 10 - t.lineWidth, 0) + t.lineWidth
    }

    readonly property InputColors __colors: InputColors {
        token: control.__t
        variant: control.Ant.variant
        status: control.Ant.status
        hovered: control.hovered
        focused: control.activeFocus
        enabled: control.enabled
    }

    implicitWidth: Math.max(contentWidth + leftPadding + rightPadding,
                            implicitBackgroundWidth + leftInset + rightInset,
                            placeholder.implicitWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(contentHeight + topPadding + bottomPadding,
                             implicitBackgroundHeight + topInset + bottomInset,
                             placeholder.implicitHeight + topPadding + bottomPadding)

    leftPadding: __paddingInline
    rightPadding: __paddingInline
    topPadding: __paddingBlock
    bottomPadding: __paddingBlock

    font.pixelSize: __fontSize
    hoverEnabled: true

    color: __colors.text
    placeholderTextColor: __t.colorTextPlaceholder
    selectionColor: __t.colorPrimaryBorder
    selectedTextColor: __t.colorText

    ContextMenu.menu: InputContextMenu {
        editor: control
    }

    PlaceholderText {
        id: placeholder
        x: control.leftPadding
        y: control.topPadding
        width: control.width - (control.leftPadding + control.rightPadding)
        height: control.height - (control.topPadding + control.bottomPadding)

        text: control.placeholderText
        font: control.font
        color: control.placeholderTextColor
        verticalAlignment: control.verticalAlignment
        visible: !control.length && !control.preeditText && (!control.activeFocus || control.horizontalAlignment !== Qt.AlignHCenter)
        elide: Text.ElideRight
        renderType: control.renderType
    }

    background: InputBackground {
        implicitWidth: 200
        // antd: min-height controlHeight; two lines by default.
        implicitHeight: Math.max(control.__t.controlHeight, control.__fontSize * control.__t.lineHeight * 2
                                                           + 2 * control.__paddingBlock)
        colors: control.__colors
        radius: control.__radius
        duration: control.__t.motionDurationSlow
    }
}
