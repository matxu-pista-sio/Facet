// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// One label / content pair of a Descriptions.
//
//     Descriptions {
//         DescriptionsItem { label: "UserName"; text: "Zhou Maomao" }
//         DescriptionsItem { label: "Address"; span: 2; text: "No. 18, Wantang Road" }
//         DescriptionsItem { label: "Status"; Tag { text: "Running" } }   // any content
//     }
import QtQuick

QtObject {
    id: item

    property string label
    // Plain text content; children (any Items) are shown instead when given.
    property string text
    // Columns this item covers (the last item of a row fills the row).
    property int span: 1
    default property list<Item> content
}
