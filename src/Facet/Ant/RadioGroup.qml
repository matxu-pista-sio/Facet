// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Radio.Group: one choice out of a list, as radios or as joined
// buttons (Radio.Button).
//
//     RadioGroup { model: ["Apple", "Pear", "Orange"]; currentIndex: 0 }
//     RadioGroup {
//         model: [ { label: "Hangzhou", value: "hz" }, { label: "Shanghai", value: "sh" },
//                  { label: "Beijing", value: "bj", disabled: true } ]
//         optionType: "button"          // antd optionType
//         buttonStyle: "solid"          // "outline" (default) or "solid"
//         Ant.size: Ant.Large
//         onActivated: index => console.log(currentValue)
//     }
//     RadioGroup { model: ["A", "B", "C"]; vertical: true }
//
// Radios are marginXS apart (antd's wrapperMarginInlineEnd); button options
// overlap by 1px with only the outer corners rounded. `block` stretches
// button options over the full width.
pragma ComponentBehavior: Bound
import QtQuick
import Facet.Ant

Item {
    id: root

    property var model: []
    property int currentIndex: -1
    property string optionType: "default"
    property string buttonStyle: "outline"
    property bool vertical: false
    property bool block: false
    readonly property var currentValue: currentIndex >= 0 && currentIndex < __options.length
                                        ? __options[currentIndex].value : undefined

    signal activated(int index)

    readonly property AntToken __t: Ant.token
    readonly property bool __buttons: optionType === "button"
    readonly property var __options: (model || []).map(o => (typeof o === "object" && o !== null)
        ? { label: o.label !== undefined ? String(o.label) : "", value: o.value !== undefined ? o.value : o.label,
            disabled: !!o.disabled }
        : { label: String(o), value: o, disabled: false })

    function __select(index: int) {
        if (currentIndex === index)
            return
        currentIndex = index
        activated(index)
    }

    implicitWidth: __buttons ? buttons.implicitWidth : radios.implicitWidth
    implicitHeight: __buttons ? buttons.implicitHeight : radios.implicitHeight

    Grid {
        id: radios
        visible: !root.__buttons
        columns: root.vertical ? 1 : Math.max(1, root.__options.length)
        rowSpacing: root.__t.marginXS
        columnSpacing: root.__t.marginXS

        Repeater {
            model: root.__buttons ? [] : root.__options
            delegate: RadioButton {
                required property int index
                required property var modelData
                text: modelData.label
                enabled: !modelData.disabled && root.enabled
                checked: index === root.currentIndex
                autoExclusive: false
                onClicked: {
                    checked = Qt.binding(() => index === root.currentIndex)
                    root.__select(index)
                }
            }
        }
    }

    Grid {
        id: buttons
        visible: root.__buttons
        width: root.block ? root.width : implicitWidth
        columns: root.vertical ? 1 : Math.max(1, root.__options.length)
        rowSpacing: -root.__t.lineWidth
        columnSpacing: -root.__t.lineWidth

        Repeater {
            model: root.__buttons ? root.__options : []
            delegate: SelectionRadioButtonItem {
                required property int index
                required property var modelData
                token: root.__t
                solid: root.buttonStyle === "solid"
                size: root.Ant.size
                vertical: root.vertical
                first: index === 0
                last: index === root.__options.length - 1
                width: root.block && !root.vertical
                       ? (buttons.width + (root.__options.length - 1) * root.__t.lineWidth) / Math.max(1, root.__options.length)
                       : root.vertical ? Math.max(implicitWidth, buttons.widest) : implicitWidth
                text: modelData.label
                enabled: !modelData.disabled && root.enabled
                checked: index === root.currentIndex
                onClicked: {
                    checked = Qt.binding(() => index === root.currentIndex)
                    root.__select(index)
                }
            }
        }

        // Vertical button groups share the widest option's width.
        readonly property real widest: {
            let w = 0
            for (let i = 0; i < children.length; ++i) {
                const c = children[i] as SelectionRadioButtonItem
                if (c)
                    w = Math.max(w, c.implicitWidth)
            }
            return w
        }
    }
}
