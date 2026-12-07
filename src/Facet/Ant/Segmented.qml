// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Segmented: pick one of a few options.
//
//     Segmented { model: ["Daily", "Weekly", "Monthly"] }
//     Segmented {
//         model: [ { label: "List", icon: "BarsOutlined", value: "list" },
//                  { label: "Kanban", icon: "AppstoreOutlined", value: "kanban" },
//                  { label: "Disabled", disabled: true } ]
//         currentIndex: 1
//         onActivated: index => console.log(currentValue)
//     }
//     Segmented { model: ["A", "B"]; block: true; Ant.size: Ant.Large; Ant.shape: Ant.Round }
//
// A colorBgLayout track with 2px padding; the selected item is a
// colorBgElevated thumb with boxShadowTertiary that slides over
// motionDurationSlow. Sizes follow controlHeight (28 / 20 / 36px items);
// `block` stretches the items to the full width, `vertical` stacks them.
// Keyboard: left/right (up/down when vertical) move the selection.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.Control {
    id: root

    property var model: []
    property int currentIndex: 0
    property bool block: false
    property bool vertical: false
    readonly property var currentValue: currentIndex >= 0 && currentIndex < __options.length
                                        ? __options[currentIndex].value : undefined

    signal activated(int index)

    readonly property AntToken __t: Ant.token
    readonly property var __options: (model || []).map(o => (typeof o === "object" && o !== null)
        ? { label: o.label !== undefined ? String(o.label) : "", icon: o.icon || "",
            value: o.value !== undefined ? o.value : o.label, disabled: !!o.disabled }
        : { label: String(o), icon: "", value: o, disabled: false })
    readonly property bool __small: Ant.size === Ant.Small
    readonly property bool __large: Ant.size === Ant.Large
    readonly property bool __round: Ant.shape === Ant.Round
    readonly property real __pad: __t.lineWidthBold
    readonly property real __itemHeight: (__small ? __t.controlHeightSM : __large ? __t.controlHeightLG : __t.controlHeight) - 2 * __pad
    readonly property real __itemPadding: (__small ? __t.controlPaddingHorizontalSM : __t.controlPaddingHorizontal) - __t.lineWidth
    readonly property real __trackRadius: __round ? __itemHeight : __small ? __t.borderRadiusSM : __large ? __t.borderRadiusLG : __t.borderRadius
    readonly property real __itemRadius: __round ? __itemHeight : __small ? __t.borderRadiusXS : __large ? __t.borderRadius : __t.borderRadiusSM

    function __step(delta: int) {
        let i = currentIndex
        for (let n = 0; n < __options.length; ++n) {
            i = (i + delta + __options.length) % __options.length
            if (!__options[i].disabled) {
                currentIndex = i
                activated(i)
                return
            }
        }
    }

    implicitWidth: implicitContentWidth + leftPadding + rightPadding
    implicitHeight: implicitContentHeight + topPadding + bottomPadding
    padding: __pad
    focusPolicy: Qt.StrongFocus
    font.pixelSize: __large ? __t.fontSizeLG : __t.fontSize

    Keys.onLeftPressed: event => { if (!vertical) { __step(mirrored ? 1 : -1); event.accepted = true } }
    Keys.onRightPressed: event => { if (!vertical) { __step(mirrored ? -1 : 1); event.accepted = true } }
    Keys.onUpPressed: event => { if (vertical) { __step(-1); event.accepted = true } }
    Keys.onDownPressed: event => { if (vertical) { __step(1); event.accepted = true } }

    background: Rectangle {
        radius: root.__trackRadius
        color: root.__t.colorBgLayout
    }

    contentItem: Item {
        id: content

        // Items share the width equally with `block`; otherwise each takes
        // its label width (vertical items all take the widest one).
        readonly property real widest: {
            let w = 0
            for (let i = 0; i < repeater.count; ++i) {
                const it = repeater.itemAt(i) as SegmentItem
                if (it)
                    w = Math.max(w, it.naturalWidth)
            }
            return w
        }

        implicitWidth: root.vertical ? widest : layout.implicitWidth
        implicitHeight: root.vertical ? root.__options.length * root.__itemHeight : root.__itemHeight

        // The thumb under the selected item.
        Item {
            id: thumb
            readonly property SegmentItem target: repeater.count > root.currentIndex && root.currentIndex >= 0
                                                  ? repeater.itemAt(root.currentIndex) as SegmentItem : null
            visible: target !== null
            x: target ? target.x : 0
            y: target ? target.y : 0
            width: target ? target.width : 0
            height: target ? target.height : 0

            Behavior on x { NumberAnimation { duration: root.__t.motionDurationSlow; easing.type: Easing.Bezier; easing.bezierCurve: root.__t.motionEaseInOut } }
            Behavior on y { NumberAnimation { duration: root.__t.motionDurationSlow; easing.type: Easing.Bezier; easing.bezierCurve: root.__t.motionEaseInOut } }
            Behavior on width { NumberAnimation { duration: root.__t.motionDurationSlow; easing.type: Easing.Bezier; easing.bezierCurve: root.__t.motionEaseInOut } }

            BoxShadow {
                anchors.fill: parent
                layers: root.__t.boxShadowTertiary
                radius: root.__itemRadius
            }
            Rectangle {
                anchors.fill: parent
                radius: root.__itemRadius
                color: root.__t.colorBgElevated
            }
        }

        Grid {
            id: layout
            columns: root.vertical ? 1 : Math.max(1, root.__options.length)
            layoutDirection: root.mirrored ? Qt.RightToLeft : Qt.LeftToRight

            Repeater {
                id: repeater
                model: root.__options
                delegate: SegmentItem {
                    width: root.block && !root.vertical ? content.width / Math.max(1, root.__options.length)
                         : root.vertical ? Math.max(content.width, naturalWidth) : naturalWidth
                }
            }
        }
    }

    component SegmentItem: Item {
        id: item

        required property int index
        required property var modelData
        readonly property bool selected: index === root.currentIndex
        readonly property bool disabled: modelData.disabled || !root.enabled
        readonly property bool hovered: area.containsMouse && !disabled
        readonly property real naturalWidth: label.implicitWidth + (icon.visible ? icon.width + (label.text.length > 0 ? root.__t.marginSM / 2 : 0) : 0)
                                             + 2 * root.__itemPadding

        height: root.__itemHeight

        // Hover / pressed fill (antd's item ::after).
        Rectangle {
            anchors.fill: parent
            radius: root.__itemRadius
            color: area.pressed ? root.__t.colorFill : root.__t.colorFillSecondary
            opacity: !item.selected && item.hovered ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: root.__t.motionDurationMid } }
        }

        Row {
            anchors.centerIn: parent
            spacing: label.text.length > 0 ? root.__t.marginSM / 2 : 0
            layoutDirection: root.mirrored ? Qt.RightToLeft : Qt.LeftToRight

            Icon {
                id: icon
                visible: item.modelData.icon.length > 0
                anchors.verticalCenter: parent.verticalCenter
                name: item.modelData.icon
                size: root.font.pixelSize
                color: label.color
            }
            Text {
                id: label
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, item.width - 2 * root.__itemPadding - (icon.visible ? icon.width + parent.spacing : 0))
                text: item.modelData.label
                font: root.font
                elide: Text.ElideRight
                color: item.disabled ? root.__t.colorTextDisabled
                     : item.selected || item.hovered ? root.__t.colorText : root.__t.colorTextLabel
                Behavior on color { ColorAnimation { duration: root.__t.motionDurationMid } }
            }
        }

        FocusOutline {
            visible: root.visualFocus && item.selected
            targetRadius: root.__itemRadius
            lineWidth: root.__t.lineWidthFocus
            border.color: root.__t.colorPrimaryBorder
        }

        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            enabled: !item.disabled
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.forceActiveFocus(Qt.MouseFocusReason)
                if (root.currentIndex !== item.index) {
                    root.currentIndex = item.index
                    root.activated(item.index)
                }
            }
        }
    }
}
