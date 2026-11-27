// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint TextArea: a multi-line input in a monospace font (as in Blueprint 6).
//
//     TextArea { placeholderText: "Notes"; wrapMode: TextEdit.Wrap }
//
// Put it in a ScrollView to scroll long text.
import QtQuick
import QtQuick.Controls.impl
import QtQuick.Templates as T
import Facet.Blueprint

T.TextArea {
    id: control

    readonly property ThemeTokens __t: Tokens.of(Blueprint.dark)

    implicitWidth: Math.max(contentWidth + leftPadding + rightPadding,
                            implicitBackgroundWidth + leftInset + rightInset,
                            placeholder.implicitWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(contentHeight + topPadding + bottomPadding,
                             implicitBackgroundHeight + topInset + bottomInset,
                             placeholder.implicitHeight + topPadding + bottomPadding)

    padding: 8

    font.family: "monospace"
    font.pixelSize: Blueprint.size === Blueprint.Small ? Tokens.fontSizeSmall
                  : Blueprint.size === Blueprint.Large ? Tokens.fontSizeLarge : Tokens.fontSize
    color: enabled ? __t.text : __t.textDisabled
    selectionColor: Qt.rgba(125 / 255, 188 / 255, 1, 0.6)
    selectedTextColor: color
    placeholderTextColor: __t.textDisabled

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
        implicitHeight: 52
        dark: control.Blueprint.dark
        intent: control.Blueprint.intent
        focused: control.activeFocus
        readOnly: control.readOnly
        enabled: control.enabled
    }
}
