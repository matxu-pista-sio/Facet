// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// One step of a MultistepDialog: its title (in the step list) and its panel
// (the children, shown in the dialog's body while the step is current).
//
//     DialogStep { title: "Select"; Label { text: "Pick a template" } }
//
// Spec section 40.
import QtQuick

Item {
    property string title

    implicitWidth: childrenRect.width
    implicitHeight: childrenRect.height
}
