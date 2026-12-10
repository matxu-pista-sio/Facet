// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Facet.Ant
import Facet.Gallery

AntGalleryPage {
    id: page
    title: "Select"
    description: "Select takes antd's options: single, multiple and tags modes with search, clear, option groups, "
               + "maxTagCount and maxCount. AutoComplete suggests values while typing; Cascader picks a path "
               + "through nested options. Ant.variant, Ant.status and Ant.size work as on the inputs."

    readonly property var people: [
        { label: "Jack", value: "jack" },
        { label: "Lucy", value: "lucy" },
        { label: "Tom (disabled)", value: "tom", disabled: true },
        { label: "Yiminghe", value: "yiminghe" },
        { label: "Amy", value: "amy" }
    ]
    readonly property var letters: "a10 b11 c12 d13 e14 f15 g16 h17 i18 j19 k20 l21 m22".split(" ")
    readonly property var residences: [
        { value: "zhejiang", label: "Zhejiang", children: [
            { value: "hangzhou", label: "Hangzhou", children: [
                { value: "xihu", label: "West Lake" },
                { value: "xiasha", label: "Xia Sha", disabled: true } ] } ] },
        { value: "jiangsu", label: "Jiangsu", children: [
            { value: "nanjing", label: "Nanjing", children: [ { value: "zhonghuamen", label: "Zhong Hua Men" } ] } ] },
        { value: "disabled", label: "Disabled", disabled: true }
    ]
    readonly property var groups: [
        { label: "Manager", options: [ { label: "Jack", value: "jack" }, { label: "Lucy", value: "lucy" } ] },
        { label: "Engineer", options: [ { label: "Chloe", value: "chloe" }, { label: "Amy", value: "amy" } ] }
    ]

    AntExample {
        title: "Multiple selection"
        description: "mode: \"multiple\" shows the values as tags; the dropdown stays open and marks the chosen "
                   + "options. Backspace removes the last tag, typing filters."
        Item {
            implicitWidth: 300
            implicitHeight: 230
            Select {
                width: 300
                mode: "multiple"
                allowClear: true
                placeholder: "Please select"
                options: page.people
                value: ["jack", "amy"]
                open: true
            }
        }
        Select {
            width: 260
            mode: "multiple"
            placeholder: "Please select"
            options: page.letters
            value: ["a10", "c12", "e14", "f15", "h17", "j19"]
        }
    }

    AntExample {
        title: "Cascader"
        description: "Picks a path through nested options, one column per level. The first one opens columns on "
                   + "hover (expandTrigger: \"hover\"), the second accepts any level (changeOnSelect), the third "
                   + "searches the paths (showSearch)."
        Item {
            implicitWidth: 260
            implicitHeight: 230
            Cascader {
                width: 260
                options: page.residences
                value: ["zhejiang", "hangzhou", "xihu"]
                expandTrigger: "hover"
                open: true
            }
        }
        Cascader { width: 200; options: page.residences; placeholder: "Any level"; changeOnSelect: true }
        Cascader { width: 200; options: page.residences; placeholder: "Search"; showSearch: true }
    }

    AntExample {
        title: "Basic usage"
        description: "A single Select, with a placeholder, disabled, loading and allowClear."
        Select { width: 120; options: page.people; value: "lucy" }
        Select { width: 140; options: page.people; placeholder: "Select a person" }
        Select { width: 120; options: page.people; value: "lucy"; enabled: false }
        Select { width: 120; options: page.people; value: "lucy"; loading: true }
        Select { width: 120; options: page.people; value: "lucy"; allowClear: true }
    }

    AntExample {
        title: "Search and groups"
        description: "showSearch filters while typing (optionFilterProp: \"label\" matches the labels); options "
                   + "can be grouped with { label, options }."
        Select { width: 200; showSearch: true; optionFilterProp: "label"; placeholder: "Search to select"; options: page.people }
        Select { width: 200; options: page.groups; value: "lucy" }
    }

    AntExample {
        title: "Tags"
        description: "mode: \"tags\" also takes typed values: Enter or a token separator (here \",\") adds them."
        Select {
            width: 320
            mode: "tags"
            tokenSeparators: [","]
            placeholder: "Tags mode"
            options: page.letters
            value: ["a10", "custom"]
        }
    }

    AntExample {
        title: "Tag limits"
        description: "maxTagCount: 2 or \"responsive\" folds the rest into a \"+ N ...\" tag; maxCount: 3 disables "
                   + "the other options once three are chosen."
        Select { width: 300; mode: "multiple"; maxTagCount: 2; options: page.letters; value: page.letters.slice(0, 5) }
        Select { width: 300; mode: "multiple"; maxTagCount: "responsive"; options: page.letters; value: page.letters.slice(0, 8) }
        Select { width: 300; mode: "multiple"; maxCount: 3; placeholder: "Up to three"; options: page.people; value: ["jack"] }
    }

    AntExample {
        title: "AutoComplete"
        description: "An Input that suggests values. The first one filters a fixed list; the second builds its "
                   + "options from the typed text (filterOption: false and onSearched)."
        AutoComplete {
            width: 200
            placeholderText: "Type a street"
            allowClear: true
            options: ["Burns Bay Road", "Downing Street", "Wall Street"]
        }
        AutoComplete {
            id: mirror
            width: 200
            placeholderText: "Type anything"
            filterOption: false
            options: []
            onSearched: text => mirror.options = text.length > 0 ? [text, text + text, text + text + text] : []
        }
    }

    AntExample {
        title: "Sizes"
        description: "Ant.size: Large, Middle (default) and Small."
        ColumnLayout {
            spacing: 12
            Repeater {
                model: [Ant.Large, Ant.Middle, Ant.Small]
                delegate: RowLayout {
                    id: sizeRow
                    required property int modelData
                    spacing: 12
                    Select { Layout.preferredWidth: 120; options: page.people; value: "jack"; Ant.size: sizeRow.modelData }
                    Select {
                        Layout.preferredWidth: 300
                        mode: "multiple"
                        options: page.people
                        value: ["jack", "lucy"]
                        Ant.size: sizeRow.modelData
                    }
                }
            }
        }
    }

    AntExample {
        title: "Variants and status"
        description: "Ant.variant: Outlined, Filled, Borderless, Underlined; Ant.status: Error, Warning."
        GridLayout {
            columns: 4
            columnSpacing: 12
            rowSpacing: 12
            Repeater {
                model: [Ant.Outlined, Ant.Filled, Ant.Borderless, Ant.Underlined]
                delegate: Select {
                    required property int modelData
                    Layout.preferredWidth: 200
                    mode: "multiple"
                    options: page.people
                    value: ["jack", "lucy"]
                    Ant.variant: modelData
                }
            }
            Select { Layout.preferredWidth: 200; options: page.people; value: "jack"; Ant.status: Ant.Error }
            Select { Layout.preferredWidth: 200; options: page.people; value: "jack"; Ant.status: Ant.Warning }
            Select { Layout.preferredWidth: 200; mode: "multiple"; options: page.people; value: ["jack"]; Ant.status: Ant.Error }
            Select { Layout.preferredWidth: 200; mode: "multiple"; options: page.people; value: ["jack"]; enabled: false }
        }
    }
}
