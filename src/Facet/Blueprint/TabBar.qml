// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint Tabs (spec section 11): text tabs 20px apart, no background, and
// a 3px indicator under the selected tab that slides in 200 ms.
// Blueprint.size: Blueprint.Large gives 40px tabs with 16px text.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.TabBar {
    id: control

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    spacing: 20
    padding: 0
    font.pixelSize: Tokens.fontSizeFor(Blueprint.size)

    contentItem: ListView {
        id: list
        implicitWidth: contentWidth
        implicitHeight: Tokens.controlHeight(control.Blueprint.size)
        model: control.contentModel
        currentIndex: control.currentIndex
        spacing: control.spacing
        orientation: ListView.Horizontal
        boundsBehavior: Flickable.StopAtBounds
        flickableDirection: Flickable.AutoFlickIfNeeded
        snapMode: ListView.SnapToItem
        highlightFollowsCurrentItem: false
        highlightRangeMode: ListView.ApplyRange
        preferredHighlightBegin: 40
        preferredHighlightEnd: width - 40

        highlight: Item {
            z: 2
            x: list.currentItem ? list.currentItem.x : 0
            width: list.currentItem ? list.currentItem.width : 0
            height: list.height
            visible: list.currentItem !== null
            Behavior on x {
                NumberAnimation { duration: Tokens.layoutTransitionDuration; easing.type: Easing.Bezier; easing.bezierCurve: Tokens.easeCurve }
            }
            Behavior on width {
                NumberAnimation { duration: Tokens.layoutTransitionDuration; easing.type: Easing.Bezier; easing.bezierCurve: Tokens.easeCurve }
            }
            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: 3
                color: Tokens.of(control.Blueprint.dark).link
            }
        }
    }

    background: Item { }
}
