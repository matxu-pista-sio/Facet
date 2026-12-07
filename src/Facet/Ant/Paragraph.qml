// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Typography.Paragraph: a block of wrapping text.
//
//     Paragraph {
//         Layout.fillWidth: true
//         text: "Ant Design, a design language for background applications..."
//     }
//     Paragraph { text: "Two lines at most"; rows: 2; width: 300 }
//     Paragraph { text: "Secondary"; type: Typography.Secondary }
//
// It wraps to its width and takes every Typography property. `rows` limits
// the number of lines, ending with "…" (antd's ellipsis={{ rows }}). Like
// antd, the block has a bottom margin of 1em (`bottomMargin`, part of its
// implicit height).
import QtQuick
import Facet.Ant

Typography {
    id: root

    // Maximum number of lines (0 = unlimited); extra text is elided.
    property int rows: 0
    property real bottomMargin: fontSize

    wrapMode: Text.Wrap
    maximumLineCount: rows > 0 ? rows : ellipsis ? 1 : 0
    implicitHeight: __contentHeight + bottomMargin
}
