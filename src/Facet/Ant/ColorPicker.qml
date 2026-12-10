// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design ColorPicker: a color swatch that opens antd's color panel.
//
//     ColorPicker { value: "#1677ff" }
//     ColorPicker { value: "#1677ff"; showText: true; Ant.size: Ant.Small }
//     ColorPicker { allowClear: true; hasValue: false }       // antd value={null}
//     ColorPicker { value: "#80722ed1"; format: "rgb"; showText: true }
//     ColorPicker {
//         presets: [
//             { label: "Recommended", colors: ["#f5222d", "#fa8c16", "#fadb14", "#52c41a", "#1677ff"] },
//             { label: "Recent", colors: [], defaultOpen: false }
//         ]
//     }
//     ColorPicker { showText: color => "Color: " + color; trigger: "hover" }
//     ColorPicker {
//         onChanged: (value, css) => preview.color = value     // while dragging
//         onChangeComplete: value => settings.accent = value  // on release
//     }
//
// The trigger (color-picker/style/index.js): a controlHeight square with a
// 1px colorBorder (colorPrimaryHover on hover; colorPrimary plus a 2px
// controlOutline ring while open or focused) on colorBgElevated, holding a
// controlHeightSM swatch over a checkerboard, and the color as text with
// showText. Ant.size Small / Large give 24 / 40px triggers, Ant.status Error /
// Warning the status borders.
//
// The panel opens in a Popover (placement "bottomLeft", trigger "click" or
// "hover"): a saturation / brightness palette, hue and alpha sliders, a
// preview, the HEX / HSB / RGB select with its inputs, the alpha input, and
// the presets. allowClear adds the clear swatch; disabledAlpha hides alpha;
// disabledFormat hides the select.
//
// value is a QML color; hasValue is false for a cleared color (antd's
// `cleared`; value is then transparent and the text reads "Transparent").
// format: "hex" (default), "rgb" or "hsb"; the panel's select changes it.
// showText: true for antd's text, or a function of the color returning one.
// open follows the panel (onOpenChanged is antd's onOpenChange). changed()
// fires on every edit, with antd's css string ("rgb(22,119,255)"),
// changeComplete() when an edit is done, cleared() after clear().
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.AbstractButton {
    id: control

    property color value: "#1677ff"
    property bool hasValue: true
    property string format: "hex"
    property var showText: false
    property bool allowClear
    property var presets: []
    property bool disabledAlpha
    property bool disabledFormat
    property bool open
    property string trigger: "click"
    property string placement: "bottomLeft"
    property bool arrow: true

    signal changed(color value, string css)
    signal changeComplete(color value)
    signal cleared()

    // Clear the color, like the panel's clear swatch.
    function clear() {
        __model.clear()
        __push()
        cleared()
        changeComplete(value)
    }

    readonly property AntToken __t: Ant.token
    readonly property ColorModel __model: ColorModel { }
    property bool __syncing

    readonly property bool __small: Ant.size === Ant.Small
    readonly property bool __large: Ant.size === Ant.Large
    readonly property bool __active: (open || visualFocus) && enabled
    readonly property real __height: __small ? __t.controlHeightSM : __large ? __t.controlHeightLG : __t.controlHeight
    readonly property real __radius: __small ? __t.borderRadiusSM : __large ? __t.borderRadiusLG : __t.borderRadius
    readonly property real __swatchSize: __small ? __t.controlHeightXS : __large ? __t.controlHeight : __t.controlHeightSM
    readonly property real __swatchRadius: __small ? __t.borderRadiusXS : __large ? __t.borderRadius : __t.borderRadiusSM
    readonly property string __text: {
        if (typeof showText === "function")
            return String(showText(value))
        return showText ? __model.text(format) : ""
    }
    readonly property color __border: {
        const t = __t
        if (Ant.status === Ant.Error)
            return hovered && !__active ? t.colorErrorHover : t.colorError
        if (Ant.status === Ant.Warning)
            return hovered && !__active ? t.colorWarningHover : t.colorWarning
        return __active ? t.colorPrimary : hovered && enabled ? t.colorPrimaryHover : t.colorBorder
    }
    readonly property color __outline: Ant.status === Ant.Error ? __t.colorErrorOutline
                                     : Ant.status === Ant.Warning ? __t.colorWarningOutline : __t.controlOutline

    // value / hasValue -> model, and back after an edit in the panel.
    function __pull() {
        if (hasValue)
            __model.setColor(value)
        else
            __model.clear()
    }
    function __push() {
        __syncing = true
        value = __model.color
        hasValue = __model.hasValue
        __syncing = false
    }
    onValueChanged: {
        if (!__syncing)
            __pull()
    }
    onHasValueChanged: {
        if (!__syncing)
            __pull()
    }
    onOpenChanged: {
        if (open && !popover.visible && enabled)
            popover.open()
        else if (!open && popover.visible)
            popover.close()
    }
    Component.onCompleted: {
        __pull()
        if (open && enabled)
            popover.open()
    }

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    // The 1px border plus paddingXXS - lineWidth.
    padding: __t.paddingXXS
    hoverEnabled: true
    font.pixelSize: __large ? __t.fontSizeLG : __t.fontSize

    Accessible.role: Accessible.Button
    Accessible.name: qsTr("Color") + " " + __model.text(format)

    contentItem: Item {
        implicitWidth: swatch.width + (label.visible ? control.__t.marginXS + label.implicitWidth
                                                      + control.__t.marginXS - (control.__t.paddingXXS - control.__t.lineWidth) : 0)
        implicitHeight: swatch.height

        ColorSwatch {
            id: swatch
            x: control.mirrored ? parent.width - width : 0
            width: control.__swatchSize
            height: control.__swatchSize
            radius: control.__swatchRadius
            token: control.__t
            color: control.__model.color
            cleared: !control.__model.hasValue
        }
        Text {
            id: label
            visible: text.length > 0
            x: control.mirrored ? parent.width - swatch.width - control.__t.marginXS - width
                                : swatch.width + control.__t.marginXS
            anchors.verticalCenter: swatch.verticalCenter
            text: control.__text
            font: control.font
            color: control.enabled ? control.__t.colorText : control.__t.colorTextDisabled
        }
    }

    background: Item {
        implicitWidth: control.__height
        implicitHeight: control.__height

        // 0 0 0 controlOutlineWidth <outline> while open or focused.
        Rectangle {
            visible: control.__active
            anchors.fill: parent
            anchors.margins: -control.__t.controlOutlineWidth
            radius: control.__radius + control.__t.controlOutlineWidth
            color: "transparent"
            border.width: control.__t.controlOutlineWidth
            border.color: control.__outline
        }
        Rectangle {
            anchors.fill: parent
            radius: control.__radius
            color: control.enabled ? control.__t.colorBgElevated : control.__t.colorBgContainerDisabled
            border.width: control.__t.lineWidth
            border.color: control.__border

            Behavior on border.color {
                ColorAnimation { duration: control.__t.motionDurationMid }
            }
        }
    }

    Popover {
        id: popover

        objectName: "colorPickerPopup"
        trigger: control.trigger
        placement: control.placement
        arrow: control.arrow
        focus: true

        onAboutToShow: control.open = true
        onAboutToHide: control.open = false

        ColorPanel {
            token: control.__t
            colorModel: control.__model
            allowClear: control.allowClear
            disabledAlpha: control.disabledAlpha
            disabledFormat: control.disabledFormat
            format: control.format
            presets: control.presets
            mirrored: control.mirrored
            onEdited: {
                control.__push()
                control.changed(control.value, control.__model.rgbString())
            }
            onCommitted: control.changeComplete(control.value)
            onClearRequested: control.clear()
            onFormatPicked: format => control.format = format
        }
    }
}
