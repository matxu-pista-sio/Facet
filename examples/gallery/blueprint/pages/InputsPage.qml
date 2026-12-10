// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import QtQuick.Layouts
import Facet.Blueprint
import Facet.Gallery

GalleryPage {
    id: page
    title: "Inputs"
    description: "TextField, TextArea, SpinBox, DoubleSpinBox, ComboBox and SearchField from QtQuick.Controls, drawn as "
               + "Blueprint inputs, plus InputGroup for a left icon and a right element, EditableText for inline edits "
               + "and FileInput. "
               + "Blueprint.intent colors the ring and Blueprint.size sets the height."

    readonly property var intents: [
        { name: "Primary", value: Blueprint.Primary },
        { name: "Success", value: Blueprint.Success },
        { name: "Warning", value: Blueprint.Warning },
        { name: "Danger", value: Blueprint.Danger }
    ]

    Example {
        title: "TextField"
        TextField { placeholderText: "Placeholder" }
        TextField { text: "Value" }
        TextField { id: focused; text: "Focused"; Component.onCompleted: forceActiveFocus() }
        TextField { text: "Read-only"; readOnly: true }
        TextField { text: "Disabled"; enabled: false }
    }

    Example {
        title: "Intents"
        Repeater {
            model: page.intents
            delegate: TextField {
                required property var modelData
                text: modelData.name
                Blueprint.intent: modelData.value
            }
        }
    }

    Example {
        title: "Sizes"
        TextField { placeholderText: "Small"; Blueprint.size: Blueprint.Small }
        TextField { placeholderText: "Regular" }
        TextField { placeholderText: "Large"; Blueprint.size: Blueprint.Large }
    }

    Example {
        title: "InputGroup"
        description: "A TextField with leftIcon and rightElement. Buttons on the right are minimal and sized to fit."
        InputGroup { leftIcon: "search"; placeholderText: "Search…" }
        InputGroup {
            leftIcon: "lock"
            text: "hunter2"
            echoMode: TextInput.Password
            rightElement: Button { icon.name: "eye-off" }
        }
        InputGroup {
            leftIcon: "filter"
            placeholderText: "Filter histogram…"
            rightElement: Button { icon.name: "arrow-right"; Blueprint.intent: Blueprint.Primary }
        }
        InputGroup {
            leftIcon: "search"
            placeholderText: "Large"
            Blueprint.size: Blueprint.Large
            rightElement: Button { icon.name: "cross" }
        }
        InputGroup { leftIcon: "filter"; placeholderText: "Round"; round: true }
        InputGroup { leftIcon: "person"; text: "Disabled"; enabled: false }
    }

    Example {
        title: "SearchField"
        SearchField { suggestionModel: ["Apple", "Banana", "Cherry", "Date"] }
        SearchField { text: "Query" }
    }

    Example {
        title: "SpinBox and DoubleSpinBox (NumericInput)"
        description: "DoubleSpinBox (Qt 6.11) has the same look, with decimals."
        SpinBox { from: 0; to: 100; value: 42; editable: true }
        SpinBox { from: 0; to: 100; value: 7; Blueprint.intent: Blueprint.Danger; editable: true }
        SpinBox { from: 0; to: 100; value: 12; Blueprint.size: Blueprint.Large; editable: true }
        SpinBox { from: 0; to: 100; value: 3; enabled: false }
        DoubleSpinBox { from: 0; to: 1; stepSize: 0.05; decimals: 2; value: 0.25; editable: true }
        DoubleSpinBox { from: -10; to: 10; stepSize: 0.5; decimals: 1; value: 2.5; Blueprint.intent: Blueprint.Primary; editable: true }
    }

    Example {
        title: "ComboBox (HTMLSelect)"
        ComboBox { model: ["Choose an item…", "Apple", "Banana", "Cherry"] }
        ComboBox { model: ["Minimal", "Apple", "Banana"]; Blueprint.variant: Blueprint.Minimal }
        ComboBox { model: ["Large", "Apple", "Banana"]; Blueprint.size: Blueprint.Large }
        ComboBox { model: ["Disabled"]; enabled: false }
        ComboBox { model: ["Editable", "Apple", "Banana"]; editable: true }
    }

    Example {
        title: "EditableText"
        description: "Click or tab into the text to edit it; Enter confirms, Escape cancels. Multiline: "
                   + "Ctrl+Enter confirms. Blueprint.intent colors the text and the rings."
        flow.width: page.width - 104
        ColumnLayout {
            width: page.width - 104
            spacing: 16
            EditableText {
                text: "Report title"
                font.pixelSize: 28
                font.weight: Font.DemiBold
                selectAllOnFocus: true
            }
            RowLayout {
                spacing: 16
                EditableText { placeholderText: "Edit name..." }
                EditableText { text: "Hovered and editable" }
                EditableText { text: "Primary"; Blueprint.intent: Blueprint.Primary }
                EditableText { text: "Danger"; Blueprint.intent: Blueprint.Danger }
                EditableText { text: "Disabled"; enabled: false }
            }
            EditableText {
                Layout.preferredWidth: 420
                multiline: true
                minLines: 3
                maxLines: 6
                placeholderText: "Edit description..."
                text: "Blueprint's EditableText can span several lines. It grows up to maxLines and scrolls after that."
            }
        }
    }

    Example {
        title: "FileInput"
        description: "Opens the FileDialog given as its dialog; the chosen file names replace the placeholder text."
        FileInput { dialog: FileDialog { } }
        FileInput { selectedFiles: ["file:///home/me/report-2026.pdf"] }
        FileInput { buttonText: "Upload"; Blueprint.size: Blueprint.Small }
        FileInput { text: "Choose images..."; Blueprint.size: Blueprint.Large }
        FileInput { text: "Disabled"; enabled: false }
    }

    Example {
        title: "TextArea"
        TextArea {
            width: 360
            wrapMode: TextEdit.Wrap
            text: "Blueprint text areas use a monospace font.\nThey grow with their content."
        }
        TextArea { width: 240; placeholderText: "Placeholder" }
        TextArea { width: 240; text: "Danger"; Blueprint.intent: Blueprint.Danger }
    }
}
