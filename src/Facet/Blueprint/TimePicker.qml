// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint TimePicker (@blueprintjs/datetime, spec section 38): hour, minute
// and optional second / millisecond fields in one 30px input box, with
// optional arrow buttons and an AM / PM menu.
//
//     TimePicker { onChanged: time => console.log(time.getHours(), time.getMinutes()) }
//     TimePicker { precision: "second"; showArrowButtons: true }
//     TimePicker { useAmPm: true; value: new Date(2026, 0, 1, 14, 30) }
//     TimePicker { minTime: new Date(0, 0, 0, 9, 0); maxTime: new Date(0, 0, 0, 17, 30) }
//
// `value` is a JS Date; only its time of day is shown and changed. Up / Down
// in a field steps it (wrapping at the end of the unit), Enter or leaving
// the field applies typed text; out-of-range or invalid text reverts. A field
// with invalid text shows the danger intent while it is being edited.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint
import "DateUtils.js" as DateUtils

T.Control {
    id: control

    // The time (a JS Date); null shows minTime.
    property var value: null
    // "minute", "second" or "millisecond".
    property string precision: "minute"
    property bool showArrowButtons
    property bool useAmPm
    property var minTime: null
    property var maxTime: null
    property bool selectAllOnFocus

    signal changed(var time)

    readonly property ThemeTokens __t: Tokens.of(Blueprint.dark)
    readonly property var __minTime: DateUtils.isValid(minTime) ? minTime : DateUtils.defaultMinTime()
    readonly property var __maxTime: DateUtils.isValid(maxTime) ? maxTime : DateUtils.defaultMaxTime()
    // The shown time: the value (or minTime) clamped to [minTime, maxTime].
    readonly property var __time: DateUtils.getTimeInRange(DateUtils.isValid(value) ? value : __minTime,
                                                           __minTime, __maxTime)
    readonly property bool __pm: __time.getHours() >= 12
    readonly property var __units: {
        const units = [useAmPm ? "hour12" : "hour24", "minute"]
        if (precision === "second" || precision === "millisecond")
            units.push("second")
        if (precision === "millisecond")
            units.push("ms")
        return units
    }

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    padding: 0
    font.pixelSize: Tokens.fontSize

    // --- Time math (Blueprint's timeUnit.js) --------------------------------

    function __min(unit: string): int { return unit === "hour12" ? 1 : 0 }
    function __max(unit: string): int {
        switch (unit) {
        case "hour24": return 23
        case "hour12": return 12
        case "ms": return 999
        }
        return 59
    }
    function __get(unit: string, d: var): int {
        switch (unit) {
        case "hour24": return d.getHours()
        case "hour12": return d.getHours() % 12 === 0 ? 12 : d.getHours() % 12
        case "minute": return d.getMinutes()
        case "second": return d.getSeconds()
        }
        return d.getMilliseconds()
    }
    function __text(unit: string, d: var): string {
        const v = __get(unit, d)
        if (unit === "minute" || unit === "second")
            return v < 10 ? "0" + v : String(v)
        if (unit === "ms")
            return ("00" + v).slice(-3)
        return String(v)
    }
    function __unitName(unit: string): string {
        switch (unit) {
        case "hour24":
        case "hour12": return qsTr("hours")
        case "minute": return qsTr("minutes")
        case "second": return qsTr("seconds")
        }
        return qsTr("milliseconds")
    }
    function __valid(unit: string, n: real): bool {
        return !isNaN(n) && n >= __min(unit) && n <= __max(unit)
    }

    // Sets `unit` of the time to `n` if it is valid and the result is in range.
    function setUnit(unit: string, n: real): bool {
        if (!__valid(unit, n))
            return false
        const next = new Date(__time.getTime())
        switch (unit) {
        case "hour24": next.setHours(n); break
        case "hour12": next.setHours((n === 12 ? 0 : n) + (__pm ? 12 : 0)); break
        case "minute": next.setMinutes(n); break
        case "second": next.setSeconds(n); break
        case "ms": next.setMilliseconds(n); break
        }
        if (!DateUtils.isTimeInRange(next, __minTime, __maxTime))
            return false
        __apply(next)
        return true
    }

    // Up / Down: one step, wrapping from the maximum to the minimum.
    function stepUnit(unit: string, amount: int) {
        if (!enabled)
            return
        let n = __get(unit, __time) + amount
        if (n > __max(unit))
            n = __min(unit)
        else if (n < __min(unit))
            n = __max(unit)
        setUnit(unit, n)
    }

    function __apply(next: var) {
        if (DateUtils.isSameTime(next, __time) && DateUtils.isValid(value))
            return
        // Keep the date part of the value; only the time changes.
        value = DateUtils.isValid(value) ? DateUtils.getDateTime(value, next) : next
        changed(value)
    }

    // --- Layout -------------------------------------------------------------

    component ArrowButton: Item {
        id: arrow

        property string iconName
        property bool dark
        signal clicked()

        width: 32
        height: 26

        Icon {
            anchors.centerIn: parent
            name: arrow.iconName
            color: !arrow.enabled ? Tokens.of(arrow.dark).textDisabled
                 : area.containsMouse ? Tokens.of(arrow.dark).text : Tokens.of(arrow.dark).icon
        }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: arrow.clicked()
        }
    }

    contentItem: Column {
        // Positioners follow `mirrored` exactly once, whatever set it.
        LayoutMirroring.enabled: control.mirrored
        LayoutMirroring.childrenInherit: true

        Row {
            visible: control.showArrowButtons
            leftPadding: 1
            spacing: 8
            Repeater {
                model: control.__units
                delegate: ArrowButton {
                    required property string modelData
                    iconName: "chevron-up"
                    dark: control.Blueprint.dark
                    enabled: control.enabled
                    onClicked: control.stepUnit(modelData, 1)
                    Accessible.role: Accessible.Button
                    Accessible.name: qsTr("Increase %1").arg(control.__unitName(modelData))
                }
            }
        }

        Row {
            spacing: 4

            Item {
                id: inputRow
                width: fields.width + 2
                height: 30

                // The box of all fields, drawn like a text input.
                InputBackground {
                    anchors.fill: parent
                    dark: control.Blueprint.dark
                }

                Row {
                    id: fields
                    x: 1
                    y: 1

                    Repeater {
                        model: control.__units
                        delegate: Row {
                            id: unitRow

                            required property string modelData
                            required property int index

                            Text {
                                visible: unitRow.index > 0
                                width: 8
                                height: 28
                                text: unitRow.modelData === "ms" ? "." : ":"
                                font.pixelSize: 16
                                color: control.enabled ? control.__t.textMuted : control.__t.textDisabled
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }

                            TextInput {
                                id: field

                                readonly property string unit: unitRow.modelData
                                readonly property string shownText: control.__text(unit, control.__time)
                                readonly property bool invalid: !control.__valid(unit, parseInt(text, 10))

                                // "hour24", "hour12", "minute", "second" or "ms".
                                objectName: unit
                                width: 32
                                height: 28
                                enabled: control.enabled
                                text: shownText
                                font: control.font
                                color: control.enabled ? control.__t.text : control.__t.textDisabled
                                selectionColor: Qt.rgba(125 / 255, 188 / 255, 1, 0.6)
                                selectedTextColor: color
                                horizontalAlignment: TextInput.AlignHCenter
                                verticalAlignment: TextInput.AlignVCenter
                                inputMethodHints: Qt.ImhDigitsOnly
                                validator: RegularExpressionValidator { regularExpression: /[0-9]{0,3}/ }
                                selectByMouse: true
                                activeFocusOnTab: true

                                Accessible.role: Accessible.SpinBox
                                Accessible.name: control.__unitName(unit)

                                // Typed text stays until it is applied; outside changes show at once.
                                onShownTextChanged: if (!activeFocus) text = shownText
                                onActiveFocusChanged: {
                                    if (activeFocus && control.selectAllOnFocus)
                                        selectAll()
                                }
                                onEditingFinished: {
                                    control.setUnit(unit, parseInt(text, 10))
                                    text = shownText
                                }
                                Keys.onUpPressed: {
                                    control.stepUnit(unit, 1)
                                    text = shownText
                                }
                                Keys.onDownPressed: {
                                    control.stepUnit(unit, -1)
                                    text = shownText
                                }

                                // Focus ring (1px inside + 1px outside, #215db0 in both
                                // themes) or the danger ring for invalid text.
                                Rectangle {
                                    readonly property bool danger: field.invalid && field.activeFocus
                                    readonly property color ringColor: danger
                                        ? Tokens.alpha(Tokens.intentRingColor(Blueprint.Danger, control.Blueprint.dark), 0.752)
                                        : Tokens.alpha(Colors.blue2, 0.752)
                                    readonly property real outer: danger ? 2 : 1
                                    anchors.fill: parent
                                    anchors.margins: -outer
                                    radius: Tokens.radius + outer
                                    color: "transparent"
                                    border.width: outer
                                    border.color: ringColor
                                    opacity: field.activeFocus || field.invalid ? 1 : 0
                                    Behavior on opacity {
                                        NumberAnimation { duration: Tokens.transitionDuration; easing.type: Easing.Bezier; easing.bezierCurve: Tokens.easeCurve }
                                    }
                                    Rectangle {
                                        x: parent.outer
                                        y: parent.outer
                                        width: field.width
                                        height: field.height
                                        radius: Tokens.radius
                                        color: "transparent"
                                        border.width: 1
                                        border.color: field.invalid && !field.activeFocus
                                                      ? Tokens.intentRingColor(Blueprint.Danger, control.Blueprint.dark)
                                                      : parent.ringColor
                                    }
                                }
                            }
                        }
                    }
                }
            }

            ComboBox {
                visible: control.useAmPm
                enabled: control.enabled
                model: [qsTr("AM"), qsTr("PM")]
                currentIndex: control.__pm ? 1 : 0
                onActivated: index => {
                    const toPm = index === 1
                    if (toPm === control.__pm)
                        return
                    const h = control.__time.getHours() % 12 + (toPm ? 12 : 0)
                    control.setUnit("hour24", h)
                }
                Accessible.name: qsTr("AM / PM")
            }
        }

        Row {
            visible: control.showArrowButtons
            leftPadding: 1
            spacing: 8
            Repeater {
                model: control.__units
                delegate: ArrowButton {
                    required property string modelData
                    iconName: "chevron-down"
                    dark: control.Blueprint.dark
                    enabled: control.enabled
                    onClicked: control.stepUnit(modelData, -1)
                    Accessible.role: Accessible.Button
                    Accessible.name: qsTr("Decrease %1").arg(control.__unitName(modelData))
                }
            }
        }
    }
}
