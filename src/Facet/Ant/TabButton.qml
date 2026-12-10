// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// antd Tab (tabs/style): line tabs have no horizontal padding and 12px
// vertical padding (8 small, 16 large); text is colorText, colorPrimaryHover
// on hover, colorPrimaryActive while pressed and colorPrimary when selected.
// In a `card: true` TabBar the tab is a box (cardBg, 1px colorBorderSecondary,
// borderRadiusLG top corners) and the selected one turns colorBgContainer and
// opens into the content below. Icons sit marginSM (12px) before the text.
// Tabs keep their natural width (TabBar would otherwise stretch them).
//
// `closable` (true by default in an editable TabBar) adds antd's close
// button (editable-card tabs): CloseOutlined at fontSizeSM in colorIcon,
// colorIconHover on hover, paddingXS after the label; it and the Delete /
// Backspace keys emit closeRequested(). See TabBar.
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.TabButton {
    id: control

    // Show antd's close button (editable-card tabs).
    property bool closable: __bar !== null && __bar.editable

    // The close button was clicked, or Delete / Backspace pressed.
    signal closeRequested()

    readonly property AntToken __t: Ant.token
    readonly property TabBar __bar: T.TabBar.tabBar as TabBar
    readonly property bool __card: __bar !== null && (__bar.card || __bar.editable)
    // The close button: fontSizeSM icon, padding 1 paddingXS - 2 (24px wide),
    // paddingXS after the label and -marginXXS into the tab padding.
    readonly property real __closeWidth: __t.fontSizeSM + 2 * (__t.paddingXS - 2)
    readonly property real __closeSpace: closable ? __t.paddingXS + __closeWidth - __t.marginXXS : 0
    readonly property bool __large: Ant.size === Ant.Large
    readonly property bool __small: Ant.size === Ant.Small
    readonly property color __color: !enabled ? __t.colorTextDisabled
        : down ? __t.colorPrimaryActive
        : checked ? __t.colorPrimary
        : hovered ? __t.colorPrimaryHover : __t.colorText

    // An explicit width tells TabBar not to stretch the tab.
    width: implicitWidth

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    // Line: horizontalItemPadding 12 0 (SM 8 0, LG 16 0).
    // Card: cardPadding 8 16 (SM 4 8, LG 11 16) inside a 1px border.
    topPadding: __card ? (__small ? 4 : __large ? 11 : 8) + __t.lineWidth
                       : (__small ? 8 : __large ? 16 : 12)
    bottomPadding: topPadding
    leftPadding: __card ? (__small ? 8 : 16) + __t.lineWidth : 0
    rightPadding: leftPadding
    spacing: __t.marginSM

    font.pixelSize: __large ? __t.fontSizeLG : __t.fontSize
    icon.width: font.pixelSize
    icon.height: font.pixelSize
    icon.color: __color

    Keys.onDeletePressed: event => {
        if (closable)
            closeRequested()
        else
            event.accepted = false
    }
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Backspace && closable) {
            closeRequested()
            event.accepted = true
        }
    }

    contentItem: Item {
        implicitWidth: label.implicitWidth + control.__closeSpace
        // antd tab text uses lineHeight (lineHeightLG for large tabs).
        implicitHeight: Math.round(control.font.pixelSize * (control.__large ? control.__t.lineHeightLG : control.__t.lineHeight))

        ButtonContent {
            id: label
            x: control.mirrored ? parent.width - width : 0
            width: Math.max(0, parent.width - control.__closeSpace)
            height: parent.height
            text: control.text
            font: control.font
            color: control.__color
            iconName: control.icon.name
            iconSource: control.icon.source
            iconSize: control.icon.width
            display: control.display
            spacing: control.spacing
            mirrored: control.mirrored

            Behavior on color {
                ColorAnimation { duration: control.__t.motionDurationSlow }
            }

            // antd puts the focus-visible outline around the tab's text button.
            FocusOutline {
                visible: control.visualFocus && !control.__card
                targetRadius: 0
                lineWidth: control.__t.lineWidthFocus
                border.color: control.__t.colorPrimaryBorder
            }
        }

        // antd's tab-remove button.
        T.AbstractButton {
            id: closeButton
            objectName: "tabCloseButton"
            visible: control.closable
            // paddingXS after the label; the last marginXXS reaches into the padding.
            x: control.mirrored ? -control.__t.marginXXS
                                : parent.width - control.__closeSpace + control.__t.paddingXS
            y: Math.round((parent.height - height) / 2)
            width: control.__closeWidth
            height: control.__t.fontSizeSM + 2
            padding: 0
            hoverEnabled: true
            focusPolicy: Qt.TabFocus
            Accessible.name: qsTr("Close")

            onClicked: control.closeRequested()

            contentItem: Item {
                Icon {
                    anchors.centerIn: parent
                    name: "CloseOutlined"
                    size: control.__t.fontSizeSM
                    color: !control.enabled ? control.__t.colorTextDisabled
                         : closeButton.hovered || closeButton.down ? control.__t.colorIconHover
                         : control.__t.colorIcon
                    Behavior on color {
                        ColorAnimation { duration: control.__t.motionDurationSlow }
                    }
                }
            }
            background: Item {
                FocusOutline {
                    visible: closeButton.visualFocus
                    targetRadius: 0
                    lineWidth: control.__t.lineWidthFocus
                    border.color: control.__t.colorPrimaryBorder
                }
            }
        }
    }

    background: Item {
        Rectangle {
            visible: control.__card
            anchors.fill: parent
            // Selected card tabs extend over the nav baseline (borderBottomColor = colorBgContainer).
            anchors.bottomMargin: control.checked ? -control.__t.lineWidth : 0
            topLeftRadius: control.__small ? control.__t.borderRadius : control.__t.borderRadiusLG
            topRightRadius: topLeftRadius
            color: control.checked ? control.__t.colorBgContainer : control.__t.colorFillAlter
            border.width: control.__t.lineWidth
            border.color: control.__t.colorBorderSecondary

            Behavior on color {
                ColorAnimation { duration: control.__t.motionDurationSlow; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseInOut }
            }

            // Hide the bottom border of the selected tab so it opens into the content.
            Rectangle {
                visible: control.checked
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.leftMargin: control.__t.lineWidth
                anchors.rightMargin: control.__t.lineWidth
                height: control.__t.lineWidth * 2
                color: control.__t.colorBgContainer
            }

            // genFocusOutline(token, -3): inside the card tab.
            FocusOutline {
                visible: control.visualFocus
                offset: -3
                targetRadius: 0
                lineWidth: control.__t.lineWidthFocus
                border.color: control.__t.colorPrimaryBorder
            }
        }
    }
}
