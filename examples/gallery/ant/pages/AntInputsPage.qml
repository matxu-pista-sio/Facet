// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Facet.Ant
import Facet.Gallery

AntGalleryPage {
    id: page
    title: "Inputs"
    description: "TextField, TextArea, SpinBox, DoubleSpinBox, ComboBox, SearchField and Tumbler from QtQuick.Controls, drawn as "
               + "antd Input, TextArea, InputNumber, Select and Input.Search. Ant.variant picks Outlined, Filled, Borderless or "
               + "Underlined, Ant.status Error or Warning, Ant.size the height. Input adds affixes, addons, clear, "
               + "count and password; FormItem and SpaceCompact arrange fields like antd Form.Item and Space.Compact."

    readonly property var people: ["Jack", "Lucy", "Tom", "Yiminghe", "Amy"]

    AntExample {
        title: "Basic usage and size"
        description: "Ant.size: Large (40px), Middle (32px, default) and Small (24px)."
        ColumnLayout {
            spacing: 12
            Input { placeholderText: "Basic usage"; Layout.preferredWidth: 320 }
            Input { placeholderText: "large size"; prefixIcon: "UserOutlined"; Ant.size: Ant.Large; Layout.preferredWidth: 320 }
            Input { placeholderText: "default size"; prefixIcon: "UserOutlined"; Layout.preferredWidth: 320 }
            Input { placeholderText: "small size"; prefixIcon: "UserOutlined"; Ant.size: Ant.Small; Layout.preferredWidth: 320 }
        }
    }

    AntExample {
        title: "Variants"
        description: "Ant.variant on TextField, TextArea, SpinBox and ComboBox."
        GridLayout {
            columns: 4
            columnSpacing: 12
            rowSpacing: 12
            TextField { placeholderText: "Outlined"; Layout.preferredWidth: 200 }
            TextField { placeholderText: "Filled"; Ant.variant: Ant.Filled; Layout.preferredWidth: 200 }
            TextField { placeholderText: "Borderless"; Ant.variant: Ant.Borderless; Layout.preferredWidth: 200 }
            TextField { placeholderText: "Underlined"; Ant.variant: Ant.Underlined; Layout.preferredWidth: 200 }
            ComboBox { model: page.people; Layout.preferredWidth: 200 }
            ComboBox { model: page.people; Ant.variant: Ant.Filled; Layout.preferredWidth: 200 }
            ComboBox { model: page.people; Ant.variant: Ant.Borderless; Layout.preferredWidth: 200 }
            ComboBox { model: page.people; Ant.variant: Ant.Underlined; Layout.preferredWidth: 200 }
        }
    }

    AntExample {
        title: "Status"
        description: "Ant.status: Error or Warning colors the border, the focus shadow and the affixes."
        GridLayout {
            columns: 3
            columnSpacing: 12
            rowSpacing: 12
            TextField { placeholderText: "Error"; Ant.status: Ant.Error; Layout.preferredWidth: 200 }
            TextField { placeholderText: "Warning"; Ant.status: Ant.Warning; Layout.preferredWidth: 200 }
            Input { placeholderText: "Error with prefix"; prefixIcon: "ClockCircleOutlined"; Ant.status: Ant.Error; Layout.preferredWidth: 200 }
            TextField { placeholderText: "Error filled"; Ant.status: Ant.Error; Ant.variant: Ant.Filled; Layout.preferredWidth: 200 }
            TextField { placeholderText: "Warning filled"; Ant.status: Ant.Warning; Ant.variant: Ant.Filled; Layout.preferredWidth: 200 }
            ComboBox { model: page.people; Ant.status: Ant.Error; Layout.preferredWidth: 200 }
            TextField { text: "Disabled"; enabled: false; Layout.preferredWidth: 200 }
            TextField { text: "Read-only"; readOnly: true; Layout.preferredWidth: 200 }
            ComboBox { model: page.people; enabled: false; Layout.preferredWidth: 200 }
        }
    }

    AntExample {
        id: selectExample
        title: "Select"
        description: "ComboBox is antd's Select: the dropdown opens 4px below with options 32px high, the selected one "
                   + "bold on colorPrimaryBg. editable: true is antd's showSearch. Bind displayText to a hint while "
                   + "currentIndex is -1 for a placeholder."

        Switch {
            id: pinned
            text: "Keep the example dropdown open"
            checked: true
        }
        RowLayout {
            spacing: 12
            // Leaves room under the row for the pinned dropdown (5 options).
            height: 220
            ComboBox {
                id: pinnedSelect
                model: page.people
                currentIndex: 1
                Layout.preferredWidth: 200
                Layout.alignment: Qt.AlignTop

                readonly property bool inView: {
                    const scrolled = page.contentY >= 0
                    const p = mapToItem(page, 0, 0)
                    return scrolled && p.y > 0 && p.y + 320 < page.height
                }
                readonly property bool keepOpen: pinned.checked && inView && page.visible
                onKeepOpenChanged: {
                    popup.closePolicy = keepOpen ? Popup.NoAutoClose : Popup.CloseOnEscape | Popup.CloseOnPressOutside
                    if (keepOpen)
                        popup.open()
                    else
                        popup.close()
                }
                Component.onCompleted: keepOpenChanged()
            }
            ComboBox {
                model: page.people
                currentIndex: -1
                displayText: currentIndex === -1 ? "Select a person" : currentText
                Layout.preferredWidth: 200
                Layout.alignment: Qt.AlignTop
            }
            ComboBox { model: page.people; editable: true; Layout.preferredWidth: 160; Layout.alignment: Qt.AlignTop }
            ColumnLayout {
                Layout.alignment: Qt.AlignTop
                spacing: 12
                ComboBox { model: page.people; Ant.size: Ant.Large; Layout.preferredWidth: 140 }
                ComboBox { model: page.people; Layout.preferredWidth: 140 }
                ComboBox { model: page.people; Ant.size: Ant.Small; Layout.preferredWidth: 140 }
            }
        }
    }

    AntExample {
        title: "Prefix, suffix and addons"
        description: "prefixIcon / suffixIcon take Ant icon names, prefix / suffix take items, addonBefore / addonAfter a string or an item."
        GridLayout {
            columns: 2
            columnSpacing: 12
            rowSpacing: 12
            Input {
                placeholderText: "Enter your username"
                prefixIcon: "UserOutlined"
                suffixIcon: "InfoCircleOutlined"
                Layout.preferredWidth: 300
            }
            Input {
                text: "5000"
                prefix: Label { text: "¥" }
                suffix: Label { text: "RMB"; color: page.Ant.token.colorTextDescription }
                Layout.preferredWidth: 300
            }
            Input { addonBefore: "http://"; addonAfter: ".com"; text: "mysite"; Layout.preferredWidth: 300 }
            Input {
                addonAfter: Icon { name: "SettingOutlined" }
                text: "mysite"
                Layout.preferredWidth: 300
            }
            Input { addonBefore: "https://"; text: "filled"; Ant.variant: Ant.Filled; Layout.preferredWidth: 300 }
            Input { addonBefore: "+1"; text: "disabled"; enabled: false; Layout.preferredWidth: 300 }
        }
    }

    AntExample {
        title: "Clear, count and password"
        GridLayout {
            columns: 2
            columnSpacing: 12
            rowSpacing: 12
            Input { text: "Clearable"; allowClear: true; Layout.preferredWidth: 300 }
            Input { text: "Hello"; showCount: true; maximumLength: 20; Layout.preferredWidth: 300 }
            Input { text: "secret password"; password: true; Layout.preferredWidth: 300 }
            Input { text: "secret password"; password: true; passwordVisible: true; Layout.preferredWidth: 300 }
        }
    }

    AntExample {
        title: "TextArea"
        GridLayout {
            columns: 2
            columnSpacing: 12
            rowSpacing: 12
            TextArea { placeholderText: "Autosize height based on content lines"; wrapMode: TextArea.Wrap; Layout.preferredWidth: 300 }
            TextArea {
                text: "Filled text area\nwith two lines"
                Ant.variant: Ant.Filled
                Layout.preferredWidth: 300
            }
            TextArea { placeholderText: "Error"; Ant.status: Ant.Error; Layout.preferredWidth: 300 }
            TextArea { text: "Disabled"; enabled: false; Layout.preferredWidth: 300 }
        }
    }

    AntExample {
        title: "Search"
        description: "SearchField is antd's Input.Search; Ant.type: Ant.Primary gives the enterButton."
        GridLayout {
            columns: 2
            columnSpacing: 12
            rowSpacing: 12
            SearchField { placeholderText: "input search text"; Layout.preferredWidth: 300 }
            SearchField { placeholderText: "input search text"; Ant.type: Ant.Primary; Layout.preferredWidth: 300 }
            SearchField { placeholderText: "large size"; Ant.size: Ant.Large; Ant.type: Ant.Primary; Layout.preferredWidth: 300 }
            SearchField { placeholderText: "small size"; Ant.size: Ant.Small; Layout.preferredWidth: 300 }
        }
    }

    AntExample {
        title: "InputNumber"
        description: "SpinBox is antd's InputNumber: the step handlers slide in on hover."
        SpinBox { from: 1; to: 10; value: 3 }
        SpinBox { from: 1; to: 100000; value: 1000; Ant.size: Ant.Large }
        SpinBox { from: 1; to: 10; value: 3; Ant.size: Ant.Small }
        SpinBox { from: 1; to: 10; value: 3; Ant.variant: Ant.Filled }
        SpinBox { from: 1; to: 10; value: 3; Ant.status: Ant.Error }
        SpinBox { from: 1; to: 10; value: 3; enabled: false }
    }

    AntExample {
        title: "InputNumber with decimals"
        description: "DoubleSpinBox (Qt 6.11) is drawn the same way; decimals and stepSize set the precision."
        DoubleSpinBox { from: 0; to: 10; stepSize: 0.1; decimals: 1; value: 3.5 }
        DoubleSpinBox { value: 1.0002; decimals: 4; stepSize: 0.0001; to: 10; width: 200 }
        DoubleSpinBox { from: 0; to: 100; stepSize: 0.5; decimals: 1; value: 12.5; Ant.size: Ant.Large }
        DoubleSpinBox { from: 0; to: 100; stepSize: 0.5; decimals: 1; value: 12.5; Ant.size: Ant.Small }
        DoubleSpinBox { from: 0; to: 100; stepSize: 0.5; decimals: 1; value: 12.5; Ant.variant: Ant.Filled }
        DoubleSpinBox { from: 0; to: 100; decimals: 2; value: 99.99; enabled: false }
    }

    AntExample {
        title: "Tumbler"
        description: "Tumbler takes the look of the TimePicker panel's columns: 28px cells, the current row on "
                   + "controlItemBgActive, a hover highlight. Click a cell or flick the column."
        Rectangle {
            implicitWidth: times.implicitWidth + 8
            implicitHeight: times.implicitHeight + 8
            radius: page.Ant.token.borderRadiusLG
            color: page.Ant.token.colorBgElevated
            border.width: page.Ant.token.lineWidth
            border.color: page.Ant.token.colorBorderSecondary
            Row {
                id: times
                anchors.centerIn: parent
                Tumbler { model: 24; currentIndex: 12 }
                Rectangle { width: page.Ant.token.lineWidth; height: parent.height; color: page.Ant.token.colorSplit }
                Tumbler { model: 60; currentIndex: 8 }
                Rectangle { width: page.Ant.token.lineWidth; height: parent.height; color: page.Ant.token.colorSplit }
                Tumbler { model: 60; currentIndex: 23 }
            }
        }
        Tumbler { model: ["AM", "PM"]; visibleItemCount: 3 }
        Tumbler { model: 10; enabled: false }
    }

    AntExample {
        title: "SpaceCompact"
        description: "antd Space.Compact: items overlap by 1px and only the outer corners stay rounded."
        ColumnLayout {
            spacing: 16
            width: 460
            SpaceCompact {
                TextField { text: "0571"; Layout.preferredWidth: 80 }
                TextField { text: "26888888"; Layout.preferredWidth: 200 }
            }
            SpaceCompact {
                Layout.fillWidth: true
                Input { text: "https://ant.design"; Layout.fillWidth: true }
                Button { text: "Submit"; Ant.type: Ant.Primary }
            }
            SpaceCompact {
                ComboBox { model: ["Zhejiang", "Jiangsu"]; Layout.preferredWidth: 120 }
                TextField { text: "Xihu District, Hangzhou"; Layout.preferredWidth: 220 }
            }
            SpaceCompact {
                Button { icon.name: "LeftOutlined" }
                Button { text: "Middle" }
                Button { icon.name: "RightOutlined" }
            }
            SpaceCompact {
                vertical: true
                Button { text: "Button 1" }
                Button { text: "Button 2" }
                Button { text: "Button 3" }
            }
        }
    }

    AntExample {
        title: "FormItem"
        description: "antd Form.Item: label, required mark, Ant.status as validateStatus (passed on to the field), help and extra text. "
                   + "hasFeedback shows the status icon inside an Input."
        RowLayout {
            spacing: 48
            width: 960

            ColumnLayout {
                Layout.preferredWidth: 440
                Layout.alignment: Qt.AlignTop
                spacing: page.Ant.token.marginLG

                FormItem {
                    Layout.fillWidth: true
                    label: "Username"
                    required: true
                    Input { Layout.fillWidth: true; text: "antdesign"; prefixIcon: "UserOutlined" }
                }
                FormItem {
                    Layout.fillWidth: true
                    label: "Password"
                    required: true
                    hasFeedback: true
                    help: "Please input your password!"
                    Ant.status: Ant.Error
                    Input { Layout.fillWidth: true; password: true; prefixIcon: "LockOutlined" }
                }
                FormItem {
                    Layout.fillWidth: true
                    label: "Validated"
                    hasFeedback: true
                    Ant.status: Ant.Success
                    Input { Layout.fillWidth: true; text: "I am the right one" }
                }
                FormItem {
                    Layout.fillWidth: true
                    label: "Warning"
                    hasFeedback: true
                    help: "Should be combination of numbers and letters"
                    Ant.status: Ant.Warning
                    Input { Layout.fillWidth: true; text: "Warning" }
                }
                FormItem {
                    Layout.fillWidth: true
                    Button { text: "Submit"; Ant.type: Ant.Primary }
                    Button { text: "Reset" }
                }
            }

            ColumnLayout {
                Layout.preferredWidth: 360
                Layout.alignment: Qt.AlignTop
                spacing: page.Ant.token.marginLG

                FormItem {
                    Layout.fillWidth: true
                    layout: Qt.Vertical
                    label: "Email"
                    required: true
                    extra: "We must make sure that you are a human."
                    Input { Layout.fillWidth: true; placeholderText: "you@example.com" }
                }
                FormItem {
                    Layout.fillWidth: true
                    layout: Qt.Vertical
                    label: "Amount"
                    SpinBox { from: 0; to: 1000; value: 42 }
                    ComboBox { model: ["USD", "EUR", "CNY"]; Layout.preferredWidth: 100 }
                }
                FormItem {
                    Layout.fillWidth: true
                    layout: Qt.Vertical
                    label: "Note"
                    TextArea { Layout.fillWidth: true; placeholderText: "Something about you" }
                }
            }
        }
    }
}
