// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Facet.Ant
import Facet.Gallery

AntGalleryPage {
    id: page
    title: "Selection"
    description: "CheckBox, RadioButton and Switch from QtQuick.Controls, drawn as antd Checkbox, Radio and Switch. "
               + "Click them to see the wave."

    // antd's Slider marks demo: a label per value, one with its own style.
    readonly property var temperatures: ({
        0: "0°C",
        26: "26°C",
        37: "37°C",
        100: { label: "100°C", color: "#f50", bold: true }
    })

    AntExample {
        title: "Checkbox"
        description: "Unchecked, checked, indeterminate (tristate) and disabled."
        CheckBox { text: "Checkbox" }
        CheckBox { text: "Checked"; checked: true }
        CheckBox { text: "Indeterminate"; tristate: true; checkState: Qt.PartiallyChecked }
        CheckBox { text: "Disabled"; enabled: false }
        CheckBox { text: "Disabled checked"; enabled: false; checked: true }
        CheckBox { text: "Disabled indeterminate"; enabled: false; tristate: true; checkState: Qt.PartiallyChecked }
    }

    AntExample {
        title: "Radio"
        RadioButton { text: "Apple"; checked: true }
        RadioButton { text: "Pear" }
        RadioButton { text: "Orange" }
        RadioButton { text: "Disabled"; enabled: false; autoExclusive: false }
        RadioButton { text: "Disabled checked"; enabled: false; checked: true; autoExclusive: false }
    }

    AntExample {
        title: "Switch"
        description: "Ant.size: Ant.Small gives the small switch; Ant.loading shows a spinner in the handle."
        Switch { checked: true }
        Switch { }
        Switch { checked: true; Ant.size: Ant.Small }
        Switch { Ant.size: Ant.Small }
        Switch { checked: true; Ant.loading: true }
        Switch { Ant.loading: true; Ant.size: Ant.Small }
        Switch { checked: true; enabled: false }
        Switch { enabled: false }
        Switch { text: "With a Qt label"; checked: true }
    }

    AntExample {
        title: "Switch with text and icons"
        description: "checkedText / uncheckedText and checkedIcon / uncheckedIcon put antd's checkedChildren / "
                   + "unCheckedChildren inside the track, which grows to fit them."
        Switch { checkedText: "ON"; uncheckedText: "OFF"; checked: true }
        Switch { checkedText: "ON"; uncheckedText: "OFF" }
        Switch { checkedText: "开启"; uncheckedText: "关闭"; checked: true }
        Switch { checkedText: "1"; uncheckedText: "0" }
        Switch { checkedIcon: "CheckOutlined"; uncheckedIcon: "CloseOutlined"; checked: true }
        Switch { checkedIcon: "CheckOutlined"; uncheckedIcon: "CloseOutlined" }
        Switch { checkedText: "ON"; uncheckedText: "OFF"; checked: true; Ant.size: Ant.Small }
        Switch { checkedText: "ON"; uncheckedText: "OFF"; Ant.size: Ant.Small }
        Switch { checkedText: "Notifications"; uncheckedText: "Off"; checked: true }
    }

    AntExample {
        title: "RadioGroup"
        description: "antd Radio.Group: radios, or joined buttons with optionType: \"button\" in the outline or "
                   + "solid buttonStyle, sized by Ant.size."
        ColumnLayout {
            spacing: 16
            RadioGroup { model: ["Apple", "Pear", "Orange"]; currentIndex: 1 }
            RadioGroup { model: ["Apple", "Pear", "Orange"]; currentIndex: 1; optionType: "button" }
            RadioGroup {
                model: [ { label: "Apple" }, { label: "Pear" }, { label: "Kiwi", disabled: true } ]
                currentIndex: 1
                optionType: "button"
                buttonStyle: "solid"
            }
            RowLayout {
                spacing: 12
                RadioGroup { model: ["Small", "B", "C"]; currentIndex: 0; optionType: "button"; Ant.size: Ant.Small }
                RadioGroup { model: ["Large", "B", "C"]; currentIndex: 0; optionType: "button"; Ant.size: Ant.Large }
                RadioGroup { model: ["Disabled", "B"]; currentIndex: 0; optionType: "button"; enabled: false }
            }
        }
        RadioGroup { model: ["Vertical", "Radio", "Group"]; currentIndex: 2; vertical: true }
        RadioGroup { model: ["Top", "Middle", "Bottom"]; currentIndex: 0; vertical: true; optionType: "button" }
    }

    AntExample {
        title: "Rate and Segmented"
        description: "Rate supports half stars, other icons and characters; Segmented slides its thumb to the "
                   + "selected option."
        ColumnLayout {
            spacing: 16
            Rate { value: 2.5; allowHalf: true }
            RowLayout {
                spacing: 24
                Rate { value: 3; Ant.size: Ant.Small }
                Rate { value: 3; iconName: "HeartOutlined" }
                Rate { value: 2; character: "A"; Ant.size: Ant.Large }
                Rate { value: 4; enabled: false }
            }
            Segmented { model: ["Daily", "Weekly", "Monthly", { label: "Disabled", disabled: true }]; currentIndex: 1 }
            RowLayout {
                spacing: 12
                Segmented {
                    model: [ { label: "List", icon: "BarsOutlined" }, { label: "Kanban", icon: "AppstoreOutlined" } ]
                    currentIndex: 0
                }
                Segmented { model: [ { icon: "BarsOutlined" }, { icon: "AppstoreOutlined" } ]; currentIndex: 1; Ant.shape: Ant.Round }
                Segmented { model: ["Small", "B", "C"]; Ant.size: Ant.Small }
                Segmented { model: ["Large", "B"]; Ant.size: Ant.Large }
            }
            Segmented { Layout.preferredWidth: 360; model: ["Block", "Segmented"]; block: true }
        }
    }

    AntExample {
        title: "Delegates"
        description: "CheckDelegate, RadioDelegate and SwitchDelegate are rows in the antd dropdown-menu look, "
                   + "with the indicator on the right."
        ColumnLayout {
            width: 320
            spacing: 0
            CheckDelegate { Layout.fillWidth: true; text: "Show hidden files"; icon.name: "EyeOutlined"; checked: true }
            CheckDelegate { Layout.fillWidth: true; text: "Show previews"; icon.name: "PictureOutlined" }
            RadioDelegate { Layout.fillWidth: true; text: "Sort by name"; checked: true }
            RadioDelegate { Layout.fillWidth: true; text: "Sort by date"; highlighted: true }
            SwitchDelegate { Layout.fillWidth: true; text: "Wi-Fi"; icon.name: "WifiOutlined"; checked: true; Ant.size: Ant.Small }
            SwitchDelegate { Layout.fillWidth: true; text: "Disabled"; enabled: false }
        }
    }

    AntExample {
        title: "Slider"
        description: "tooltipOpen: true keeps the value tooltip open (antd tooltip.open); it otherwise shows "
                   + "while the handle is hovered or dragged."
        ColumnLayout {
            width: 420
            spacing: 24
            Slider { Layout.fillWidth: true; from: 0; to: 100; stepSize: 1; value: 30 }
            Slider { Layout.fillWidth: true; Layout.topMargin: 24; from: 0; to: 100; stepSize: 1; value: 60; tooltipOpen: true }
            RangeSlider { Layout.fillWidth: true; from: 0; to: 100; stepSize: 1; first.value: 20; second.value: 50 }
            Slider { Layout.fillWidth: true; value: 0.4; enabled: false }
        }
        Slider { orientation: Qt.Vertical; height: 160; value: 0.6 }
        RangeSlider { orientation: Qt.Vertical; height: 160; first.value: 0.2; second.value: 0.7 }
    }

    AntExample {
        title: "Slider marks and dots"
        description: "marks labels values under the rail (beside it when vertical); dots puts a dot on every step; "
                   + "included: false drops the track; with stepSize 0 and snapMode SnapAlways the handle only "
                   + "stops on marks (antd step={null})."
        ColumnLayout {
            width: 520
            spacing: 12
            Slider { Layout.fillWidth: true; to: 100; stepSize: 1; value: 37; marks: page.temperatures }
            RangeSlider { Layout.fillWidth: true; to: 100; stepSize: 1; first.value: 26; second.value: 37; marks: page.temperatures }
            Slider { Layout.fillWidth: true; to: 100; stepSize: 1; value: 37; marks: page.temperatures; included: false }
            Slider { Layout.fillWidth: true; to: 100; value: 37; marks: page.temperatures; snapMode: Slider.SnapAlways }
            Slider { Layout.fillWidth: true; to: 100; stepSize: 10; value: 30; dots: true }
            Slider { Layout.fillWidth: true; to: 100; stepSize: 1; value: 37; marks: page.temperatures; enabled: false }
        }
        Slider { orientation: Qt.Vertical; height: 300; to: 100; stepSize: 1; value: 37; marks: page.temperatures }
        RangeSlider { orientation: Qt.Vertical; height: 300; to: 100; stepSize: 10; first.value: 20; second.value: 50; dots: true }
    }

    AntExample {
        title: "Progress"
        description: "ProgressBar is antd's line Progress: the info text on the right, success at 100%, "
                   + "Ant.status Error (exception) or Validating (active shine), and Ant.size Small."
        ColumnLayout {
            width: 420
            spacing: 8
            ProgressBar { Layout.fillWidth: true; value: 0.3 }
            ProgressBar { Layout.fillWidth: true; value: 0.5; Ant.status: Ant.Validating }
            ProgressBar { Layout.fillWidth: true; value: 0.7; Ant.status: Ant.Error }
            ProgressBar { Layout.fillWidth: true; value: 1 }
            ProgressBar { Layout.fillWidth: true; value: 0.5; showInfo: false }
            ProgressBar { Layout.fillWidth: true; value: 0.3; Ant.size: Ant.Small }
            ProgressBar { Layout.fillWidth: true; indeterminate: true }
        }
    }

    AntExample {
        title: "ProgressCircle and ProgressSteps"
        description: "Progress types circle and dashboard, with statuses and a success segment; steps blocks."
        ProgressCircle { percent: 75 }
        ProgressCircle { percent: 70; Ant.status: Ant.Error }
        ProgressCircle { percent: 100 }
        ProgressCircle { percent: 75; type: "dashboard" }
        ProgressCircle { percent: 60; successPercent: 30; Ant.size: Ant.Small }
        ProgressCircle { percent: 30; size: 20 }
        ColumnLayout {
            spacing: 12
            ProgressSteps { steps: 5; percent: 60 }
            ProgressSteps { steps: 5; percent: 100; Ant.size: Ant.Small }
            ProgressSteps { steps: 3; percent: 50; Ant.status: Ant.Error }
        }
    }

    AntExample {
        title: "Spin"
        description: "Spin around content dims it under a veil while `spinning`; alone it is the indicator with an "
                   + "optional tip."
        Spin { Ant.size: Ant.Small }
        Spin { }
        Spin { Ant.size: Ant.Large }
        Spin { tip: "Loading" }
        Spin {
            tip: "Loading..."
            width: 360
            height: 96
            Rectangle {
                anchors.fill: parent
                radius: page.Ant.token.borderRadiusLG
                color: page.Ant.token.colorInfoBg
                border.color: page.Ant.token.colorInfoBorder
                Column {
                    x: 24
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4
                    Label { text: "Alert message title"; font.pixelSize: page.Ant.token.fontSizeLG }
                    Label { text: "Further details about the context of this alert."; color: page.Ant.token.colorTextSecondary }
                }
            }
        }
    }

    AntExample {
        title: "Spin, Dial and PageIndicator"
        description: "BusyIndicator is antd's Spin indicator: Ant.size Small (14px), Middle (20px) and Large (32px)."
        BusyIndicator { Ant.size: Ant.Small }
        BusyIndicator { }
        BusyIndicator { Ant.size: Ant.Large }
        Dial { value: 0.4 }
        PageIndicator { count: 5; currentIndex: 2; interactive: true }
    }
}
