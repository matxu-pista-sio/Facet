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
}
