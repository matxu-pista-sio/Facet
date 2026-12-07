// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Select (single mode).
//
//     ComboBox { model: ["Jack", "Lucy", "Yiminghe"] }
//     ComboBox { model: people; textRole: "name"; Ant.variant: Ant.Filled }
//     ComboBox { editable: true }          // antd showSearch
//     ComboBox {                           // antd placeholder
//         currentIndex: -1
//         displayText: currentIndex === -1 ? "Select a person" : currentText
//     }
//
// Ant.variant, Ant.status and Ant.size work as on TextField. The dropdown
// is antd's: options 32px high, the selected one bold on colorPrimaryBg,
// opening with the slide-up motion 4px below the select.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.impl
import QtQuick.Templates as T
import Facet.Ant

T.ComboBox {
    id: control

    readonly property AntToken __t: Ant.token
    readonly property real __height: Ant.size === Ant.Small ? __t.controlHeightSM
                                   : Ant.size === Ant.Large ? __t.controlHeightLG : __t.controlHeight
    readonly property real __radius: Ant.variant === Ant.Underlined ? 0
                                   : Ant.size === Ant.Small ? __t.borderRadiusSM
                                   : Ant.size === Ant.Large ? __t.borderRadiusLG : __t.borderRadius
    // Select padding-horizontal (paddingSM - lineWidth, paddingXS - lineWidth
    // for small) plus the 1px border.
    readonly property real __paddingInline: Ant.size === Ant.Small ? __t.paddingXS : __t.paddingSM
    // showArrowPaddingInlineEnd = ceil(fontSize * 1.25); the arrow is fontSizeIcon wide.
    readonly property real __arrowGap: Math.max(Math.ceil(__t.fontSize * 1.25) - __t.fontSizeIcon, 0)
    readonly property bool __open: popup.visible

    readonly property InputColors __colors: InputColors {
        token: control.__t
        variant: control.Ant.variant
        status: control.Ant.status
        hovered: control.hovered
        focused: control.activeFocus || control.__open
        enabled: control.enabled
    }

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding,
                             implicitIndicatorHeight + topPadding + bottomPadding)

    leftPadding: __paddingInline + (mirrored ? __t.fontSizeIcon + __arrowGap : 0)
    rightPadding: __paddingInline + (mirrored ? 0 : __t.fontSizeIcon + __arrowGap)
    topPadding: 0
    bottomPadding: 0

    font.pixelSize: Ant.size === Ant.Large ? __t.fontSizeLG : __t.fontSize
    hoverEnabled: true

    delegate: InputOption {
        required property var model
        required property int index

        width: ListView.view.width
        token: control.__t
        text: model[control.textRole]
        selected: control.currentIndex === index
        highlighted: control.highlightedIndex === index
        hoverEnabled: control.hoverEnabled
    }

    indicator: Icon {
        x: control.mirrored ? control.__paddingInline : control.width - width - control.__paddingInline
        y: (control.height - height) / 2
        // antd swaps the arrow for a search icon while searching.
        name: control.editable && control.__open ? "SearchOutlined" : "DownOutlined"
        size: control.__t.fontSizeIcon
        color: control.enabled ? control.__t.colorTextQuaternary : control.__t.colorTextDisabled
    }

    contentItem: T.TextField {
        implicitHeight: contentHeight
        padding: 0

        text: control.editable ? control.editText : control.displayText

        enabled: control.editable
        autoScroll: control.editable
        readOnly: control.down
        inputMethodHints: control.inputMethodHints
        validator: control.validator
        selectByMouse: control.selectTextByMouse

        font: control.font
        // With nothing selected, displayText is a hint: draw it as a placeholder.
        color: control.currentIndex === -1 && !control.editable && control.enabled
               ? control.__t.colorTextPlaceholder : control.__colors.text
        selectionColor: control.__t.colorPrimaryBorder
        selectedTextColor: control.__t.colorText
        verticalAlignment: Text.AlignVCenter
        // antd dims the selected value while the dropdown is open.
        opacity: control.__open && !control.editable ? 0.25 : 1

        Behavior on opacity {
            NumberAnimation { duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseInOut }
        }

        ContextMenu.menu: InputContextMenu {
            editor: parent
        }
    }

    background: InputBackground {
        implicitWidth: 120
        implicitHeight: control.__height
        colors: control.__colors
        radius: control.__radius
        duration: control.__t.motionDurationSlow
    }

    popup: InputDropdown {
        token: control.__t
        y: control.height + control.__t.paddingXXS
        width: control.width
        // antd listHeight: 256px of options.
        height: Math.min(contentItem.implicitHeight, 256) + topPadding + bottomPadding

        contentItem: ListView {
            clip: true
            implicitHeight: contentHeight
            model: control.delegateModel
            currentIndex: control.highlightedIndex
            highlightMoveDuration: 0
            boundsBehavior: Flickable.StopAtBounds

            T.ScrollBar.vertical: ScrollBar { }
        }
    }
}
