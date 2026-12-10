// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The panel of antd's color picker (color-picker/style/index.js), 234px wide
// (colorPickerWidth): the clear swatch (allowClear), the palette, the hue and
// alpha sliders beside a 28px preview, the format select with its inputs and
// the alpha input, and the preset groups. Everything edits `colorModel`;
// edited() fires on every change, committed() when one is complete.
pragma ComponentBehavior: Bound
import QtQuick
import Facet.Ant

Column {
    id: root

    required property AntToken token
    required property ColorModel colorModel
    property bool allowClear
    property bool disabledAlpha
    property bool disabledFormat
    property string format: "hex"
    property var presets: []
    property bool mirrored

    signal edited()
    signal committed()
    signal clearRequested()
    signal formatPicked(string format)

    readonly property bool __hasPresets: presets !== undefined && presets !== null && presets.length > 0

    width: 234
    spacing: 0

    // A cleared color comes back opaque (antd's fillColor).
    function __fill() {
        if (!colorModel.hasValue) {
            colorModel.alpha = 1
            colorModel.hasValue = true
        }
    }

    // Operation bar: the clear swatch on the trailing side, marginXS below.
    Item {
        visible: root.allowClear
        width: parent.width
        height: root.token.controlHeightSM + root.token.marginXS

        ColorSwatch {
            x: root.mirrored ? 0 : parent.width - width
            objectName: "clearSwatch"
            width: root.token.controlHeightSM
            height: root.token.controlHeightSM
            token: root.token
            cleared: true
            hovered: clearHover.hovered

            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Clear")

            HoverHandler {
                id: clearHover
                cursorShape: Qt.PointingHandCursor
            }
            TapHandler {
                onTapped: root.clearRequested()
            }
        }
    }

    ColorPalette {
        objectName: "colorPalette"
        width: parent.width
        token: root.token
        hueColor: root.colorModel.hueColor
        saturation: root.colorModel.saturation
        brightness: root.colorModel.brightness
        handleColor: root.colorModel.color
        onMoved: (saturation, brightness) => {
            root.__fill()
            root.colorModel.setHsb(root.colorModel.hue, saturation, brightness)
            root.edited()
        }
        onReleased: root.committed()
    }

    Item {
        width: 1
        height: root.token.marginSM
    }

    // Sliders and preview: the preview is two slider heights plus marginSM.
    Item {
        width: parent.width
        height: preview.height

        Item {
            x: root.mirrored ? preview.width + root.token.marginSM : 0
            width: parent.width - preview.width - root.token.marginSM
            height: parent.height

            ColorSlider {
                width: parent.width
                y: root.disabledAlpha ? (parent.height - height) / 2 : 0
                objectName: "hueSlider"
                token: root.token
                value: root.colorModel.hue / 360
                handleColor: root.colorModel.hueColor
                stepSize: 1 / 360
                onMoved: value => {
                    if (!root.colorModel.hasValue) {
                        root.colorModel.setHsb(0, 1, 1)
                        root.colorModel.alpha = 1
                    }
                    root.colorModel.setHsb(Math.round(value * 360), root.colorModel.saturation, root.colorModel.brightness)
                    root.edited()
                }
                onReleased: root.committed()
            }
            ColorSlider {
                visible: !root.disabledAlpha
                objectName: "alphaSlider"
                width: parent.width
                y: parent.height - height
                token: root.token
                alphaSlider: true
                value: root.colorModel.alpha
                color: root.colorModel.opaqueColor
                handleColor: root.colorModel.color
                onMoved: value => {
                    if (!root.colorModel.hasValue)
                        root.colorModel.setHsb(0, 1, 1)
                    root.colorModel.alpha = Math.round(value * 100) / 100
                    root.colorModel.hasValue = true
                    root.edited()
                }
                onReleased: root.committed()
            }
        }

        ColorSwatch {
            id: preview
            x: root.mirrored ? 0 : parent.width - width
            // colorPickerPreviewSize: 2 * colorPickerSliderHeight + marginSM.
            width: 2 * 8 + root.token.marginSM
            height: width
            token: root.token
            color: root.colorModel.color
        }
    }

    Item {
        width: 1
        height: root.token.marginSM
    }

    // Inputs: format select, the hex / rgb / hsb inputs, the alpha input.
    Item {
        id: inputs

        readonly property real selectWidth: formatSelect.visible ? formatSelect.implicitWidth + root.token.marginXS : 0
        readonly property real alphaWidth: alphaInput.visible ? alphaInput.width + root.token.marginXXS : 0
        readonly property real fieldsWidth: width - selectWidth - alphaWidth

        width: parent.width
        height: root.token.controlHeightSM

        ColorFormatSelect {
            id: formatSelect
            objectName: "formatSelect"
            visible: !root.disabledFormat
            x: root.mirrored ? parent.width - width : 0
            width: implicitWidth
            height: parent.height
            token: root.token
            currentIndex: root.format === "hsb" ? 1 : root.format === "rgb" ? 2 : 0
            onActivated: index => root.formatPicked(index === 1 ? "hsb" : index === 2 ? "rgb" : "hex")
        }

        Item {
            x: root.mirrored ? inputs.alphaWidth : inputs.selectWidth
            width: inputs.fieldsWidth
            height: parent.height

            TextField {
                id: hexInput

                objectName: "hexInput"
                visible: root.format !== "rgb" && root.format !== "hsb"
                width: parent.width
                Ant.size: Ant.Small
                leftPadding: root.mirrored ? root.token.paddingXS : root.token.paddingXS + hash.implicitWidth + root.token.marginXXS
                rightPadding: root.mirrored ? root.token.paddingXS + hash.implicitWidth + root.token.marginXXS : root.token.paddingXS
                font.pixelSize: root.token.fontSizeSM
                font.capitalization: Font.AllUppercase
                maximumLength: 8
                validator: RegularExpressionValidator {
                    regularExpression: /[0-9a-fA-F]{0,8}/
                }
                text: root.colorModel.hexString(false).slice(1)

                Accessible.name: qsTr("Hex")

                onTextEdited: {
                    const c = root.colorModel.parseHex(text)
                    if (c) {
                        root.colorModel.setRgba(c.r, c.g, c.b, c.a)
                        root.edited()
                        root.committed()
                    }
                    // antd keeps six digits in the field; eight pasted digits
                    // carry their alpha into the color, not into the text.
                    if (text.length > 6)
                        text = Qt.binding(() => root.colorModel.hexString(false).slice(1))
                }

                // antd's "#" prefix in colorTextPlaceholder.
                Text {
                    id: hash
                    x: root.mirrored ? parent.width - width - root.token.paddingXS : root.token.paddingXS
                    height: parent.height
                    verticalAlignment: Text.AlignVCenter
                    text: "#"
                    font.pixelSize: root.token.fontSize
                    color: root.token.colorTextPlaceholder
                }
            }

            // R, G, B (0..255) or H (0..360), S and B (0..100%), marginXXS apart.
            Row {
                visible: root.format === "rgb"
                spacing: root.token.marginXXS
                layoutDirection: root.mirrored ? Qt.RightToLeft : Qt.LeftToRight

                Repeater {
                    model: ["Red", "Green", "Blue"]

                    delegate: ColorStepper {
                        required property int index
                        required property string modelData

                        objectName: "rgb" + index
                        width: (inputs.fieldsWidth - 2 * root.token.marginXXS) / 3
                        token: root.token
                        to: 255
                        value: root.colorModel.rgb[index]

                        Accessible.name: modelData

                        onValueModified: {
                            root.__fill()
                            const rgb = root.colorModel.rgb.slice()
                            rgb[index] = value
                            root.colorModel.setRgba(rgb[0], rgb[1], rgb[2], root.colorModel.alpha)
                            root.edited()
                            root.committed()
                        }
                    }
                }
            }
            Row {
                visible: root.format === "hsb"
                spacing: root.token.marginXXS
                layoutDirection: root.mirrored ? Qt.RightToLeft : Qt.LeftToRight

                Repeater {
                    model: ["Hue", "Saturation", "Brightness"]

                    delegate: ColorStepper {
                        required property int index
                        required property string modelData

                        objectName: "hsb" + index
                        width: (inputs.fieldsWidth - 2 * root.token.marginXXS) / 3
                        token: root.token
                        to: index === 0 ? 360 : 100
                        suffix: index === 0 ? "" : "%"
                        value: index === 0 ? Math.round(root.colorModel.hue)
                             : Math.round((index === 1 ? root.colorModel.saturation : root.colorModel.brightness) * 100)

                        Accessible.name: modelData

                        onValueModified: {
                            root.__fill()
                            root.colorModel.setHsb(index === 0 ? value : root.colorModel.hue,
                                                   index === 1 ? value / 100 : root.colorModel.saturation,
                                                   index === 2 ? value / 100 : root.colorModel.brightness)
                            root.edited()
                            root.committed()
                        }
                    }
                }
            }
        }

        ColorStepper {
            id: alphaInput
            objectName: "alphaInput"
            visible: !root.disabledAlpha
            x: root.mirrored ? 0 : parent.width - width
            // colorPickerAlphaInputWidth
            width: 44
            token: root.token
            suffix: "%"
            value: Math.round(root.colorModel.alpha * 100)

            Accessible.name: qsTr("Alpha")

            onValueModified: {
                if (!root.colorModel.hasValue)
                    root.colorModel.setHsb(root.colorModel.hue, root.colorModel.saturation, root.colorModel.brightness)
                root.colorModel.alpha = value / 100
                root.colorModel.hasValue = true
                root.edited()
                root.committed()
            }
        }
    }

    // Presets under a divider (marginSM above, marginXS below).
    Item {
        visible: root.__hasPresets
        width: parent.width
        height: root.token.marginSM + root.token.lineWidth + root.token.marginXS

        Rectangle {
            y: root.token.marginSM
            width: parent.width
            height: root.token.lineWidth
            color: root.token.colorSplit
        }
    }
    ColorPresets {
        objectName: "colorPresets"
        visible: root.__hasPresets
        width: parent.width
        token: root.token
        colorModel: root.colorModel
        presets: root.__hasPresets ? root.presets : []
        mirrored: root.mirrored
        onPicked: value => {
            root.colorModel.setColor(value)
            root.edited()
            root.committed()
        }
    }
}
