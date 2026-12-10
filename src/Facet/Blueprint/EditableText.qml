// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint EditableText: text that turns into an input when it is clicked or
// gets keyboard focus (spec section 40).
//
//     EditableText { text: "Untitled"; placeholderText: "Edit title..."; onConfirmed: value => rename(value) }
//     EditableText { text: "Heading"; font.pixelSize: 36; font.weight: Font.DemiBold }
//     EditableText { multiline: true; minLines: 3; maxLines: 12; Layout.fillWidth: true }
//     EditableText { text: "Invalid"; Blueprint.intent: Blueprint.Danger }
//
// Hovering shows a faint 1px ring 2px around the text; editing shows the input
// background and focus ring. A single line is confirmed with Enter. In a
// multiline one Enter adds a line and Ctrl+Enter (Cmd+Enter on macOS)
// confirms; confirmOnEnterKey swaps the two. Escape cancels and restores the
// text from before editing; losing focus confirms. `text` changes only when an
// edit is confirmed, edited() reports every change while editing.
// As in Blueprint, a disabled EditableText keeps its color; it only stops
// reacting to the pointer and keyboard.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.Control {
    id: control

    // The confirmed value.
    property string text
    property string placeholderText
    property bool multiline
    // Height limits of a multiline EditableText, in lines (maxLines 0: no limit).
    property int minLines: 1
    property int maxLines: 0
    // Maximum number of characters (-1: no limit).
    property int maxLength: -1
    property real minWidth: 80
    // Select the whole text when editing starts (otherwise the cursor goes to the end).
    property bool selectAllOnFocus
    // Multiline only: Enter confirms and Ctrl/Shift+Enter adds a line.
    property bool confirmOnEnterKey
    // True while the input is shown. Set it to start or stop editing.
    property bool editing
    // The text in the input while editing.
    readonly property string editText: multiline ? areaEditor.text : lineEditor.text

    signal confirmed(string text)
    signal cancelled(string text)
    signal edited(string text)

    function edit() {
        if (enabled)
            editing = true
    }
    function confirm() {
        __finish(true)
    }
    function cancel() {
        __finish(false)
    }

    readonly property bool __dark: Blueprint.dark
    readonly property ThemeTokens __t: Tokens.of(__dark)
    readonly property int __intent: Blueprint.intent
    readonly property bool __hasIntent: __intent !== Blueprint.NoIntent
    // Light themes use intent 3, dark themes intent 5 (spec section 40).
    readonly property color __intentColor: __dark ? Tokens.intentTextColor(__intent, true) : Tokens.intentColor(__intent)
    readonly property color __textColor: __hasIntent ? __intentColor : __t.text
    readonly property color __placeholderColor: __hasIntent ? __intentColor : __t.textMuted
    readonly property real __lineHeight: Math.ceil(metrics.height)
    property bool __finishing

    function __finish(accept: bool) {
        if (!editing || __finishing)
            return
        __finishing = true
        const value = multiline ? areaEditor.text : lineEditor.text
        if (accept)
            text = value
        editing = false
        __finishing = false
        if (accept)
            confirmed(value)
        else
            cancelled(text)
    }

    onEditingChanged: {
        if (!editing)
            return
        if (multiline) {
            areaEditor.text = text
            areaEditor.forceActiveFocus()
            if (selectAllOnFocus)
                areaEditor.selectAll()
            else
                areaEditor.cursorPosition = areaEditor.length
        } else {
            lineEditor.text = text
            lineEditor.forceActiveFocus()
            if (selectAllOnFocus)
                lineEditor.selectAll()
            else
                lineEditor.cursorPosition = lineEditor.length
        }
    }
    onActiveFocusChanged: {
        if (activeFocus && !editing && !__finishing)
            edit()
    }

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    padding: 0
    hoverEnabled: enabled
    focusPolicy: enabled ? Qt.StrongFocus : Qt.NoFocus

    Accessible.role: Accessible.EditableText
    Accessible.name: text.length > 0 ? text : placeholderText

    FontMetrics {
        id: metrics
        font: control.font
    }

    TapHandler {
        enabled: control.enabled && !control.editing
        onTapped: control.edit()
    }
    HoverHandler {
        enabled: control.enabled
        cursorShape: Qt.IBeamCursor
    }

    contentItem: Item {
        // The text box has 2px of padding on the end side, like Blueprint's.
        readonly property real singleLineWidth: (control.editing ? lineEditor.contentWidth + lineEditor.cursorRectangle.width
                                                                 : display.implicitWidth) + 2
        readonly property real contentLines: control.editing && control.multiline ? areaEditor.lineCount
                                                                                  : display.lineCount

        implicitWidth: control.multiline ? Math.max(control.minWidth, 200)
                                         : Math.max(control.minWidth, singleLineWidth)
        implicitHeight: {
            if (!control.multiline)
                return control.__lineHeight
            const lines = Math.max(control.minLines, contentLines)
            return (control.maxLines > 0 ? Math.min(lines, control.maxLines) : lines) * control.__lineHeight
        }

        Text {
            id: display
            visible: !control.editing
            width: parent.width - 2
            height: parent.height
            text: control.text.length > 0 ? control.text : control.placeholderText
            font: control.font
            color: control.text.length > 0 ? control.__textColor : control.__placeholderColor
            elide: control.multiline ? Text.ElideNone : Text.ElideRight
            wrapMode: control.multiline ? Text.Wrap : Text.NoWrap
            maximumLineCount: control.multiline && control.maxLines > 0 ? control.maxLines : 2147483647
            lineHeightMode: Text.FixedHeight
            lineHeight: control.__lineHeight
            verticalAlignment: Text.AlignTop
            clip: true
        }

        TextInput {
            id: lineEditor
            visible: control.editing && !control.multiline
            width: parent.width
            height: parent.height
            font: control.font
            color: control.__textColor
            selectionColor: Qt.rgba(125 / 255, 188 / 255, 1, 0.6)
            selectedTextColor: color
            verticalAlignment: TextInput.AlignVCenter
            maximumLength: control.maxLength >= 0 ? control.maxLength : 32767
            selectByMouse: true
            clip: true
            onTextEdited: control.edited(text)
            onActiveFocusChanged: {
                if (!activeFocus && control.editing && !control.multiline)
                    control.confirm()
            }
            Keys.onReturnPressed: control.confirm()
            Keys.onEnterPressed: control.confirm()
            Keys.onEscapePressed: control.cancel()
        }

        Flickable {
            id: areaFlick
            visible: control.editing && control.multiline
            width: parent.width
            height: parent.height
            clip: true
            contentWidth: width
            contentHeight: areaEditor.contentHeight
            boundsBehavior: Flickable.StopAtBounds
            interactive: contentHeight > height

            function ensureVisible(r: rect) {
                if (contentY >= r.y)
                    contentY = r.y
                else if (contentY + height <= r.y + r.height)
                    contentY = r.y + r.height - height
            }

            TextEdit {
                id: areaEditor
                width: areaFlick.width - 2
                font: control.font
                color: control.__textColor
                selectionColor: Qt.rgba(125 / 255, 188 / 255, 1, 0.6)
                selectedTextColor: color
                wrapMode: TextEdit.Wrap
                selectByMouse: true
                onCursorRectangleChanged: areaFlick.ensureVisible(cursorRectangle)
                onTextChanged: {
                    if (control.maxLength >= 0 && length > control.maxLength)
                        remove(control.maxLength, length)
                    else if (activeFocus && control.editing)
                        control.edited(text)
                }
                onActiveFocusChanged: {
                    if (!activeFocus && control.editing && control.multiline)
                        control.confirm()
                }
                Keys.onEscapePressed: control.cancel()
                Keys.onPressed: event => {
                    if (event.key !== Qt.Key_Return && event.key !== Qt.Key_Enter)
                        return
                    const modified = (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) !== 0
                    const shifted = (event.modifiers & Qt.ShiftModifier) !== 0
                    if (control.confirmOnEnterKey) {
                        if (modified || shifted) {
                            insert(cursorPosition, "\n")
                        } else {
                            control.confirm()
                        }
                        event.accepted = true
                    } else if (modified) {
                        control.confirm()
                        event.accepted = true
                    }
                }
            }
        }
    }

    // Blueprint draws the box 2px outside the text (inset -2px).
    background: Item {
        id: box

        readonly property color focusColor: control.__hasIntent ? Tokens.alpha(control.__intentColor, 0.752)
                                                                : control.__t.focus
        readonly property color hoverColor: control.__hasIntent ? Tokens.alpha(control.__intentColor, 0.4)
                                                                : control.__dark ? Qt.rgba(1, 1, 1, 0.2)
                                                                                 : Tokens.alpha(Colors.black, 0.15)

        Item {
            anchors.fill: parent
            anchors.margins: -2

            // Outer half of the editing focus ring.
            Rectangle {
                anchors.fill: parent
                anchors.margins: -1
                radius: Tokens.radius + 1
                color: "transparent"
                border.width: 1
                border.color: box.focusColor
                opacity: control.editing ? 1 : 0
                Behavior on opacity {
                    NumberAnimation { duration: Tokens.transitionDuration; easing.type: Easing.Bezier; easing.bezierCurve: Tokens.easeCurve }
                }
            }
            // Fill while editing.
            Rectangle {
                anchors.fill: parent
                radius: Tokens.radius
                color: control.__t.inputBackground
                opacity: control.editing ? 1 : 0
                Behavior on opacity {
                    NumberAnimation { duration: Tokens.transitionDuration; easing.type: Easing.Bezier; easing.bezierCurve: Tokens.easeCurve }
                }
            }
            // Inner shade: inset 0 1px 1px #111418/20% (light, top) or
            // inset 0 -1px 1px #fff/30% (dark, bottom).
            Rectangle {
                visible: control.editing
                x: Tokens.radius / 2
                width: parent.width - Tokens.radius
                y: control.__dark ? parent.height - 2 : 1
                height: 1
                color: control.__dark ? Qt.rgba(1, 1, 1, 0.15) : Tokens.alpha(Colors.black, 0.1)
            }
            // The inner 1px ring: hover or editing.
            Rectangle {
                anchors.fill: parent
                radius: Tokens.radius
                color: "transparent"
                border.width: 1
                border.color: control.editing ? box.focusColor
                            : control.hovered && control.enabled ? box.hoverColor
                            : "transparent"
                Behavior on border.color {
                    ColorAnimation { duration: Tokens.transitionDuration; easing.type: Easing.Bezier; easing.bezierCurve: Tokens.easeCurve }
                }
            }
        }
    }
}
