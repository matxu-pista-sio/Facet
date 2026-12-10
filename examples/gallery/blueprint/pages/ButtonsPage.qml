// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Facet.Blueprint
import Facet.Gallery

GalleryPage {
    id: page
    title: "Buttons"
    description: "Button, ToolButton, RoundButton and DelayButton from QtQuick.Controls, drawn as Blueprint buttons. "
               + "Set Blueprint.intent, Blueprint.variant, Blueprint.size, Blueprint.rightIcon and Blueprint.loading; "
               + "icon.name takes any Blueprint icon name."

    readonly property var intents: [
        { name: "Default", value: Blueprint.NoIntent },
        { name: "Primary", value: Blueprint.Primary },
        { name: "Success", value: Blueprint.Success },
        { name: "Warning", value: Blueprint.Warning },
        { name: "Danger", value: Blueprint.Danger }
    ]

    Repeater {
        model: [
            { title: "Solid", variant: Blueprint.Solid },
            { title: "Minimal", variant: Blueprint.Minimal },
            { title: "Outlined", variant: Blueprint.Outlined }
        ]
        delegate: Example {
            id: variantExample
            required property var modelData
            title: modelData.title
            flow.width: page.width - 104

            GridLayout {
                columns: 5
                columnSpacing: 12
                rowSpacing: 12
                Repeater {
                    model: page.intents
                    delegate: Button {
                        required property var modelData
                        text: modelData.name
                        icon.name: "add"
                        Blueprint.intent: modelData.value
                        Blueprint.variant: variantExample.modelData.variant
                    }
                }
                Repeater {
                    model: page.intents
                    delegate: Button {
                        required property var modelData
                        text: "Active"
                        checked: true
                        Blueprint.intent: modelData.value
                        Blueprint.variant: variantExample.modelData.variant
                    }
                }
                Repeater {
                    model: page.intents
                    delegate: Button {
                        required property var modelData
                        text: "Disabled"
                        enabled: false
                        Blueprint.intent: modelData.value
                        Blueprint.variant: variantExample.modelData.variant
                    }
                }
            }
        }
    }

    Example {
        title: "Sizes, icons and states"
        Button { text: "Small"; icon.name: "add"; Blueprint.size: Blueprint.Small; Blueprint.rightIcon: "caret-down" }
        Button { text: "Regular"; icon.name: "add"; Blueprint.rightIcon: "caret-down" }
        Button { text: "Large"; icon.name: "add"; Blueprint.size: Blueprint.Large; Blueprint.rightIcon: "caret-down" }
        Button { icon.name: "cog"; Blueprint.size: Blueprint.Small }
        Button { icon.name: "cog" }
        Button { icon.name: "cog"; Blueprint.size: Blueprint.Large }
        Button { text: "Loading"; Blueprint.loading: true; Blueprint.intent: Blueprint.Primary }
        Button { text: "Highlighted"; highlighted: true }
        Button { text: "Flat"; flat: true; icon.name: "star" }
        Button { text: "Checkable"; checkable: true; icon.name: "pin" }
    }

    Example {
        title: "RoundButton"
        description: "RoundButton has the Button look with fully rounded ends: a circle for an icon, a pill with text."
        RoundButton { icon.name: "add"; Blueprint.intent: Blueprint.Primary }
        RoundButton { icon.name: "cog" }
        RoundButton { icon.name: "edit"; flat: true }
        RoundButton { text: "Follow"; icon.name: "plus"; Blueprint.intent: Blueprint.Success }
        RoundButton { text: "Outlined"; Blueprint.variant: Blueprint.Outlined }
        RoundButton { icon.name: "star"; Blueprint.size: Blueprint.Large; Blueprint.intent: Blueprint.Warning }
        RoundButton { text: "Disabled"; enabled: false }
    }

    Example {
        title: "DelayButton"
        description: "Hold to confirm: the pressed color fills the button over `delay` ms, then it stays active (checked)."
        DelayButton { text: "Hold to delete"; icon.name: "trash"; delay: 1500; Blueprint.intent: Blueprint.Danger }
        DelayButton { text: "Hold to publish"; delay: 1000; Blueprint.intent: Blueprint.Primary }
        DelayButton { text: "Outlined"; delay: 1000; Blueprint.variant: Blueprint.Outlined }
        DelayButton { text: "Half way"; progress: 0.5 }
        DelayButton { text: "Done"; checked: true; Blueprint.intent: Blueprint.Success }
    }

    Example {
        title: "ToolButton"
        description: "ToolButton is a minimal Blueprint button, the kind used in navbars and toolbars."
        ToolButton { text: "Home"; icon.name: "home" }
        ToolButton { text: "Files"; icon.name: "document" }
        ToolButton { icon.name: "notifications" }
        ToolButton { icon.name: "cog" }
    }
}
