// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// TagInput: adding with Enter and paste, Backspace / arrows / Delete on tags.
import QtQuick
import QtQuick.Controls
import QtTest
import Facet.Blueprint

Item {
    id: root
    width: 600
    height: 400

    TagInput {
        id: tags
        x: 20
        y: 20
        width: 400
    }
    TextField {
        id: other
        x: 20
        y: 200
    }
    // Puts text on the clipboard for the paste tests.
    TextInput {
        id: clipboard
        x: 20
        y: 300
        width: 100
        height: 20
    }
    SignalSpy { id: addedSpy; target: tags; signalName: "added" }
    SignalSpy { id: removedSpy; target: tags; signalName: "removed" }
    SignalSpy { id: changedSpy; target: tags; signalName: "changed" }

    TestCase {
        name: "TagInput"
        when: windowShown

        function init() {
            tags.values = ["Alpha", "Beta"]
            tags.inputText = ""
            tags.activeIndex = -1
            tags.addOnBlur = false
            addedSpy.clear()
            removedSpy.clear()
            changedSpy.clear()
            tags.inputItem.forceActiveFocus()
            verify(tags.inputFocused)
        }

        function copyToClipboard(text) {
            clipboard.text = text
            clipboard.selectAll()
            clipboard.copy()
        }

        function test_enterAddsSplitValues() {
            tags.inputText = "Gamma, Delta ,"
            keyClick(Qt.Key_Return)
            compare(tags.values, ["Alpha", "Beta", "Gamma", "Delta"])
            compare(tags.inputText, "")
            compare(addedSpy.count, 1)
            compare(addedSpy.signalArguments[0][0], ["Gamma", "Delta"])
            compare(addedSpy.signalArguments[0][1], "default")
            compare(changedSpy.count, 1)
        }

        function test_enterWithoutTextAddsNothing() {
            keyClick(Qt.Key_Return)
            compare(tags.values, ["Alpha", "Beta"])
            compare(addedSpy.count, 0)
        }

        function test_separatorFalseKeepsTextWhole() {
            tags.separator = false
            tags.inputText = "One, two"
            keyClick(Qt.Key_Return)
            compare(tags.values, ["Alpha", "Beta", "One, two"])
            tags.separator = /[,\n\r]/
        }

        function test_backspaceSelectsThenRemoves() {
            keyClick(Qt.Key_Backspace)
            compare(tags.activeIndex, 1)
            compare(tags.values.length, 2)
            keyClick(Qt.Key_Backspace)
            compare(tags.values, ["Alpha"])
            compare(tags.activeIndex, 0)
            compare(removedSpy.count, 1)
            compare(removedSpy.signalArguments[0][0], "Beta")
            compare(removedSpy.signalArguments[0][1], 1)
        }

        function test_arrowsAndDelete() {
            keyClick(Qt.Key_Left)
            compare(tags.activeIndex, 1)
            keyClick(Qt.Key_Left)
            compare(tags.activeIndex, 0)
            keyClick(Qt.Key_Left)
            compare(tags.activeIndex, 0)
            keyClick(Qt.Key_Right)
            compare(tags.activeIndex, 1)
            keyClick(Qt.Key_Right)
            compare(tags.activeIndex, -1)
            keyClick(Qt.Key_Left)
            keyClick(Qt.Key_Delete)
            compare(tags.values, ["Alpha"])
            compare(tags.activeIndex, -1)
        }

        function test_typingClearsTheActiveTag() {
            keyClick(Qt.Key_Left)
            compare(tags.activeIndex, 1)
            keyClick(Qt.Key_X)
            compare(tags.activeIndex, -1)
            compare(tags.inputText, "x")
        }

        function test_pasteWithSeparatorsAddsTags() {
            copyToClipboard("One,Two\nThree")
            tags.inputItem.forceActiveFocus()
            tags.inputText = "typed"
            keySequence(StandardKey.Paste)
            compare(tags.values, ["Alpha", "Beta", "One", "Two", "Three"])
            compare(addedSpy.signalArguments[0][1], "paste")
            // Like Blueprint, adding the pasted tags clears the field.
            compare(tags.inputText, "")
        }

        function test_pasteWithoutSeparatorIsText() {
            copyToClipboard("plain")
            tags.inputItem.forceActiveFocus()
            keySequence(StandardKey.Paste)
            compare(tags.values, ["Alpha", "Beta"])
            compare(tags.inputText, "plain")
        }

        function test_removeAndClear() {
            tags.remove(0)
            compare(tags.values, ["Beta"])
            compare(removedSpy.signalArguments[0][0], "Alpha")
            tags.clear()
            compare(tags.values, [])
        }

        function test_addOnBlur() {
            tags.addOnBlur = true
            tags.inputText = "Zeta"
            other.forceActiveFocus()
            tryCompare(tags, "values", ["Alpha", "Beta", "Zeta"])
            compare(addedSpy.signalArguments[0][1], "blur")
        }

        function test_placeholderOnlyWithoutTags() {
            tags.placeholderText = "Add…"
            tags.values = []
            // The placeholder is the field's only child.
            verify(tags.inputItem.children.length > 0)
            verify(tags.inputItem.children[0].visible)
            tags.values = ["One"]
            verify(!tags.inputItem.children[0].visible)
        }
    }
}
