// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint RangeSlider: two half-width handles with the range between them
// filled in the intent color (primary when unset). Both handles show their
// values while either one is dragged.
//
//     RangeSlider { from: 0; to: 10; stepSize: 1; first.value: 2; second.value: 7 }
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.RangeSlider {
    id: control

    readonly property bool __vertical: orientation === Qt.Vertical
    readonly property int __intent: Blueprint.intent === Blueprint.NoIntent ? Blueprint.Primary : Blueprint.intent
    // Track length in pixels; handle positions are measured along it.
    readonly property real __track: (__vertical ? availableHeight : availableWidth) - 16
    readonly property bool __showLabels: first.pressed || second.pressed

    function __format(v: real): string {
        const step = String(stepSize)
        const dot = step.indexOf(".")
        return v.toFixed(stepSize > 0 && dot >= 0 ? step.length - dot - 1 : stepSize > 0 ? 0 : 2)
    }

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            first.implicitHandleWidth + leftPadding + rightPadding,
                            second.implicitHandleWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             first.implicitHandleHeight + topPadding + bottomPadding,
                             second.implicitHandleHeight + topPadding + bottomPadding)

    topPadding: __vertical ? 0 : 7
    bottomPadding: __vertical ? 0 : 7
    leftPadding: __vertical ? 7 : 0
    rightPadding: __vertical ? 7 : 0
    opacity: enabled ? 1 : 0.5

    // The start handle sits before its value, the end handle after it, so the
    // flat sides of the two halves meet when the range is empty.
    first.handle: SelectionSliderHandle {
        readonly property bool towardsStart: !control.__vertical && !control.mirrored
        implicitWidth: control.__vertical ? 16 : 8
        implicitHeight: control.__vertical ? 8 : 16
        x: control.leftPadding + (control.__vertical
                                  ? (control.availableWidth - width) / 2
                                  : 8 + control.first.visualPosition * control.__track - (control.mirrored ? 0 : width))
        y: control.topPadding + (control.__vertical
                                 ? 8 + control.first.visualPosition * control.__track
                                 : (control.availableHeight - height) / 2)
        topLeftRadius: control.__vertical ? 0 : (towardsStart ? Tokens.radius : 0)
        bottomLeftRadius: control.__vertical ? Tokens.radius : (towardsStart ? Tokens.radius : 0)
        topRightRadius: control.__vertical ? 0 : (towardsStart ? 0 : Tokens.radius)
        bottomRightRadius: control.__vertical ? Tokens.radius : (towardsStart ? 0 : Tokens.radius)
        dark: control.Blueprint.dark
        hovered: control.first.hovered
        pressed: control.first.pressed
        disabled: !control.enabled
        focusVisible: control.first.handle && control.first.handle.activeFocus && control.visualFocus
        vertical: control.__vertical
        showLabel: control.__showLabels
        labelText: control.__format(control.first.value)
    }

    second.handle: SelectionSliderHandle {
        readonly property bool towardsEnd: !control.__vertical && !control.mirrored
        implicitWidth: control.__vertical ? 16 : 8
        implicitHeight: control.__vertical ? 8 : 16
        x: control.leftPadding + (control.__vertical
                                  ? (control.availableWidth - width) / 2
                                  : 8 + control.second.visualPosition * control.__track - (control.mirrored ? width : 0))
        y: control.topPadding + (control.__vertical
                                 ? 8 + control.second.visualPosition * control.__track - height
                                 : (control.availableHeight - height) / 2)
        topLeftRadius: control.__vertical ? Tokens.radius : (towardsEnd ? 0 : Tokens.radius)
        bottomLeftRadius: control.__vertical ? 0 : (towardsEnd ? 0 : Tokens.radius)
        topRightRadius: control.__vertical ? Tokens.radius : (towardsEnd ? Tokens.radius : 0)
        bottomRightRadius: control.__vertical ? 0 : (towardsEnd ? Tokens.radius : 0)
        dark: control.Blueprint.dark
        hovered: control.second.hovered
        pressed: control.second.pressed
        disabled: !control.enabled
        focusVisible: control.second.handle && control.second.handle.activeFocus && control.visualFocus
        vertical: control.__vertical
        showLabel: control.__showLabels
        labelText: control.__format(control.second.value)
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
            readonly property real a: Math.min(control.first.visualPosition, control.second.visualPosition)
            readonly property real b: Math.max(control.first.visualPosition, control.second.visualPosition)
            x: control.__vertical ? 0 : a * parent.width
            y: control.__vertical ? a * parent.height : 0
            width: control.__vertical ? parent.width : (b - a) * parent.width
            height: control.__vertical ? (b - a) * parent.height : parent.height
            color: Tokens.intentColor(control.__intent)
        }
    }
}
