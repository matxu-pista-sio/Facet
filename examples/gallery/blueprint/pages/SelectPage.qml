// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Facet.Blueprint
import Facet.Gallery

GalleryPage {
    id: page
    title: "Select"
    description: "Select, Suggest, MultiSelect and Omnibar from @blueprintjs/select, and TagInput."

    Example {
        title: "TagInput"
        description: "Type and press Enter (or paste comma-separated text) to add tags. With the cursor at the "
                   + "start, Backspace selects then removes the last tag and the arrow keys move between tags."
        flow.width: page.width - 104

        ColumnLayout {
            width: 360
            spacing: 12
            TagInput {
                id: people
                Layout.fillWidth: true
                leftIcon: "user"
                placeholderText: "Separate values with commas…"
                values: ["Alpha", "Beta", "Gamma"]
                rightElement: Button {
                    icon.name: "cross"
                    visible: people.values.length > 0
                    onClicked: people.clear()
                }
            }
            TagInput {
                Layout.fillWidth: true
                placeholderText: "Separate values with commas…"
            }
            TagInput {
                Layout.fillWidth: true
                values: ["Alpha", "Beta"]
                tagIntent: Blueprint.Primary
                tagMinimal: true
                Blueprint.intent: Blueprint.Primary
            }
            TagInput {
                Layout.fillWidth: true
                values: ["Alpha"]
                placeholderText: "Disabled"
                enabled: false
            }
        }

        ColumnLayout {
            width: 360
            spacing: 12
            TagInput {
                id: large
                Layout.fillWidth: true
                leftIcon: "user"
                values: ["Alpha", "Beta"]
                Blueprint.size: Blueprint.Large
                rightElement: Button { icon.name: "cross"; onClicked: large.clear() }
            }
            TagInput {
                Layout.fillWidth: true
                leftIcon: "tag"
                values: ["Rock", "Jazz", "Blues", "Classical", "Electronic", "Hip hop"]
                tagRound: true
                tagProps: (value, index) => ({ intent: [Blueprint.Primary, Blueprint.Success, Blueprint.Warning,
                                                        Blueprint.Danger, Blueprint.NoIntent][index % 5],
                                               minimal: index % 2 === 1 })
            }
        }
    }
}
