// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Input.
//
//     TextField { placeholderText: "Basic usage" }
//     TextField { Ant.variant: Ant.Filled; Ant.size: Ant.Large }
//     TextField { Ant.status: Ant.Error }
//
// Ant.variant: Outlined (default), Filled, Borderless, Underlined.
// Ant.status: Error or Warning colors the border and the focus shadow.
// For prefix / suffix icons, addons, allowClear, showCount and passwords use
// the Input component, which is a TextField with those extras.
import QtQuick
import QtQuick.Controls.impl
import QtQuick.Templates as T
import Facet.Ant

T.TextField {
    id: control

    readonly property AntToken __t: Ant.token
    readonly property real __height: Ant.size === Ant.Small ? __t.controlHeightSM
                                   : Ant.size === Ant.Large ? __t.controlHeightLG : __t.controlHeight
    readonly property real __radius: Ant.variant === Ant.Underlined ? 0
                                   : Ant.size === Ant.Small ? __t.borderRadiusSM
                                   : Ant.size === Ant.Large ? __t.borderRadiusLG : __t.borderRadius
    // Text inset from the outer edge: antd's paddingInline (paddingSM - lineWidth,
    // controlPaddingHorizontalSM - lineWidth for small) plus the 1px border.
    readonly property real __paddingInline: Ant.size === Ant.Small ? __t.controlPaddingHorizontalSM
                                          : Ant.size === Ant.Large ? __t.controlPaddingHorizontal
                                          : __t.paddingSM

    readonly property InputColors __colors: InputColors {
        token: control.__t
        variant: control.Ant.variant
        status: control.Ant.status
        hovered: control.hovered
        focused: control.activeFocus
        enabled: control.enabled
    }

    implicitWidth: implicitBackgroundWidth + leftInset + rightInset
                   || Math.max(contentWidth, placeholder.implicitWidth) + leftPadding + rightPadding
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             contentHeight + topPadding + bottomPadding,
                             placeholder.implicitHeight + topPadding + bottomPadding)

    leftPadding: leftInset + __paddingInline
    rightPadding: rightInset + __paddingInline
    topPadding: 0
    bottomPadding: 0

    font.pixelSize: Ant.size === Ant.Large ? __t.fontSizeLG : __t.fontSize
    verticalAlignment: TextInput.AlignVCenter
    hoverEnabled: true

    color: __colors.text
    placeholderTextColor: __t.colorTextPlaceholder
    // antd leaves text selection to the browser; a light primary tint matches it.
    selectionColor: __t.colorPrimaryBorder
    selectedTextColor: __t.colorText
    passwordCharacter: "•"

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
        implicitHeight: control.__height
        colors: control.__colors
        radius: control.__radius
    }
}
