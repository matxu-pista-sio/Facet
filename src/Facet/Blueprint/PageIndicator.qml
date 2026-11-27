// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// PageIndicator with Blueprint colors: muted dots, the current page in the
// intent color (primary when unset).
//
//     PageIndicator { count: view.count; currentIndex: view.currentIndex; interactive: true }
//
// No `pragma ComponentBehavior: Bound` here: PageIndicator reports the pressed
// dot through a `pressed` context property, which bound components cannot
// receive (Qt's Basic style does the same).
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.PageIndicator {
    id: control

    readonly property int __intent: Blueprint.intent === Blueprint.NoIntent ? Blueprint.Primary : Blueprint.intent

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    padding: 6
    spacing: 8

    // qmllint disable unqualified
    delegate: Rectangle {
        id: dot
        required property int index

        implicitWidth: 8
        implicitHeight: 8
        radius: width / 2
        color: dot.index === control.currentIndex
               ? Tokens.intentColor(control.__intent)
               : Tokens.alpha(Colors.gray3, pressed ? 0.8 : control.interactive && dotHover.hovered ? 0.6 : 0.4)
        opacity: control.enabled ? 1 : 0.5

        HoverHandler { id: dotHover; enabled: control.interactive }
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
