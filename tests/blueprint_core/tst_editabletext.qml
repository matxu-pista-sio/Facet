// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// EditableText: entering edit mode, confirming, cancelling, multiline keys.
import QtQuick
import QtQuick.Controls
import QtTest
import Facet.Blueprint

Item {
    id: root
    width: 600
    height: 400

    Component {
        id: singleComponent
        EditableText { x: 20; y: 20; text: "Title" }
    }
    Component {
        id: multiComponent
        EditableText { x: 20; y: 80; width: 300; multiline: true; minLines: 3; text: "Line" }
    }
    Button { id: other; x: 400; y: 300; text: "Other" }

    TestCase {
        name: "EditableText"
        when: windowShown

        function test_confirmWithEnter() {
            const et = createTemporaryObject(singleComponent, root)
            const confirmed = createTemporaryObject(spyComponent, root, { target: et, signalName: "confirmed" })
            const edited = createTemporaryObject(spyComponent, root, { target: et, signalName: "edited" })
            verify(!et.editing)
            mouseClick(et)
            tryCompare(et, "editing", true)
            keyClick(Qt.Key_End)
            keyClick(Qt.Key_S)
            compare(et.editText, "Titles")
            compare(et.text, "Title", "text only changes on confirm")
            verify(edited.count > 0)
            keyClick(Qt.Key_Return)
            compare(et.editing, false)
            compare(et.text, "Titles")
            compare(confirmed.count, 1)
            compare(confirmed.signalArguments[0][0], "Titles")
        }

        function test_cancelWithEscape() {
            const et = createTemporaryObject(singleComponent, root)
            const cancelled = createTemporaryObject(spyComponent, root, { target: et, signalName: "cancelled" })
            et.edit()
            verify(et.editing)
            keyClick(Qt.Key_End)
            keyClick(Qt.Key_X)
            keyClick(Qt.Key_Escape)
            compare(et.editing, false)
            compare(et.text, "Title")
            compare(cancelled.count, 1)
            compare(cancelled.signalArguments[0][0], "Title")
        }

        function test_focusLossConfirms() {
            const et = createTemporaryObject(singleComponent, root)
            const confirmed = createTemporaryObject(spyComponent, root, { target: et, signalName: "confirmed" })
            et.edit()
            keyClick(Qt.Key_End)
            keyClick(Qt.Key_2)
            other.forceActiveFocus()
            tryCompare(et, "editing", false)
            compare(et.text, "Title2")
            compare(confirmed.count, 1)
        }

        function test_selectAllOnFocus() {
            const et = createTemporaryObject(singleComponent, root, { selectAllOnFocus: true })
            et.edit()
            keyClick(Qt.Key_N)
            keyClick(Qt.Key_Return)
            compare(et.text, "n")
        }

        function test_tabStartsEditing() {
            const et = createTemporaryObject(singleComponent, root)
            et.forceActiveFocus(Qt.TabFocusReason)
            tryCompare(et, "editing", true)
        }

        function test_disabled() {
            const et = createTemporaryObject(singleComponent, root, { enabled: false })
            mouseClick(et)
            wait(50)
            verify(!et.editing)
            et.edit()
            verify(!et.editing)
        }

        function test_maxLength() {
            const et = createTemporaryObject(singleComponent, root, { text: "", maxLength: 3 })
            et.edit()
            keyClick(Qt.Key_A)
            keyClick(Qt.Key_B)
            keyClick(Qt.Key_C)
            keyClick(Qt.Key_D)
            keyClick(Qt.Key_Return)
            compare(et.text, "abc")
        }

        function test_multilineKeys() {
            const et = createTemporaryObject(multiComponent, root)
            const confirmed = createTemporaryObject(spyComponent, root, { target: et, signalName: "confirmed" })
            et.edit()
            keyClick(Qt.Key_End)
            keyClick(Qt.Key_Return)
            verify(et.editing, "Enter adds a line")
            keyClick(Qt.Key_B)
            compare(et.editText, "Line\nb")
            keyClick(Qt.Key_Return, Qt.ControlModifier)
            verify(!et.editing)
            compare(et.text, "Line\nb")
            compare(confirmed.count, 1)
        }

        function test_multilineConfirmOnEnter() {
            const et = createTemporaryObject(multiComponent, root, { confirmOnEnterKey: true })
            et.edit()
            keyClick(Qt.Key_End)
            keyClick(Qt.Key_Return, Qt.ShiftModifier)
            verify(et.editing, "Shift+Enter adds a line")
            keyClick(Qt.Key_C)
            keyClick(Qt.Key_Return)
            verify(!et.editing)
            compare(et.text, "Line\nc")
        }

        function test_multilineHeight() {
            const et = createTemporaryObject(multiComponent, root)
            // minLines: 3 gives three lines even for one line of text.
            const one = createTemporaryObject(singleComponent, root)
            fuzzyCompare(et.height, 3 * one.height, 1)
        }
    }

    Component {
        id: spyComponent
        SignalSpy { }
    }
}
