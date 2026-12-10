// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// StackView with Blueprint PanelStack2's motion (spec section 40): a pushed
// page slides in from the end edge while fading in, and the page below moves
// half a width toward the start edge while fading out; popping reverses it.
// 400 ms, CSS `ease`. Replacing animates like pushing.
//
//     StackView { initialItem: homePage }
//
// PanelStack adds Blueprint's panel header (back button and title).
import QtQuick
import QtQuick.Templates as T

T.StackView {
    id: control

    // CSS `ease`: cubic-bezier(0.25, 0.1, 0.25, 1).
    readonly property list<real> __ease: [0.25, 0.1, 0.25, 1, 1, 1]
    readonly property int __duration: 400
    readonly property real __dir: mirrored ? -1 : 1

    pushEnter: Transition {
        XAnimator { from: control.__dir * control.width; to: 0; duration: control.__duration; easing.type: Easing.Bezier; easing.bezierCurve: control.__ease }
        OpacityAnimator { from: 0; to: 1; duration: control.__duration; easing.type: Easing.Bezier; easing.bezierCurve: control.__ease }
    }
    pushExit: Transition {
        XAnimator { from: 0; to: -control.__dir * control.width / 2; duration: control.__duration; easing.type: Easing.Bezier; easing.bezierCurve: control.__ease }
        OpacityAnimator { from: 1; to: 0; duration: control.__duration; easing.type: Easing.Bezier; easing.bezierCurve: control.__ease }
    }
    popEnter: Transition {
        XAnimator { from: -control.__dir * control.width / 2; to: 0; duration: control.__duration; easing.type: Easing.Bezier; easing.bezierCurve: control.__ease }
        OpacityAnimator { from: 0; to: 1; duration: control.__duration; easing.type: Easing.Bezier; easing.bezierCurve: control.__ease }
    }
    popExit: Transition {
        XAnimator { from: 0; to: control.__dir * control.width; duration: control.__duration; easing.type: Easing.Bezier; easing.bezierCurve: control.__ease }
        OpacityAnimator { from: 1; to: 0; duration: control.__duration; easing.type: Easing.Bezier; easing.bezierCurve: control.__ease }
    }
    replaceEnter: Transition {
        XAnimator { from: control.__dir * control.width; to: 0; duration: control.__duration; easing.type: Easing.Bezier; easing.bezierCurve: control.__ease }
        OpacityAnimator { from: 0; to: 1; duration: control.__duration; easing.type: Easing.Bezier; easing.bezierCurve: control.__ease }
    }
    replaceExit: Transition {
        XAnimator { from: 0; to: -control.__dir * control.width / 2; duration: control.__duration; easing.type: Easing.Bezier; easing.bezierCurve: control.__ease }
        OpacityAnimator { from: 1; to: 0; duration: control.__duration; easing.type: Easing.Bezier; easing.bezierCurve: control.__ease }
    }
}
