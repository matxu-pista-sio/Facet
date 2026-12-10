// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Facet.Blueprint
import Facet.Gallery

GalleryPage {
    id: page
    title: "Components"
    description: "Blueprint components that Qt Quick Controls does not have: Tag, CompoundTag, Callout, Card, "
               + "CardList, control cards, Section, NonIdealState, EntityTitle, Skeleton, KeyCombo, Heading, Code "
               + "and Divider."

    readonly property var intents: [
        { name: "Default", value: Blueprint.NoIntent },
        { name: "Primary", value: Blueprint.Primary },
        { name: "Success", value: Blueprint.Success },
        { name: "Warning", value: Blueprint.Warning },
        { name: "Danger", value: Blueprint.Danger }
    ]

    Example {
        title: "Tag"
        flow.width: page.width - 104
        ColumnLayout {
            spacing: 12
            Row {
                spacing: 8
                Repeater {
                    model: page.intents
                    delegate: Tag { required property var modelData; text: modelData.name; Blueprint.intent: modelData.value }
                }
            }
            Row {
                spacing: 8
                Repeater {
                    model: page.intents
                    delegate: Tag {
                        required property var modelData
                        text: modelData.name
                        Blueprint.intent: modelData.value
                        Blueprint.variant: Blueprint.Minimal
                    }
                }
            }
            Row {
                spacing: 8
                Tag { text: "Icon"; icon.name: "tag" }
                Tag { text: "Removable"; removable: true; Blueprint.intent: Blueprint.Primary }
                Tag { text: "Round"; round: true; Blueprint.intent: Blueprint.Success }
                Tag { text: "Interactive"; interactive: true; Blueprint.variant: Blueprint.Minimal; icon.name: "star" }
                Tag { text: "Right icon"; Blueprint.rightIcon: "caret-down"; Blueprint.variant: Blueprint.Minimal }
                Tag { text: "Large"; Blueprint.size: Blueprint.Large; icon.name: "geolocation"; removable: true }
                Tag { text: "Large minimal"; Blueprint.size: Blueprint.Large; Blueprint.variant: Blueprint.Minimal; Blueprint.intent: Blueprint.Danger }
            }
        }
    }

    Example {
        title: "CompoundTag"
        description: "A tag in two parts: a darker left part and the value on the right."
        flow.width: page.width - 104
        ColumnLayout {
            spacing: 12
            Row {
                spacing: 8
                Repeater {
                    model: page.intents
                    delegate: CompoundTag {
                        required property var modelData
                        leftText: "Intent"
                        text: modelData.name
                        Blueprint.intent: modelData.value
                    }
                }
            }
            Row {
                spacing: 8
                Repeater {
                    model: page.intents
                    delegate: CompoundTag {
                        required property var modelData
                        leftText: "Minimal"
                        text: modelData.name
                        Blueprint.intent: modelData.value
                        Blueprint.variant: Blueprint.Minimal
                        interactive: true
                    }
                }
            }
            Row {
                spacing: 8
                CompoundTag { leftText: "Owner"; text: "Jane"; icon.name: "person"; round: true }
                CompoundTag { leftText: "Env"; text: "prod"; removable: true; Blueprint.intent: Blueprint.Danger }
                CompoundTag { leftText: "Sort"; text: "Name"; Blueprint.rightIcon: "caret-down"; interactive: true }
                CompoundTag { leftText: "Large"; text: "Tag"; icon.name: "tag"; Blueprint.size: Blueprint.Large; removable: true }
                CompoundTag { leftText: "Large"; text: "Round"; round: true; Blueprint.size: Blueprint.Large; Blueprint.intent: Blueprint.Primary }
            }
        }
    }

    Example {
        title: "Callout"
        flow.width: page.width - 104
        GridLayout {
            width: page.width - 104
            columns: 2
            columnSpacing: 12
            rowSpacing: 12
            Repeater {
                model: page.intents
                delegate: Callout {
                    required property var modelData
                    Layout.fillWidth: true
                    Blueprint.intent: modelData.value
                    title: modelData.name + " callout"
                    text: "Callouts visually highlight important content for the user."
                }
            }
            Callout {
                Layout.fillWidth: true
                compact: true
                icon: "lightbulb"
                text: "A compact callout with a custom icon and no title."
            }
        }
    }

    Example {
        title: "Card"
        description: "Elevation 0 to 4; interactive cards rise on hover. The last card is selected."
        Repeater {
            model: 5
            delegate: Card {
                id: elevationCard
                required property int index
                width: 150
                height: 90
                elevation: index
                Label { text: "Elevation " + elevationCard.index }
            }
        }
        Card {
            width: 150
            height: 90
            interactive: true
            Label { text: "Interactive" }
        }
        Card {
            width: 150
            height: 90
            selected: true
            Label { text: "Selected" }
        }
    }

    Example {
        title: "CardList"
        description: "Cards stacked as the rows of one card, with muted dividers; interactive rows tint on hover."
        CardList {
            width: 300
            Card { interactive: true; Label { text: "Dataset A" } }
            Card { interactive: true; selected: true; Label { text: "Dataset B (selected)" } }
            Card {
                interactive: true
                RowLayout {
                    width: parent.width
                    Label { text: "Dataset C"; Layout.fillWidth: true }
                    Icon { name: "chevron-right"; color: Tokens.of(Blueprint.dark).icon }
                }
            }
        }
        CardList {
            width: 260
            compact: true
            Card { Label { text: "Compact row" } }
            Card { Label { text: "Another row" } }
        }
        CardList {
            width: 260
            bordered: false
            Card { Label { text: "Unbordered row" } }
            Card { Label { text: "Another row" } }
        }
    }

    Example {
        title: "Control cards"
        description: "CheckboxCard, RadioCard and SwitchCard: the whole card toggles, and a checked card is "
                   + "drawn selected. They also work as CardList rows."
        flow.width: page.width - 104
        ColumnLayout {
            spacing: 16
            Row {
                spacing: 12
                CheckboxCard { text: "Weekly summary"; checked: true }
                CheckboxCard { text: "Product news" }
                CheckboxCard { text: "Right aligned"; alignIndicator: Qt.AlignRight }
                CheckboxCard { text: "Disabled"; enabled: false }
            }
            Row {
                spacing: 12
                RadioCard { text: "Monthly"; checked: true }
                RadioCard { text: "Yearly" }
                SwitchCard { text: "Dark mode"; checked: true }
                SwitchCard { text: "Compact"; compact: true }
                SwitchCard { text: "Not selected"; checked: true; showAsSelectedWhenChecked: false }
            }
            CardList {
                Layout.preferredWidth: 320
                SwitchCard { text: "Wi-Fi"; checked: true }
                SwitchCard { text: "Bluetooth" }
                SwitchCard { text: "Airplane mode" }
            }
        }
    }

    Example {
        title: "Section"
        flow.width: page.width - 104
        ColumnLayout {
            width: page.width - 104
            spacing: 12
            Section {
                Layout.fillWidth: true
                title: "Layers"
                subtitle: "Collapsible, with a right element"
                icon: "layers"
                collapsible: true
                headerRight: [ Tag { text: "3"; round: true; Blueprint.variant: Blueprint.Minimal } ]
                SectionCard { Label { text: "Satellite imagery" } }
                SectionCard { Label { text: "Road network" } }
            }
            Section {
                Layout.fillWidth: true
                title: "Collapsed section"
                compact: true
                collapsible: true
                collapsed: true
                SectionCard { Label { text: "Hidden" } }
            }
        }
    }

    Example {
        title: "NonIdealState, EntityTitle and Skeleton"
        flow.width: page.width - 104
        RowLayout {
            width: page.width - 104
            spacing: 32
            NonIdealState {
                Layout.preferredWidth: 360
                icon: "search"
                title: "No search results"
                description: "Your search didn't match any files. Try searching for something else."
                Button { text: "New file"; icon.name: "plus"; Blueprint.variant: Blueprint.Outlined }
            }
            ColumnLayout {
                spacing: 16
                EntityTitle { icon: "person"; title: "Jane Doe"; subtitle: "Product designer" }
                EntityTitle {
                    icon: "folder-close"
                    title: "Quarterly reports"
                    Tag { text: "12"; round: true; Blueprint.variant: Blueprint.Minimal }
                }
                Skeleton { Layout.preferredWidth: 220; Layout.preferredHeight: 14 }
                Skeleton { Layout.preferredWidth: 160; Layout.preferredHeight: 14 }
                Skeleton { Layout.preferredWidth: 190; Layout.preferredHeight: 14 }
            }
        }
    }

    Example {
        title: "Typography, KeyCombo and Divider"
        flow.width: page.width - 104
        ColumnLayout {
            spacing: 4
            Heading { level: 1; text: "Heading 1" }
            Heading { level: 2; text: "Heading 2" }
            Heading { level: 3; text: "Heading 3" }
            Heading { level: 4; text: "Heading 4" }
            Heading { level: 5; text: "Heading 5" }
            Heading { level: 6; text: "Heading 6" }
            Divider { Layout.fillWidth: true }
            Row {
                spacing: 6
                Label { anchors.verticalCenter: parent.verticalCenter; text: "Build with" }
                Code { anchors.verticalCenter: parent.verticalCenter; text: "cmake --build build" }
            }
            Row {
                spacing: 12
                Label { anchors.verticalCenter: parent.verticalCenter; text: "Save" }
                KeyCombo { anchors.verticalCenter: parent.verticalCenter; combo: "mod+s" }
                Divider { vertical: true; height: 24 }
                Label { anchors.verticalCenter: parent.verticalCenter; text: "Open" }
                KeyCombo { anchors.verticalCenter: parent.verticalCenter; combo: "shift+alt+enter" }
                Divider { vertical: true; height: 24 }
                KeyCombo { anchors.verticalCenter: parent.verticalCenter; combo: "ctrl+arrowup"; minimal: true }
            }
        }
    }
}
