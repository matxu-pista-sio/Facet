// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// DoubleSpinBox, FileInput, GroupBox and DelayButton.
import QtQuick
import QtQuick.Controls
import QtTest
import Facet.Blueprint

Item {
    id: root
    width: 600
    height: 400

    DoubleSpinBox {
        id: spin
        x: 20
        y: 20
        from: 0
        to: 1
        stepSize: 0.25
        decimals: 2
        value: 0.5
        editable: true
    }
    FileInput { id: file; x: 20; y: 80 }
    // Stands in for a QtQuick.Dialogs FileDialog / FolderDialog.
    QtObject {
        id: fakeDialog
        property int opened: 0
        property list<url> selectedFiles
        property url selectedFolder
        signal accepted()
        function open() { opened++ }
    }
    FileInput { id: dialogFile; x: 300; y: 80; dialog: fakeDialog }
    SignalSpy { id: browseSpy; target: file; signalName: "browseRequested" }
    SignalSpy { id: acceptedSpy; target: dialogFile; signalName: "accepted" }
    GroupBox { id: group; x: 20; y: 140; title: "Group"; Label { text: "Body" } }
    GroupBox { id: compactGroup; x: 300; y: 140; title: "Compact"; compact: true; Label { text: "Body" } }
    DelayButton { id: delay; x: 20; y: 320; text: "Hold"; delay: 100 }
    SignalSpy { id: activatedSpy; target: delay; signalName: "activated" }

    TestCase {
        name: "Inputs"
        when: windowShown

        function test_doubleSpinBox() {
            compare(spin.height, 30)
            spin.increase()
            compare(spin.value, 0.75)
            // The up stepper is the top half of the 30px column on the right.
            mouseClick(spin, spin.width - 15, 7)
            compare(spin.value, 1)
            verify(!spin.up.indicator.enabled, "the up stepper turns off at the maximum")
            mouseClick(spin, spin.width - 15, spin.height - 7)
            compare(spin.value, 0.75)
        }

        function test_fileInput() {
            compare(file.height, 30)
            verify(!file.hasSelection)
            file.selectedFiles = ["file:///tmp/a%20report.pdf", "file:///tmp/b.png"]
            verify(file.hasSelection)
            compare(file.selectionText, "a report.pdf, b.png")
            compare(file.selectedFile, file.selectedFiles[0])
        }

        function test_fileInputDialog() {
            // Without a dialog, browsing only asks the application.
            browseSpy.clear()
            mouseClick(file)
            compare(browseSpy.count, 1)

            // With one, it opens it and takes its files when accepted.
            mouseClick(dialogFile)
            compare(fakeDialog.opened, 1)
            fakeDialog.selectedFiles = ["file:///tmp/c.txt"]
            fakeDialog.accepted()
            compare(acceptedSpy.count, 1)
            compare(dialogFile.selectionText, "c.txt")

            // A FolderDialog reports selectedFolder instead.
            fakeDialog.selectedFiles = []
            fakeDialog.selectedFolder = "file:///tmp/photos"
            fakeDialog.accepted()
            compare(acceptedSpy.count, 2)
            compare(dialogFile.selectionText, "photos")

            // Disabled inputs don't browse.
            dialogFile.enabled = false
            dialogFile.browse()
            compare(fakeDialog.opened, 1)
            dialogFile.enabled = true
        }

        function test_groupBox() {
            // A 50px header (40 compact) above 20px (16) of padding.
            compare(group.topPadding, 70)
            compare(compactGroup.topPadding, 56)
            compare(group.label.height, 50)
        }

        function test_delayButton() {
            verify(!delay.checked)
            mousePress(delay)
            tryCompare(delay, "progress", 1, 1000)
            compare(activatedSpy.count, 1)
            // DelayButton checks itself on release once the progress is full.
            mouseRelease(delay)
            verify(delay.checked)
        }
    }
}
