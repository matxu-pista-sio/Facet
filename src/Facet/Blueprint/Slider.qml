// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint Slider: a 6px track, the filled part in the intent color (primary
// when unset) and a 16px square handle that shows its value while dragged.
//
//     Slider { from: 0; to: 10; stepSize: 1; value: 6 }
//     Slider { orientation: Qt.Vertical; Blueprint.intent: Blueprint.Success }
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.Slider {
    id: control

    readonly property bool __vertical: orientation === Qt.Vertical
    readonly property int __intent: Blueprint.intent === Blueprint.NoIntent ? Blueprint.Primary : Blueprint.intent

    // Text shown in the handle label: the value with as many decimals as stepSize.
    function __format(v: real): string {
        const step = String(stepSize)
        const dot = step.indexOf(".")
        return v.toFixed(stepSize > 0 && dot >= 0 ? step.length - dot - 1 : stepSize > 0 ? 0 : 2)
    }

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitHandleWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitHandleHeight + topPadding + bottomPadding)

    // 30px tall (horizontal), the same height as buttons and inputs.
    topPadding: __vertical ? 0 : 7
    bottomPadding: __vertical ? 0 : 7
    leftPadding: __vertical ? 7 : 0
    rightPadding: __vertical ? 7 : 0
    opacity: enabled ? 1 : 0.5

    handle: SelectionSliderHandle {
        x: control.leftPadding + (control.__vertical
                                  ? (control.availableWidth - width) / 2
                                  : control.visualPosition * (control.availableWidth - width))
        y: control.topPadding + (control.__vertical
                                 ? control.visualPosition * (control.availableHeight - height)
                                 : (control.availableHeight - height) / 2)
        dark: control.Blueprint.dark
        hovered: control.hovered
        pressed: control.pressed
        disabled: !control.enabled
        focusVisible: control.visualFocus
        vertical: control.__vertical
        showLabel: control.pressed
        labelText: control.__format(control.value)
    }

    background: Item {
        implicitWidth: control.__vertical ? 16 : 150
        implicitHeight: control.__vertical ? 150 : 16
        x: control.leftPadding + (control.__vertical ? (control.availableWidth - width) / 2 : 8)
        y: control.topPadding + (control.__vertical ? 8 : (control.availableHeight - height) / 2)
        width: control.__vertical ? 6 : control.availableWidth - 16
        height: control.__vertical ? control.availableHeight - 16 : 6

        Rectangle {
            anchors.fill: parent
            radius: Tokens.radius
            color: Tokens.of(control.Blueprint.dark).track
        }
        Rectangle {
            // The fill starts at the minimum: left, right when mirrored, bottom when vertical.
            x: !control.__vertical && control.mirrored ? control.visualPosition * parent.width : 0
            y: control.__vertical ? control.visualPosition * parent.height : 0
            width: control.__vertical ? parent.width
                 : control.mirrored ? parent.width - x : control.visualPosition * parent.width
            height: control.__vertical ? parent.height - y : parent.height
            radius: Tokens.radius
            color: Tokens.intentColor(control.__intent)
        }
    }
}
