// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Input.Search (with AutoComplete-style suggestions).
//
//     SearchField { placeholderText: "input search text" }
//     SearchField { Ant.type: Ant.Primary }          // antd enterButton
//     SearchField { suggestionModel: ["Apple", "Banana"] }
//
// The search button is joined to the input like antd's (Space.Compact): a
// default icon-only button, or a primary one with Ant.type: Ant.Primary.
// A clear icon appears inside the input while it has text.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.impl
import QtQuick.Templates as T
import Facet.Ant

T.SearchField {
    id: control

    readonly property AntToken __t: Ant.token
    readonly property real __height: Ant.size === Ant.Small ? __t.controlHeightSM
                                   : Ant.size === Ant.Large ? __t.controlHeightLG : __t.controlHeight
    readonly property real __radius: Ant.size === Ant.Small ? __t.borderRadiusSM
                                   : Ant.size === Ant.Large ? __t.borderRadiusLG : __t.borderRadius
    readonly property real __paddingInline: Ant.size === Ant.Small ? __t.controlPaddingHorizontalSM
                                          : Ant.size === Ant.Large ? __t.controlPaddingHorizontal
                                          : __t.paddingSM
    readonly property real __fontSize: Ant.size === Ant.Large ? __t.fontSizeLG : __t.fontSize
    // The search button is square: btn-height = controlHeight per size.
    readonly property real __buttonWidth: __height
    readonly property bool __hasText: text.length > 0
    readonly property bool __inputHovered: hovered && !searchIndicator.hovered
    readonly property bool __inputFocused: activeFocus || (contentItem ? contentItem.activeFocus : false)

    readonly property InputColors __colors: InputColors {
        token: control.__t
        variant: control.Ant.variant === Ant.Filled ? Ant.Filled : Ant.Outlined
        status: control.Ant.status
        hovered: control.__inputHovered
        focused: control.__inputFocused
        enabled: control.enabled
    }

    readonly property ButtonColors __buttonColors: ButtonColors {
        token: control.__t
        type: control.Ant.type === Ant.Primary ? Ant.Primary : Ant.Default
        danger: control.Ant.danger
        hovered: control.searchIndicator.hovered
        pressed: control.searchIndicator.pressed
        enabled: control.enabled
    }

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    leftPadding: (mirrored ? __buttonWidth : 0) + __paddingInline
                 + (mirrored && __hasText ? __t.fontSizeIcon + __t.paddingXXS : 0)
    rightPadding: (mirrored ? 0 : __buttonWidth) + __paddingInline
                  + (!mirrored && __hasText ? __t.fontSizeIcon + __t.paddingXXS : 0)
    topPadding: 0
    bottomPadding: 0

    font.pixelSize: __fontSize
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

    searchIndicator.indicator: Item {
        x: control.mirrored ? 0 : control.width - width
        width: control.__buttonWidth
        height: control.height

        // 0 2px 0 button shadow
        Rectangle {
            visible: control.__buttonColors.shadow.a > 0
            width: parent.width
            height: parent.height
            y: control.__t.controlOutlineWidth
            topRightRadius: control.mirrored ? 0 : control.__radius
            bottomRightRadius: control.mirrored ? 0 : control.__radius
            topLeftRadius: control.mirrored ? control.__radius : 0
            bottomLeftRadius: control.mirrored ? control.__radius : 0
            color: control.__buttonColors.shadow
        }
        Rectangle {
            anchors.fill: parent
            topRightRadius: control.mirrored ? 0 : control.__radius
            bottomRightRadius: control.mirrored ? 0 : control.__radius
            topLeftRadius: control.mirrored ? control.__radius : 0
            bottomLeftRadius: control.mirrored ? control.__radius : 0
            color: control.__buttonColors.background
            border.width: control.__t.lineWidth
            border.color: control.__buttonColors.border

            Behavior on color {
                ColorAnimation { duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseInOut }
            }
            Behavior on border.color {
                ColorAnimation { duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseInOut }
            }
        }
        // In antd's compact group the hovered / focused input draws its border
        // over the button's shared edge.
        Rectangle {
            visible: (control.__inputHovered || control.__inputFocused) && !control.searchIndicator.hovered
                     && control.__colors.border.a > 0
            x: control.mirrored ? parent.width - width : 0
            width: control.__t.lineWidth
            height: parent.height
            color: control.__colors.border
        }
        Icon {
            anchors.centerIn: parent
            name: "SearchOutlined"
            size: control.__fontSize
            color: control.__buttonColors.text
        }
    }

    clearIndicator.indicator: Item {
        x: control.mirrored ? control.__buttonWidth + control.__paddingInline
                            : control.width - control.__buttonWidth - control.__paddingInline - width
        width: control.__t.fontSizeIcon
        height: control.height
        visible: control.__hasText && control.enabled

        Icon {
            anchors.centerIn: parent
            name: "CloseCircleFilled"
            size: control.__t.fontSizeIcon
            color: control.clearIndicator.pressed ? control.__t.colorText
                 : control.clearIndicator.hovered ? control.__t.colorIcon : control.__t.colorTextQuaternary

            Behavior on color {
                ColorAnimation { duration: control.__t.motionDurationSlow }
            }
        }
    }

    contentItem: T.TextField {
        implicitHeight: contentHeight
        padding: 0

        text: control.text
        placeholderText: control.placeholderText
        selectByMouse: control.selectTextByMouse

        font: control.font
        color: control.__colors.text
        selectionColor: control.__t.colorPrimaryBorder
        selectedTextColor: control.__t.colorText
        verticalAlignment: TextInput.AlignVCenter

        PlaceholderText {
            x: parent.leftPadding
            y: parent.topPadding
            width: parent.width - parent.leftPadding - parent.rightPadding
            height: parent.height - parent.topPadding - parent.bottomPadding

            text: control.placeholderText
            font: parent.font
            color: control.__t.colorTextPlaceholder
            visible: !parent.length && !parent.preeditText && (!parent.activeFocus || parent.horizontalAlignment !== Qt.AlignHCenter)
            verticalAlignment: parent.verticalAlignment
            elide: Text.ElideRight
            renderType: parent.renderType
        }

        ContextMenu.menu: InputContextMenu {
            editor: parent
        }
    }

    background: Item {
        implicitWidth: 200
        implicitHeight: control.__height

        InputBackground {
            x: control.mirrored ? control.__buttonWidth - control.__t.lineWidth : 0
            width: control.width - control.__buttonWidth + control.__t.lineWidth
            height: parent.height
            colors: control.__colors
            radius: control.__radius
            topRightRadius: control.mirrored ? control.__radius : 0
            bottomRightRadius: control.mirrored ? control.__radius : 0
            topLeftRadius: control.mirrored ? 0 : control.__radius
            bottomLeftRadius: control.mirrored ? 0 : control.__radius
        }
    }

    popup: InputDropdown {
        token: control.__t
        y: control.height + control.__t.paddingXXS
        width: control.width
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
