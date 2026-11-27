// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint SegmentedControl: pick one of a few options.
//
//     SegmentedControl { model: ["List", "Grid", "Gallery"] }
//     SegmentedControl {
//         model: [ { label: "Map", icon: "map", value: "map" },
//                  { label: "Table", icon: "th", value: "table" },
//                  { label: "Chart", icon: "timeline-line-chart", value: "chart", disabled: true } ]
//         currentIndex: 1
//         onActivated: index => console.log(currentValue)
//     }
//     SegmentedControl { Blueprint.intent: Blueprint.Primary; Blueprint.size: Blueprint.Small; ... }
//
// Spec section 29.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.Control {
    id: control

    // A list of strings, or of { label, icon, value, disabled } objects.
    property var model: []
    property int currentIndex: 0
    readonly property var currentValue: __value(currentIndex)
    // Stretch the options to fill the control's width.
    property bool fill
    signal activated(int index)

    readonly property bool __dark: Blueprint.dark
    readonly property int __count: model ? model.length : 0

    function __option(i: int): var {
        const o = control.model[i]
        return typeof o === "object" ? o : { label: String(o), value: o }
    }
    function __value(i: int): var {
        if (i < 0 || i >= __count)
            return undefined
        const o = __option(i)
        return o.value !== undefined ? o.value : o.label
    }

    padding: 2
    implicitWidth: row.implicitWidth + leftPadding + rightPadding
    implicitHeight: row.implicitHeight + topPadding + bottomPadding

    contentItem: Item {
        Row {
            id: row
            spacing: 2
            readonly property real segmentWidth: control.fill && control.__count > 0
                ? (control.availableWidth - (control.__count - 1) * spacing) / control.__count : -1

            Repeater {
                model: control.__count
                delegate: ComponentSegment {
                    required property int index
                    readonly property var option: control.__option(index)
                    width: row.segmentWidth >= 0 ? row.segmentWidth : implicitWidth
                    text: option.label !== undefined ? option.label : ""
                    icon.name: option.icon !== undefined ? option.icon : ""
                    enabled: !option.disabled
                    selected: control.currentIndex === index
                    intent: control.Blueprint.intent
                    onClicked: {
                        control.currentIndex = index
                        control.activated(index)
                    }
                }
            }
        }
    }

    background: Rectangle {
        radius: Tokens.radius
        color: control.__dark ? Colors.darkGray2 : Colors.lightGray5
    }
}
