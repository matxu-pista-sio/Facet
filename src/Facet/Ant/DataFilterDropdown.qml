// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The antd Table filter dropdown (table/style/filter.js): a filterDropdownBg
// (colorBgContainer) panel at least 120px wide with borderRadius and
// boxShadowSecondary, opening below its trigger's right edge (bottomRight,
// marginXXS away) with antd's dropdown "slide-up" motion. It lists the
// column's filters as dropdown menu rows (32px, padding 5 12,
// borderRadiusSM, paddingXXS around the list, at most 264px) with a
// checkbox, or a radio when `multiple` is false, and the label paddingXS
// after it; selected rows are controlItemBgActive (radio labels colorPrimary).
// Below a colorBorderSecondary line (padding paddingXS - lineWidth,
// paddingXS), Reset (a small link button, disabled while nothing is
// selected) clears the selection and OK (small primary) applies it and
// closes; closing the dropdown any other way applies it too (antd's
// filterOnClose).
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.Popup {
    id: control

    // [{ text, value }]
    property var filters: []
    // Checkboxes (true) or radios (antd filterMultiple).
    property bool multiple: true
    // The applied values; the selection starts from them on every open.
    property var values: []
    property var selection: []

    // The selection to apply (emitted only when it changed).
    signal confirmed(var values)

    readonly property AntToken __t: Ant.token
    // Vertical scale animated by the enter / exit transitions.
    property real __slide: 1
    readonly property real __itemHeight: __t.controlHeight

    function isSelected(value: var): bool {
        return control.selection.some(v => v === value)
    }
    function toggle(value: var) {
        if (!control.multiple)
            control.selection = [value]
        else if (control.isSelected(value))
            control.selection = control.selection.filter(v => v !== value)
        else
            control.selection = control.selection.concat([value])
    }
    function reset() {
        control.selection = []
    }
    function apply() {
        const a = control.selection
        const b = control.values || []
        const same = a.length === b.length && a.every(v => b.indexOf(v) >= 0)
        if (!same)
            control.confirmed(a.slice())
    }

    // bottomRight: the right edges line up (the left ones in right-to-left layouts).
    x: parent ? (parent.LayoutMirroring.enabled ? 0 : parent.width - width) : 0
    y: parent ? parent.height + __t.marginXXS : 0
    margins: 0
    padding: 0
    focus: true

    implicitWidth: Math.max(120, list.implicitWidth)
    implicitHeight: list.implicitHeight + buttons.implicitHeight

    // Popups attach to their window's Ant object, so a seed set on an item
    // (theme, primary color, ...) would not reach them. Follow the item the
    // popup belongs to instead; a binding on the popup itself still wins.
    Ant.theme: parent ? parent.Ant.theme : Ant.System
    Ant.compact: parent ? parent.Ant.compact : false
    Ant.primaryColor: parent ? parent.Ant.primaryColor : Colors.blue[5]
    Ant.borderRadius: parent ? parent.Ant.borderRadius : 6
    Ant.infoColor: parent ? parent.Ant.infoColor : "#1677ff"
    Ant.successColor: parent ? parent.Ant.successColor : "#52c41a"
    Ant.warningColor: parent ? parent.Ant.warningColor : "#faad14"
    Ant.errorColor: parent ? parent.Ant.errorColor : "#ff4d4f"
    Ant.fontSize: parent ? parent.Ant.fontSize : 14
    Ant.controlHeight: parent ? parent.Ant.controlHeight : 32
    Ant.size: Ant.Middle
    Ant.wave: parent ? parent.Ant.wave : true

    onAboutToShow: selection = (values || []).slice()
    onClosed: apply()

    contentItem: Item {
        implicitWidth: control.implicitWidth
        implicitHeight: control.implicitHeight
        transform: Scale { yScale: control.__slide }

        ListView {
            id: list
            width: parent.width
            implicitWidth: {
                let w = 0
                for (const f of control.filters || [])
                    w = Math.max(w, metrics.advanceWidth(String(f.text ?? f.value ?? "")))
                return Math.ceil(w) + 2 * control.__t.paddingSM + control.__t.controlInteractiveSize
                       + control.__t.paddingXS + 2 * control.__t.paddingXXS
            }
            implicitHeight: Math.min(contentHeight + topMargin + bottomMargin, 264)
            height: implicitHeight
            topMargin: control.__t.paddingXXS
            bottomMargin: control.__t.paddingXXS
            leftMargin: control.__t.paddingXXS
            rightMargin: control.__t.paddingXXS
            clip: interactive
            interactive: contentHeight + topMargin + bottomMargin > 264
            boundsBehavior: Flickable.StopAtBounds
            model: control.filters

            FontMetrics {
                id: metrics
                font.pixelSize: control.__t.fontSize
            }

            delegate: T.AbstractButton {
                id: option
                required property var modelData
                objectName: "filterOption:" + text
                readonly property var value: modelData.value
                readonly property bool selected: control.isSelected(value)

                width: ListView.view.width - ListView.view.leftMargin - ListView.view.rightMargin
                height: control.__itemHeight
                hoverEnabled: true
                focusPolicy: Qt.NoFocus
                text: String(modelData.text ?? modelData.value ?? "")

                Accessible.role: control.multiple ? Accessible.CheckBox : Accessible.RadioButton
                Accessible.checkable: true
                Accessible.checked: selected

                onClicked: control.toggle(value)

                background: Rectangle {
                    radius: control.__t.borderRadiusSM
                    color: option.selected ? (option.hovered ? control.__t.controlItemBgActiveHover : control.__t.controlItemBgActive)
                         : option.hovered ? control.__t.controlItemBgHover : "transparent"
                    Behavior on color {
                        ColorAnimation { duration: control.__t.motionDurationMid }
                    }
                }

                contentItem: Item {
                    SelectionCheckIndicator {
                        visible: control.multiple
                        x: option.mirrored ? option.width - width - control.__t.paddingSM : control.__t.paddingSM
                        anchors.verticalCenter: parent.verticalCenter
                        token: control.__t
                        checkState: option.selected ? Qt.Checked : Qt.Unchecked
                        hovered: option.hovered
                    }
                    SelectionRadioIndicator {
                        visible: !control.multiple
                        x: option.mirrored ? option.width - width - control.__t.paddingSM : control.__t.paddingSM
                        anchors.verticalCenter: parent.verticalCenter
                        token: control.__t
                        checked: option.selected
                        hovered: option.hovered
                    }
                    Text {
                        readonly property real __start: control.__t.paddingSM + control.__t.controlInteractiveSize
                                                        + control.__t.paddingXS
                        x: option.mirrored ? control.__t.paddingSM : __start
                        width: option.width - __start - control.__t.paddingSM
                        height: parent.height
                        verticalAlignment: Text.AlignVCenter
                        text: option.text
                        elide: Text.ElideRight
                        font.pixelSize: control.__t.fontSize
                        // antd keeps checkbox labels colorText; radio labels follow the selected row.
                        color: !control.multiple && option.selected ? control.__t.colorPrimary : control.__t.colorText
                    }
                }
            }
        }

        // Reset / OK, under a colorBorderSecondary line.
        Item {
            id: buttons
            y: list.height
            width: parent.width
            implicitHeight: control.__t.lineWidth + 2 * (control.__t.paddingXS - control.__t.lineWidth)
                            + control.__t.controlHeightSM
            height: implicitHeight

            Rectangle {
                width: parent.width
                height: control.__t.lineWidth
                color: control.__t.colorBorderSecondary
            }
            Button {
                x: control.mirrored ? parent.width - width - control.__t.paddingXS : control.__t.paddingXS
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: control.__t.lineWidth / 2
                objectName: "filterReset"
                text: qsTr("Reset")
                enabled: control.selection.length > 0
                Ant.type: Ant.Link
                Ant.size: Ant.Small
                onClicked: control.reset()
            }
            Button {
                x: control.mirrored ? control.__t.paddingXS : parent.width - width - control.__t.paddingXS
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: control.__t.lineWidth / 2
                objectName: "filterOk"
                text: qsTr("OK")
                Ant.type: Ant.Primary
                Ant.size: Ant.Small
                onClicked: control.close()
            }
        }
    }

    enter: Transition {
        NumberAnimation { property: "__slide"; from: 0.8; to: 1; duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseOutQuint }
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseOutQuint }
    }
    exit: Transition {
        NumberAnimation { property: "__slide"; from: 1; to: 0.8; duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseInQuint }
        NumberAnimation { property: "opacity"; from: 1; to: 0; duration: control.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: control.__t.motionEaseInQuint }
    }

    background: OverlaySurface {
        color: control.__t.colorBgContainer
        radius: control.__t.borderRadius
        layers: control.__t.boxShadowSecondary
        transform: Scale { yScale: control.__slide }
    }
}
