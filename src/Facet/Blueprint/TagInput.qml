// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint TagInput: an input box that holds a list of tags and an inline
// text field for adding more (spec section 39).
//
//     TagInput { values: ["Alpha", "Beta"]; placeholderText: "Separate values with commas…" }
//     TagInput {
//         leftIcon: "user"
//         tagIntent: Blueprint.Primary; tagMinimal: true
//         rightElement: Button { icon.name: "cross"; onClicked: tags.clear() }
//         onChanged: values => console.log(values)
//     }
//     TagInput { Blueprint.size: Blueprint.Large; Blueprint.intent: Blueprint.Danger }
//
// Enter adds the typed text, split by `separator` (commas and line breaks;
// false keeps the text whole); pasting text that contains a separator adds
// every part. With the text cursor at the start, Backspace selects the last
// tag and removes it on the next press, Left/Right move between tags and
// Delete removes the selected tag. `tagProps` may be a function
// (value, index) => ({ intent, minimal, round, icon }) for per-tag looks.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Facet.Blueprint

T.Control {
    id: control

    // The tags, as a list of strings.
    property var values: []
    // Text typed in the inline field (Blueprint's inputValue).
    property alias inputText: input.text
    // Shown in the inline field while there are no tags.
    property string placeholderText
    // Blueprint icon name shown at the left edge.
    property string leftIcon
    // Item shown at the top-right corner, usually a minimal Button.
    property Item rightElement
    // Splits typed and pasted text into several tags: a RegExp or a string;
    // false adds the text as a single tag.
    property var separator: /[,\n\r]/
    // Add the pending text when the field loses focus.
    property bool addOnBlur
    // Split pasted text that contains a separator into tags.
    property bool addOnPaste: true
    // Stretch in a layout (Blueprint's `fill`).
    property bool fill
    // Look of the tags: Blueprint.intent, minimal and round, or a function
    // (value, index) => ({ intent, minimal, round, icon }) per tag.
    property int tagIntent: Blueprint.NoIntent
    property bool tagMinimal
    property bool tagRound
    property var tagProps: null
    // Tag selected with the keyboard (Backspace / arrows), -1 for none.
    property int activeIndex: -1
    readonly property bool inputFocused: input.activeFocus
    // The inline text field.
    readonly property alias inputItem: input

    // Emitted with the values added by Enter ("default"), paste ("paste")
    // or blur ("blur").
    signal added(var values, string method)
    signal removed(string value, int index)
    signal changed(var values)
    // Emitted before the field handles a key; set event.accepted to skip
    // TagInput's own handling (MultiSelect uses this for its list keys).
    signal inputKeyPressed(var event)

    // Used by MultiSelect: TagInput reports adds and removes but leaves
    // `values` and the typed text to its owner.
    property bool __controlled: false

    readonly property ThemeTokens __t: Tokens.of(Blueprint.dark)
    readonly property bool __large: Blueprint.size === Blueprint.Large
    readonly property int __minHeight: __large ? 40 : 30
    readonly property int __rowHeight: __large ? 30 : 20
    readonly property int __iconSize: __large ? Tokens.iconSizeLarge : Tokens.iconSize
    readonly property bool __hasIcon: leftIcon.length > 0 && BlueprintIcons.contains(leftIcon)
    // Tags start after the icon (3 + 16 + 7, large 6 + 20 + 10) or at 6.
    readonly property real __valuesX: __hasIcon ? (__large ? 42 : 32) : 6
    readonly property real __rightMargin: __large ? 5 : 3
    readonly property real __rightReserved: (rightElement && rightElement.visible
                                             ? rightElement.width + __rightMargin : 0)
                                            + (__large ? 10 : 4)

    function add(text: string) {
        __add(text, "default")
    }
    function remove(index: int) {
        if (index < 0 || index >= values.length)
            return
        const value = String(values[index])
        if (!__controlled) {
            const next = values.slice()
            next.splice(index, 1)
            values = next
            if (activeIndex >= values.length)
                activeIndex = -1
            changed(values)
        }
        removed(value, index)
    }
    function clear() {
        input.clear()
        activeIndex = -1
        if (!__controlled && values.length > 0) {
            values = []
            changed(values)
        }
    }

    function __split(text: string): var {
        const parts = __hasSeparator(text) ? text.split(separator) : [text]
        return parts.map(part => part.trim()).filter(part => part.length > 0)
    }
    function __hasSeparator(text: string): bool {
        if (separator === false || separator === null || separator === undefined || separator === "")
            return false
        return text.split(separator).length > 1
    }
    function __add(text: string, method: string) {
        const list = __split(text)
        if (list.length === 0)
            return
        if (!__controlled) {
            values = values.concat(list)
            input.clear()
            changed(values)
        }
        added(list, method)
    }
    function __isValidIndex(index: int): bool {
        return index >= 0 && index < values.length
    }
    // Blueprint's getNextActiveIndex: from no selection, going back selects
    // the last tag; otherwise step and clamp to [0, values.length].
    function __nextActiveIndex(direction: int): int {
        if (activeIndex < 0)
            return direction < 0 ? Math.max(0, values.length - 1) : -1
        const next = Math.max(0, Math.min(values.length, activeIndex + direction))
        return next >= values.length ? -1 : next
    }
    function __isInside(item: Item): bool {
        for (let it = item; it; it = it.parent) {
            if (it === control)
                return true
        }
        return false
    }

    Layout.fillWidth: fill
    implicitWidth: 300
    implicitHeight: Math.max(__minHeight, flow.implicitHeight + 8)

    font.pixelSize: __large ? Tokens.fontSizeLarge : Tokens.fontSize
    hoverEnabled: true

    Accessible.role: Accessible.EditableText
    Accessible.name: placeholderText

    // A click anywhere in the box focuses the field (tags keep their clicks).
    onActiveFocusChanged: {
        if (activeFocus)
            input.forceActiveFocus()
    }
    TapHandler {
        enabled: control.enabled
        onTapped: input.forceActiveFocus(Qt.MouseFocusReason)
    }
    HoverHandler {
        cursorShape: control.enabled ? Qt.IBeamCursor : Qt.ForbiddenCursor
    }

    Icon {
        visible: control.__hasIcon
        name: control.leftIcon
        size: control.__iconSize
        x: control.mirrored ? control.width - width - (control.__large ? 12 : 9) : (control.__large ? 12 : 9)
        y: control.__large ? 10 : 7
        color: control.enabled ? control.__t.textMuted : control.__t.textDisabled
    }

    Flow {
        id: flow

        readonly property bool singleRow: implicitHeight <= control.__rowHeight + 0.5

        x: control.mirrored ? control.__rightReserved : control.__valuesX
        y: singleRow ? Math.round((control.height - control.__rowHeight) / 2) : 4
        width: Math.max(0, control.width - control.__valuesX - control.__rightReserved)
        spacing: 4
        layoutDirection: control.mirrored ? Qt.RightToLeft : Qt.LeftToRight

        Repeater {
            id: repeater
            model: control.values

            delegate: Tag {
                id: tag

                required property var modelData
                required property int index

                readonly property var extra: {
                    const fn = control.tagProps
                    const props = typeof fn === "function" ? fn(String(modelData), index) : null
                    return props ? props : ({})
                }

                text: String(modelData)
                icon.name: extra.icon !== undefined ? extra.icon : ""
                round: extra.round !== undefined ? extra.round : control.tagRound
                removable: control.enabled
                Blueprint.intent: extra.intent !== undefined ? extra.intent : control.tagIntent
                Blueprint.variant: (extra.minimal !== undefined ? extra.minimal : control.tagMinimal)
                                   ? Blueprint.Minimal : Blueprint.Solid
                // Tags of a disabled TagInput keep their colors (they only
                // lose the remove button), like Blueprint.
                opacity: 1
                onRemoved: control.remove(index)

                // The keyboard-selected tag: a 2px focus-colored outline.
                Rectangle {
                    visible: control.activeIndex === tag.index
                    anchors.fill: parent
                    anchors.margins: -2
                    radius: tag.round ? height / 2 : Tokens.radius + 2
                    color: "transparent"
                    border.width: 2
                    border.color: control.__t.focus
                }
            }
        }

        TextInput {
            id: input

            readonly property bool first: control.values.length === 0 && !control.__hasIcon

            // Blueprint's ghost input: at least 80px, filling the rest of the
            // last tag's row, or a row of its own when less than 80px is left.
            width: {
                const last = repeater.count > 0 ? repeater.itemAt(repeater.count - 1) : null
                if (!last)
                    return Math.max(80, flow.width)
                const end = control.mirrored ? flow.width - last.x + flow.spacing
                                             : last.x + last.width + flow.spacing
                const rest = Math.floor(flow.width - end)
                return rest >= 80 ? rest : Math.max(80, flow.width)
            }
            height: control.__rowHeight
            leftPadding: first ? 4 : 0
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            enabled: control.enabled
            font: control.font
            color: control.enabled ? control.__t.text : control.__t.textDisabled
            selectionColor: Qt.rgba(125 / 255, 188 / 255, 1, 0.6)
            selectedTextColor: color
            selectByMouse: true
            horizontalAlignment: control.mirrored ? TextInput.AlignRight : TextInput.AlignLeft
            Accessible.role: Accessible.EditableText
            Accessible.name: control.placeholderText

            onTextEdited: control.activeIndex = -1

            onActiveFocusChanged: {
                if (activeFocus)
                    return
                // Blueprint only reacts when focus leaves the whole box.
                Qt.callLater(() => {
                    const win = control.Window.window
                    const focused = win ? win.activeFocusItem : null
                    if (focused && control.__isInside(focused))
                        return
                    control.activeIndex = -1
                    if (control.addOnBlur && input.text.length > 0)
                        control.__add(input.text, "blur")
                })
            }

            Keys.onPressed: event => {
                control.inputKeyPressed(event)
                if (event.accepted)
                    return
                if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter) && input.text.length > 0) {
                    control.__add(input.text, "default")
                    event.accepted = true
                    return
                }
                if (event.matches(StandardKey.Paste) && control.addOnPaste) {
                    // Paste, then look at what came in: text that contains a
                    // separator becomes tags instead (and, like Blueprint,
                    // clears the field).
                    const before = input.text
                    const start = input.selectionStart
                    const end = input.selectionEnd
                    input.paste()
                    const inserted = input.text.substr(start, input.text.length - (before.length - (end - start)))
                    if (control.__hasSeparator(inserted)) {
                        input.text = before
                        control.__add(inserted, "paste")
                    }
                    event.accepted = true
                    return
                }
                if (input.selectionEnd !== 0 || control.values.length === 0)
                    return
                if (event.key === Qt.Key_Left || event.key === Qt.Key_Right) {
                    const back = (event.key === Qt.Key_Left) !== control.mirrored
                    const next = control.__nextActiveIndex(back ? -1 : 1)
                    if (next !== control.activeIndex) {
                        control.activeIndex = next
                        event.accepted = true
                    }
                } else if (event.key === Qt.Key_Backspace) {
                    const previous = control.activeIndex
                    control.activeIndex = control.__nextActiveIndex(-1)
                    if (control.__isValidIndex(previous))
                        control.remove(previous)
                    event.accepted = true
                } else if (event.key === Qt.Key_Delete) {
                    if (control.__isValidIndex(control.activeIndex)) {
                        control.remove(control.activeIndex)
                        event.accepted = true
                    }
                }
            }

            Text {
                anchors.fill: parent
                leftPadding: parent.leftPadding
                visible: input.text.length === 0 && input.preeditText.length === 0 && control.values.length === 0
                text: control.placeholderText
                font: control.font
                color: control.enabled ? control.__t.textMuted : control.__t.textDisabled
                verticalAlignment: Text.AlignVCenter
                horizontalAlignment: control.mirrored ? Text.AlignRight : Text.AlignLeft
                elide: Text.ElideRight
            }
        }
    }

    // Holds rightElement; buttons in it are minimal and small (medium when large).
    Item {
        id: rightSlot
        Blueprint.variant: Blueprint.Minimal
        Blueprint.size: control.__large ? Blueprint.Medium : Blueprint.Small
        x: control.mirrored ? control.__rightMargin : control.width - width - control.__rightMargin
        y: control.__rightMargin
        width: control.rightElement ? control.rightElement.width : 0
        height: control.rightElement ? control.rightElement.height : 0
    }
    onRightElementChanged: {
        if (rightElement)
            rightElement.parent = rightSlot
    }

    // Spec section 5 input box, with TagInput's focus ring: 1px inside and
    // 1px outside, in the intent color when there is one.
    background: Item {
        id: box

        readonly property bool dark: control.Blueprint.dark
        readonly property int intent: control.Blueprint.intent
        readonly property bool hasIntent: intent !== Blueprint.NoIntent
        readonly property bool focused: input.activeFocus
        readonly property color focusColor: !hasIntent ? control.__t.focus
            : Tokens.alpha(dark ? Tokens.intentHoverColor(intent) : Tokens.intentColor(intent), 0.752)

        implicitHeight: control.__minHeight

        Rectangle {
            anchors.fill: parent
            anchors.margins: -1
            radius: Tokens.radius + 1
            color: "transparent"
            border.width: 1
            border.color: box.focusColor
            opacity: box.focused && control.enabled ? 1 : 0
            Behavior on opacity {
                NumberAnimation { duration: Tokens.transitionDuration; easing.type: Easing.Bezier; easing.bezierCurve: Tokens.easeCurve }
            }
        }
        Rectangle {
            anchors.fill: parent
            radius: Tokens.radius
            color: control.enabled ? control.__t.inputBackground : control.__t.inputDisabledBackground
        }
        // Inner shade: inset 0 1px 1px (light, top) or inset 0 -1px 1px (dark, bottom).
        Rectangle {
            visible: control.enabled
            x: Tokens.radius / 2
            width: parent.width - Tokens.radius
            y: box.dark ? parent.height - 2 : 1
            height: 1
            color: Tokens.alpha(control.__t.inputShade, box.focused && !box.dark ? 0.33 : 0.5)
        }
        Rectangle {
            anchors.fill: parent
            radius: Tokens.radius
            color: "transparent"
            border.width: 1
            border.color: !control.enabled ? "transparent"
                        : box.focused ? box.focusColor
                        : box.hasIntent ? Tokens.intentRingColor(box.intent, box.dark)
                        : control.__t.inputRing
            Behavior on border.color {
                ColorAnimation { duration: Tokens.transitionDuration; easing.type: Easing.Bezier; easing.bezierCurve: Tokens.easeCurve }
            }
        }
    }
}
