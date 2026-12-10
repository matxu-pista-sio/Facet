// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Facet.Ant
import Facet.Gallery

AntGalleryPage {
    id: page
    title: "Color"
    description: "ColorPicker is antd's ColorPicker: a swatch that opens the color panel (palette, hue and alpha "
               + "sliders, HEX / HSB / RGB inputs and presets). value is a QML color; changed() fires while you "
               + "drag, changeComplete() when you let go."

    // antd's recommended presets. QML colors put the alpha first (#AARRGGBB).
    readonly property var recommended: [
        "#000000", "#E0000000", "#A6000000", "#73000000", "#40000000", "#26000000", "#1A000000", "#12000000",
        "#0A000000", "#05000000", "#F5222D", "#FA8C16", "#FADB14", "#8BBB11", "#52C41A", "#13A8A8", "#1677FF",
        "#2F54EB", "#722ED1", "#EB2F96", "#4DF5222D", "#4DFA8C16", "#4DFADB14", "#4D8BBB11", "#4D52C41A",
        "#4D13A8A8", "#4D1677FF", "#4D2F54EB", "#4D722ED1", "#4DEB2F96"
    ]

    AntExample {
        title: "Basic usage"
        description: "Click the swatch to open the panel; this one opens with the page. Drag in the palette or on the "
                   + "sliders, type a value, or pick a preset."

        Item {
            implicitWidth: 520
            implicitHeight: 430

            ColorPicker {
                id: basic
                value: "#1677ff"
                open: true
                presets: [
                    { label: "Recommended", colors: page.recommended.slice(10, 20) },
                    { label: "Recent", colors: [], defaultOpen: false }
                ]
            }
            Typography {
                x: 300
                y: 6
                text: "value: " + basic.value
                type: Typography.Secondary
            }
        }
    }

    AntExample {
        title: "Trigger size"
        description: "Ant.size: Small (24px), Middle (32px) and Large (40px)."
        ColorPicker { value: "#1677ff"; Ant.size: Ant.Small }
        ColorPicker { value: "#1677ff" }
        ColorPicker { value: "#1677ff"; Ant.size: Ant.Large }
        ColorPicker { value: "#1677ff"; showText: true; Ant.size: Ant.Small }
        ColorPicker { value: "#1677ff"; showText: true }
        ColorPicker { value: "#1677ff"; showText: true; Ant.size: Ant.Large }
    }

    AntExample {
        title: "Rendering trigger text"
        description: "showText: true shows the color in the current format; a function of the color returns any text."
        ColorPicker { value: "#1677ff"; showText: true }
        ColorPicker { value: "#801677ff"; showText: true }
        ColorPicker { value: "#801677ff"; format: "rgb"; showText: true }
        ColorPicker { value: "#1677ff"; format: "hsb"; showText: true }
        ColorPicker {
            value: "#52c41a"
            showText: color => "Custom Text (" + color.toString().toUpperCase() + ")"
        }
    }

    AntExample {
        title: "Color format"
        description: "format picks the panel's inputs and the text: hex (default), hsb or rgb. The select in the "
                   + "panel changes it."
        Repeater {
            model: ["hex", "hsb", "rgb"]
            delegate: ColorPicker {
                required property string modelData
                value: "#801677ff"
                format: modelData
                showText: true
            }
        }
    }

    AntExample {
        title: "Clear color"
        description: "allowClear adds the clear swatch to the panel; a cleared picker has hasValue false and reads "
                   + "\"Transparent\". Dragging in the panel brings an opaque color back."
        ColorPicker { allowClear: true; value: "#1677ff" }
        ColorPicker { allowClear: true; hasValue: false }
        ColorPicker { allowClear: true; hasValue: false; showText: true }
    }

    AntExample {
        title: "Preset colors"
        description: "presets are labelled groups of swatches; a group with defaultOpen: false starts collapsed and an "
                   + "empty one reads \"Empty\". The current color gets a check mark."
        ColorPicker {
            value: "#1677ff"
            presets: [
                { label: "Recommended", colors: page.recommended },
                { label: "Recent", colors: [] }
            ]
        }
        ColorPicker {
            value: "#ff4d4f"
            showText: true
            presets: [
                { label: "primary", colors: Colors.palette("blue", false) },
                { label: "red", colors: Colors.palette("red", false) },
                { label: "green", colors: Colors.palette("green", false), defaultOpen: false }
            ]
        }
    }

    AntExample {
        title: "Disabled, disabled alpha and format"
        description: "enabled: false; disabledAlpha drops the alpha slider and input; disabledFormat the format select."
        ColorPicker { value: "#1677ff"; enabled: false }
        ColorPicker { value: "#1677ff"; showText: true; enabled: false }
        ColorPicker { value: "#1677ff"; disabledAlpha: true }
        ColorPicker { value: "#1677ff"; disabledFormat: true }
    }

    AntExample {
        title: "Trigger event and status"
        description: "trigger: \"hover\" opens the panel on hover. Ant.status Error and Warning color the border."
        ColorPicker { value: "#1677ff"; trigger: "hover" }
        ColorPicker { value: "#1677ff"; Ant.status: Ant.Error }
        ColorPicker { value: "#1677ff"; Ant.status: Ant.Warning }
    }

    AntExample {
        title: "Change and complete"
        description: "changed(value, css) follows the drag; changeComplete(value) fires when it ends."
        ColumnLayout {
            spacing: 12
            RowLayout {
                spacing: 12
                ColorPicker {
                    id: live
                    value: "#722ed1"
                    onChanged: (value, css) => liveText.text = "changed: " + css
                    onChangeComplete: value => doneText.text = "changeComplete: " + value
                }
                Rectangle {
                    implicitWidth: 120
                    implicitHeight: 32
                    radius: page.Ant.token.borderRadius
                    color: live.value
                }
            }
            Typography { id: liveText; text: "changed: -"; type: Typography.Secondary }
            Typography { id: doneText; text: "changeComplete: -"; type: Typography.Secondary }
        }
    }
}
