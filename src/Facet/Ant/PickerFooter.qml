// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The footer of antd's picker panels (date-picker/style/panel.js,
// genPickerPanelStyle): a lineWidth colorSplit line over the "Today" /
// "Now" link (colorLink, textHeight - 2 * lineWidth high) and, when the
// value needs confirming, the small primary "OK" button at the end.
pragma ComponentBehavior: Bound
import QtQuick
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

    Link {
        id: link
        visible: root.linkText.length > 0
        text: root.linkText
        enabled: root.linkEnabled
        focusPolicy: Qt.NoFocus
        x: !root.showOk ? Math.round((root.width - width) / 2)
           : root.mirrored ? root.width - width - root.token.paddingSM : root.token.paddingSM
        y: root.token.lineWidth + Math.round((root.__rowHeight - height) / 2)
        onClicked: root.linkClicked()
    }

    Button {
        id: ok
        visible: root.showOk
        text: root.okText
        enabled: root.okEnabled
        focusPolicy: Qt.NoFocus
        Ant.type: Ant.Primary
        Ant.size: Ant.Small
        x: root.mirrored ? root.token.paddingSM : root.width - width - root.token.paddingSM
        y: root.token.lineWidth + Math.round((root.__rowHeight - height) / 2)
        onClicked: root.okClicked()
    }
}
