// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint's hotkeys dialog (HotkeysDialog2): an app's keyboard shortcuts
// grouped under headings, each a label and its KeyCombo (spec section 40).
//
//     HotkeysDialog {
//         id: hotkeysDialog
//         anchors.centerIn: Overlay.overlay
//         hotkeys: [
//             { combo: "shift+?", label: "Show keyboard shortcuts", global: true },
//             { combo: "mod+k", label: "Search", global: true },
//             { combo: "mod+s", label: "Save", group: "Editor" },
//             { combo: "mod+shift+z", label: "Redo", group: "Editor" }
//         ]
//     }
//     Shortcut { sequence: "?"; onActivated: hotkeysDialog.open() }
//
// Hotkeys are { combo, label, group, global }; global ones without a group go
// under globalGroupName. As in Blueprint, global groups come first and groups
// are sorted by name; hotkeys keep their order inside a group. It is a
// Dialog: 500px wide, titled "Keyboard shortcuts", modal by default.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

Dialog {
    id: control

    property var hotkeys: []
    property string globalGroupName: qsTr("Global")

    // [{ name, global, hotkeys: [{ combo, label }] }]
    readonly property var groups: {
        const byName = new Map()
        for (const hotkey of control.hotkeys) {
            const name = hotkey.group ?? (hotkey.global ? control.globalGroupName : "")
            if (!byName.has(name))
                byName.set(name, { name: name, global: !!hotkey.global, hotkeys: [] })
            byName.get(name).hotkeys.push({ combo: hotkey.combo ?? "", label: hotkey.label ?? "" })
        }
        const list = Array.from(byName.values())
        // Stable: global groups first, then by name.
        return list.map((g, i) => ({ g: g, i: i }))
            .sort((a, b) => (a.g.global !== b.g.global) ? (a.g.global ? -1 : 1)
                          : (a.g.name.localeCompare(b.g.name) || a.i - b.i))
            .map(e => e.g)
    }

    title: qsTr("Keyboard shortcuts")
    modal: true
    padding: 0

    contentItem: Flickable {
        // The rows take the dialog's width (500px by default).
        implicitWidth: 500
        implicitHeight: column.implicitHeight
        contentWidth: width
        contentHeight: column.implicitHeight
        clip: contentHeight > height
        boundsBehavior: Flickable.StopAtBounds

        Column {
            id: column
            width: parent.width
            padding: 30

            Repeater {
                model: control.groups
                delegate: Column {
                    id: group
                    required property var modelData
                    required property int index
                    width: column.width - 2 * column.padding
                    topPadding: index > 0 ? 40 : 0
                    // 8px between rows, 20px under the heading.
                    spacing: 8

                    Heading {
                        visible: text.length > 0
                        level: 4
                        text: group.modelData.name
                        bottomPadding: 12
                    }
                    Repeater {
                        model: group.modelData.hotkeys
                        delegate: Item {
                            id: row
                            required property var modelData
                            width: group.width
                            height: 24

                            Label {
                                anchors.left: parent.left
                                anchors.right: keys.left
                                anchors.rightMargin: 8
                                anchors.verticalCenter: parent.verticalCenter
                                text: row.modelData.label
                                elide: Text.ElideRight
                            }
                            KeyCombo {
                                id: keys
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                combo: row.modelData.combo
                            }
                        }
                    }
                }
            }
        }
    }
}
