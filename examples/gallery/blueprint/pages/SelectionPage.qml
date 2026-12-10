// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Facet.Blueprint
import Facet.Gallery

GalleryPage {
    id: page
    title: "Selection"
    description: "CheckBox, RadioButton, Switch, Slider, RangeSlider, ProgressBar and BusyIndicator as Blueprint "
               + "controls. Blueprint.size: Blueprint.Large gives the large variants; Blueprint.intent colors "
               + "checked fills, slider fills, progress meters and spinners."

    readonly property var intents: [
        { name: "Default", value: Blueprint.NoIntent },
        { name: "Primary", value: Blueprint.Primary },
        { name: "Success", value: Blueprint.Success },
        { name: "Warning", value: Blueprint.Warning },
        { name: "Danger", value: Blueprint.Danger }
    ]

    Example {
        title: "CheckBox, RadioButton and Switch"
        description: "Off, on, disabled, disabled on and large. A tristate CheckBox shows the indeterminate dash."

        GridLayout {
            columns: 3
            columnSpacing: 48
            rowSpacing: 10

            CheckBox { text: "Off" }
            RadioButton { text: "Off"; autoExclusive: false }
            Switch { text: "Off" }

            CheckBox { text: "On"; checked: true }
            RadioButton { text: "On"; checked: true; autoExclusive: false }
            Switch { text: "On"; checked: true }

            CheckBox { text: "Disabled"; enabled: false }
            RadioButton { text: "Disabled"; enabled: false; autoExclusive: false }
            Switch { text: "Disabled"; enabled: false }

            CheckBox { text: "On, disabled"; checked: true; enabled: false }
            RadioButton { text: "On, disabled"; checked: true; enabled: false; autoExclusive: false }
            Switch { text: "On, disabled"; checked: true; enabled: false }

            CheckBox { text: "Large"; checked: true; Blueprint.size: Blueprint.Large }
            RadioButton { text: "Large"; checked: true; autoExclusive: false; Blueprint.size: Blueprint.Large }
            Switch { text: "Large"; checked: true; Blueprint.size: Blueprint.Large }

            CheckBox { text: "Indeterminate"; tristate: true; checkState: Qt.PartiallyChecked }
            CheckBox {
                text: "Indeterminate, large"
                tristate: true
                checkState: Qt.PartiallyChecked
                Blueprint.size: Blueprint.Large
            }
            Item { }
        }
    }

    Example {
        title: "Radio group"
        description: "RadioButtons in the same parent are exclusive."

        ColumnLayout {
            spacing: 10
            Label { text: "Lunch special"; font.weight: Font.DemiBold }
            RadioButton { text: "Soup"; checked: true }
            RadioButton { text: "Salad" }
            RadioButton { text: "Sandwich" }
        }
    }

    Example {
        title: "Intents"
        description: "Blueprint.intent colors the checked indicator; primary is the default."

        GridLayout {
            columns: 5
            columnSpacing: 32
            rowSpacing: 10
            Repeater {
                model: page.intents
                delegate: CheckBox {
                    required property var modelData
                    text: modelData.name
                    checked: true
                    Blueprint.intent: modelData.value
                }
            }
            Repeater {
                model: page.intents
                delegate: Switch {
                    required property var modelData
                    text: modelData.name
                    checked: true
                    Blueprint.intent: modelData.value
                }
            }
        }
    }

    Example {
        title: "Slider and RangeSlider"
        description: "Drag a handle to see its value label."

        ColumnLayout {
            spacing: 12
            Slider { Layout.preferredWidth: 340; from: 0; to: 10; stepSize: 1; value: 6 }
            Slider {
                Layout.preferredWidth: 340
                value: 0.35
                Blueprint.intent: Blueprint.Success
            }
            Slider { Layout.preferredWidth: 340; value: 0.5; enabled: false }
            RangeSlider {
                Layout.preferredWidth: 340
                from: 0; to: 10; stepSize: 1
                first.value: 2
                second.value: 7
            }
            RangeSlider {
                Layout.preferredWidth: 340
                first.value: 0.3
                second.value: 0.6
                Blueprint.intent: Blueprint.Warning
            }
        }
        RowLayout {
            spacing: 24
            Slider { orientation: Qt.Vertical; Layout.preferredHeight: 180; value: 0.7 }
            Slider { orientation: Qt.Vertical; Layout.preferredHeight: 180; value: 0.4; Blueprint.intent: Blueprint.Danger }
            RangeSlider { orientation: Qt.Vertical; Layout.preferredHeight: 180; first.value: 0.2; second.value: 0.8 }
        }
    }

    Example {
        title: "ProgressBar"
        description: "Meters carry animated stripes, like Blueprint. Blueprint.variant: Blueprint.Minimal removes "
                   + "them; indeterminate bars show a full meter."

        ColumnLayout {
            spacing: 12
            Repeater {
                model: page.intents
                delegate: ProgressBar {
                    required property var modelData
                    required property int index
                    Layout.preferredWidth: 400
                    value: 0.3 + index * 0.15
                    Blueprint.intent: modelData.value
                }
            }
            ProgressBar {
                Layout.preferredWidth: 400
                value: 0.6
                Blueprint.intent: Blueprint.Primary
                Blueprint.variant: Blueprint.Minimal
            }
            ProgressBar {
                Layout.preferredWidth: 400
                indeterminate: true
                Blueprint.intent: Blueprint.Primary
            }
        }
    }

    Example {
        title: "BusyIndicator and Spinner"
        description: "BusyIndicator is a spinning Spinner (Blueprint.size picks 20, 50 or 100 px). "
                   + "Spinner also has a determinate value."

        BusyIndicator { Blueprint.size: Blueprint.Small }
        BusyIndicator { }
        BusyIndicator { Blueprint.size: Blueprint.Large; Blueprint.intent: Blueprint.Primary }
        Repeater {
            model: page.intents
            delegate: Spinner {
                required property var modelData
                required property int index
                size: 50
                value: 0.2 + index * 0.18
                Blueprint.intent: modelData.value
            }
        }
    }

    Example {
        title: "Delegates"
        description: "CheckDelegate, RadioDelegate and SwitchDelegate look like Blueprint menu items, "
                   + "with the indicator on the right."

        Frame {
            padding: 4
            width: 280
            ColumnLayout {
                width: parent.width
                spacing: 0
                CheckDelegate { Layout.fillWidth: true; text: "Show grid"; icon.name: "grid"; checked: true }
                CheckDelegate { Layout.fillWidth: true; text: "Show rulers"; icon.name: "horizontal-distribution" }
                CheckDelegate { Layout.fillWidth: true; text: "Snap (disabled)"; icon.name: "magnet"; enabled: false }
                RadioDelegate { Layout.fillWidth: true; text: "Light"; icon.name: "flash"; checked: true }
                RadioDelegate { Layout.fillWidth: true; text: "Dark"; icon.name: "moon" }
                SwitchDelegate { Layout.fillWidth: true; text: "Notifications"; icon.name: "notifications"; checked: true }
                SwitchDelegate { Layout.fillWidth: true; text: "Highlighted"; icon.name: "star"; highlighted: true }
            }
        }
    }

    Example {
        title: "Tumbler"
        description: "The current item is a Blueprint active row; the others fade with their distance."
        Frame {
            padding: 8
            Row {
                spacing: 4
                Tumbler { model: 12; currentIndex: 9; delegate: tumblerText }
                Tumbler { model: 60; currentIndex: 30; delegate: tumblerText }
                Tumbler { model: ["AM", "PM"] }
            }
        }
        Tumbler { model: ["Low", "Medium", "High"]; currentIndex: 1; enabled: false }
    }

    Component {
        id: tumblerText
        Text {
            required property var modelData
            required property int index
            readonly property real distance: Math.abs(Tumbler.displacement)
            text: String(modelData).padStart(2, "0")
            font.pixelSize: 14
            color: distance < 0.5 ? Tokens.of(Blueprint.dark).link : Tokens.of(Blueprint.dark).text
            opacity: Math.max(0.25, 1 - distance / 2.5)
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }

    Example {
        title: "PageIndicator and Dial"

        PageIndicator { count: 5; currentIndex: 2; interactive: true }
        Dial { value: 0.6 }
        Dial { value: 0.3; Blueprint.intent: Blueprint.Success }
    }
}
