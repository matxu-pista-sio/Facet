// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint FormGroup: a label, a field and helper text.
//
//     FormGroup {
//         label: "Email"
//         labelInfo: "(required)"
//         helperText: "We never share it."
//         TextField { Layout.fillWidth: true; placeholderText: "you@example.com" }
//     }
//     FormGroup { label: "Name"; inline: true; TextField { } }
//     FormGroup { label: "Port"; helperText: "Must be a number"; Blueprint.intent: Blueprint.Danger; TextField { } }
//
// `disabled` greys the label and helper text and disables the content.
// Spec section 32.
import QtQuick
import QtQuick.Layouts
import Facet.Blueprint

Item {
    id: root

    property string label
    // Muted text after the label, e.g. "(required)".
    property string labelInfo
    property string helperText
    // Label to the left of the field instead of above it.
    property bool inline
    property bool disabled
    // The field(s). They are laid out in a ColumnLayout.
    default property alias content: field.data

    readonly property ThemeTokens __t: Tokens.of(Blueprint.dark)
    readonly property int __intent: Blueprint.intent

    implicitWidth: grid.implicitWidth
    implicitHeight: grid.implicitHeight

    GridLayout {
        id: grid
        anchors.fill: parent
        columns: root.inline ? 2 : 1
        columnSpacing: 12
        rowSpacing: 4

        Row {
            visible: root.label.length > 0
            Layout.alignment: root.inline ? Qt.AlignTop : Qt.AlignLeft
            Layout.topMargin: root.inline ? 6 : 0
            spacing: 4
            Text {
                text: root.label
                font.pixelSize: Tokens.fontSize
                color: root.disabled ? root.__t.textDisabled : root.__t.text
            }
            Text {
                visible: root.labelInfo.length > 0
                text: root.labelInfo
                font.pixelSize: Tokens.fontSize
                color: root.disabled ? root.__t.textDisabled : root.__t.textMuted
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4
            ColumnLayout {
                id: field
                Layout.fillWidth: true
                enabled: !root.disabled
                spacing: 4
            }
            Text {
                visible: root.helperText.length > 0
                Layout.fillWidth: true
                text: root.helperText
                wrapMode: Text.Wrap
                font.pixelSize: Tokens.fontSizeSmall
                color: root.disabled ? root.__t.textDisabled
                     : root.__intent !== Blueprint.NoIntent ? Tokens.intentTextColor(root.__intent, root.Blueprint.dark)
                     : root.__t.textMuted
            }
        }
    }
}
