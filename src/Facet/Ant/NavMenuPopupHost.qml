// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Creates the popup of a NavMenu submenu (vertical, horizontal and collapsed
// menus) through the controller's popup component, so popups can nest
// without a type instantiating itself. Place it where the popup's top-left
// corner goes: right of the row (rightTop) or under it (bottomLeft).
import QtQuick
import Facet.Ant

Item {
    id: root

    required property NavMenuController controller
    required property var item        // the submenu, or null
    required property int level       // level of the popup to create
    property bool below: false
    property bool open: false

    width: 0
    height: 0

    // Keeps the popup loaded while it fades out.
    onOpenChanged: if (!open) unloadTimer.restart()
    Timer {
        id: unloadTimer
        interval: root.controller.token.motionDurationMid + 50
    }

    Loader {
        id: loader
        active: root.item !== null && (root.open || unloadTimer.running)
        sourceComponent: root.controller.popupComponent
    }

    Binding { target: loader.item; property: "parent"; value: root }
    Binding { target: loader.item; property: "items"; value: root.item ? (root.item.children ?? []) : [] }
    Binding { target: loader.item; property: "key"; value: root.controller.keyOf(root.item) }
    Binding { target: loader.item; property: "level"; value: root.level }
    Binding { target: loader.item; property: "below"; value: root.below }
    Binding { target: loader.item; property: "visible"; value: root.open }
}
