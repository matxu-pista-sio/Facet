// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The footer of antd's picker panels (date-picker/style/panel.js,
// genPickerPanelStyle): a lineWidth colorSplit line over the "Today" /
// "Now" link (colorLink, hover colorLinkHover, pressed colorLinkActive,
// textHeight - 2 * lineWidth high) and, when the value needs confirming,
// the small primary "OK" button at the end.
//
// The link and the button are drawn from `token` rather than from their own
// attached Ant: items created inside a popup's content can attach to the
// window's Ant before the popup is assembled, and would miss seeds set on
// the picker's ancestors.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

Item {
    id: root

    required property AntToken token
    property string linkText
    property bool linkEnabled: true
    property bool showOk
    property bool okEnabled: true
    property string okText: qsTr("OK")
    property bool mirrored

    signal linkClicked()
    signal okClicked()

    // With the button: controlHeightSM plus (textHeight - controlHeightSM) / 2
    // + lineWidth above and below it.
    readonly property real __rowHeight: showOk
        ? token.controlHeightSM + 2 * ((token.controlHeightLG - token.controlHeightSM) / 2 + token.lineWidth)
        : token.controlHeightLG - 2 * token.lineWidth

    implicitWidth: 2 * token.paddingSM + link.implicitWidth + (showOk ? token.paddingSM + ok.implicitWidth : 0)
    implicitHeight: token.lineWidth + __rowHeight

    Rectangle {
        width: parent.width
        height: root.token.lineWidth
        color: root.token.colorSplit
    }

    T.AbstractButton {
        id: link
        visible: root.linkText.length > 0
        text: root.linkText
        enabled: root.linkEnabled
        hoverEnabled: true
        focusPolicy: Qt.NoFocus
        padding: 0
        implicitWidth: implicitContentWidth
        implicitHeight: implicitContentHeight
        x: !root.showOk ? Math.round((root.width - width) / 2)
           : root.mirrored ? root.width - width - root.token.paddingSM : root.token.paddingSM
        y: root.token.lineWidth + Math.round((root.__rowHeight - height) / 2)
        onClicked: root.linkClicked()

        HoverHandler {
            cursorShape: link.enabled ? Qt.PointingHandCursor : Qt.ForbiddenCursor
        }

        contentItem: Text {
            text: link.text
            font.pixelSize: root.token.fontSize
            verticalAlignment: Text.AlignVCenter
            color: !link.enabled ? root.token.colorTextDisabled
                 : link.down ? root.token.colorLinkActive
                 : link.hovered ? root.token.colorLinkHover : root.token.colorLink

            Behavior on color {
                ColorAnimation { duration: root.token.motionDurationSlow }
            }
        }
    }

    // A small primary Button: controlHeightSM high, borderRadiusSM, 7px + border padding.
    T.Button {
        id: ok
        readonly property ButtonColors colors: ButtonColors {
            token: root.token
            type: Ant.Primary
            hovered: ok.hovered
            pressed: ok.down
            enabled: ok.enabled
        }

        visible: root.showOk
        text: root.okText
        enabled: root.okEnabled
        hoverEnabled: true
        focusPolicy: Qt.NoFocus
        implicitWidth: implicitContentWidth + leftPadding + rightPadding
        implicitHeight: root.token.controlHeightSM
        leftPadding: 8
        rightPadding: 8
        topPadding: 0
        bottomPadding: 0
        x: root.mirrored ? root.token.paddingSM : root.width - width - root.token.paddingSM
        y: root.token.lineWidth + Math.round((root.__rowHeight - height) / 2)
        onClicked: root.okClicked()

        contentItem: Text {
            text: ok.text
            font.pixelSize: root.token.fontSize
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            color: ok.colors.text
        }
        background: ButtonBackground {
            button: ok
            colors: ok.colors
            radius: root.token.borderRadiusSM
        }
    }
}
