// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// PageIndicator drawn like antd's Carousel dots: 16 x 3 bars, 24px wide for
// the current page, marginXXS apart on each side, opacity 0.2 / 0.75
// (hovered) / 1 (current). Carousel dots are white because they sit on
// images; Facet draws them in colorPrimary so they work on any surface.
//
//     PageIndicator { count: 5; currentIndex: 2; interactive: true }
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.PageIndicator {
    id: control

    readonly property AntToken __t: Ant.token

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    padding: __t.marginXXS
    spacing: __t.marginXXS * 2

    // QQuickPageIndicator sets a `pressed` context property on every dot,
    // which `pragma ComponentBehavior: Bound` contexts reject at run time,
    // so the dots reach `control` through the unbound context instead.
    // qmllint disable unqualified
    delegate: Rectangle {
        id: dot

        required property int index
        readonly property bool current: index === control.currentIndex

        implicitWidth: current ? 24 : 16
        implicitHeight: 3
        radius: height
        color: control.__t.colorPrimary
        opacity: current ? 1 : (control.interactive && hover.hovered ? 0.75 : 0.2)

        HoverHandler {
            id: hover
            enabled: control.interactive
        }

        Behavior on implicitWidth { NumberAnimation { duration: control.__t.motionDurationSlow } }
        Behavior on opacity { NumberAnimation { duration: control.__t.motionDurationSlow } }
    }
    // qmllint enable unqualified

    contentItem: Row {
        spacing: control.spacing

        Repeater {
            model: control.count
            delegate: control.delegate
        }
    }
}
