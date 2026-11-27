// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint text input (an InputGroup without elements).
//
//     TextField { placeholderText: "Search…" }
//     TextField { text: "Invalid"; Blueprint.intent: Blueprint.Danger }
//     TextField { Blueprint.size: Blueprint.Large }
//
// For a left icon or a right button use InputGroup.
import QtQuick
import QtQuick.Controls.impl
import QtQuick.Templates as T
import Facet.Blueprint

T.TextField {
    id: control

    readonly property ThemeTokens __t: Tokens.of(Blueprint.dark)
    readonly property int __height: Tokens.controlHeight(Blueprint.size)
    // Corner radius of the box; InputGroup.round makes it a pill.
    property real __radius: Tokens.radius

    implicitWidth: implicitBackgroundWidth + leftInset + rightInset
                   || Math.max(contentWidth, placeholder.implicitWidth) + leftPadding + rightPadding
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             contentHeight + topPadding + bottomPadding,
                             placeholder.implicitHeight + topPadding + bottomPadding)

    leftPadding: 8
    rightPadding: 8
    topPadding: 0
    bottomPadding: 0

    font.pixelSize: Blueprint.size === Blueprint.Small ? Tokens.fontSizeSmall
                  : Blueprint.size === Blueprint.Large ? Tokens.fontSizeLarge : Tokens.fontSize
    color: enabled ? __t.text : __t.textDisabled
    selectionColor: Qt.rgba(125 / 255, 188 / 255, 1, 0.6)
    selectedTextColor: color
    placeholderTextColor: __t.textDisabled
    verticalAlignment: TextInput.AlignVCenter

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
        implicitWidth: 180
        implicitHeight: control.__height
        dark: control.Blueprint.dark
        intent: control.Blueprint.intent
        focused: control.activeFocus
        readOnly: control.readOnly
        enabled: control.enabled
        radius: control.__radius
    }
}
