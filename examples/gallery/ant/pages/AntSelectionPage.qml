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
        title: "Spin, Dial and PageIndicator"
        description: "BusyIndicator is antd's Spin indicator: Ant.size Small (14px), Middle (20px) and Large (32px)."
        BusyIndicator { Ant.size: Ant.Small }
        BusyIndicator { }
        BusyIndicator { Ant.size: Ant.Large }
        Dial { value: 0.4 }
        PageIndicator { count: 5; currentIndex: 2; interactive: true }
    }
}
