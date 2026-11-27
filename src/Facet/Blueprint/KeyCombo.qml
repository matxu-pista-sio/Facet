// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint KeyComboTag: shows a keyboard shortcut as keys.
//
//     KeyCombo { combo: "mod+s" }          // cmd on macOS, ctrl elsewhere
//     KeyCombo { combo: "shift+alt+enter"; minimal: true }
//
// As in Blueprint, modifier keys get icons on macOS only; enter, delete and
// the arrow keys get icons everywhere. Spec section 33.
import QtQuick
import Facet.Blueprint

Row {
    id: root

    property string combo
    // Icons and key names only, without the key boxes.
    property bool minimal

    readonly property bool __mac: Qt.platform.os === "osx" || Qt.platform.os === "macos" || Qt.platform.os === "ios"
    readonly property var __keys: combo.split("+").map(k => k.trim()).filter(k => k.length > 0).map(k => {
        const lower = k.toLowerCase()
        if (lower === "mod")
            return __mac ? "cmd" : "ctrl"
        return k
    })

    function __icon(key: string): string {
        const k = key.toLowerCase()
        const macOnly = { alt: "key-option", cmd: "key-command", meta: "key-command",
                          ctrl: "key-control", shift: "key-shift" }
        const always = { arrowdown: "arrow-down", arrowleft: "arrow-left", arrowright: "arrow-right",
                         arrowup: "arrow-up", down: "arrow-down", left: "arrow-left", right: "arrow-right",
                         up: "arrow-up", "delete": "key-delete", enter: "key-enter" }
        if (always[k] !== undefined)
            return always[k]
        if (__mac && macOnly[k] !== undefined)
            return macOnly[k]
        return ""
    }
    function __label(key: string): string {
        const aliases = { arrowdown: "down", arrowleft: "left", arrowright: "right", arrowup: "up" }
        const k = key.toLowerCase()
        if (aliases[k] !== undefined)
            return aliases[k]
        return key.length === 1 ? key.toUpperCase() : key
    }

    spacing: minimal ? 0 : 4

    Repeater {
        model: root.__keys
        delegate: ComponentKey {
            required property string modelData
            required property int index
            anchors.verticalCenter: parent.verticalCenter
            icon: root.__icon(modelData)
            text: root.minimal && icon.length > 0 ? ""
                : root.__label(modelData) + (root.minimal && index < root.__keys.length - 1 ? " + " : "")
            minimal: root.minimal
        }
    }
}
