// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Typography.Title: headings h1 to h5.
//
//     Title { text: "h1. Ant Design" }
//     Title { level: 3; text: "Settings" }
//     Title { level: 5; text: "Muted"; type: Typography.Secondary }
//
// Sizes come from fontSizeHeading1..5 / lineHeightHeading1..5 (38/46,
// 30/38, 24/32, 20/28, 16/24 by default), weight fontWeightStrong and color
// colorTextHeading. Title takes every Typography property (mark, code, ...).
// Unlike the web, it has no built-in margins; space it with your layout.
import QtQuick
import Facet.Ant

Typography {
    id: root

    property int level: 1

    readonly property int __level: Math.max(1, Math.min(5, level))

    fontSize: [0, Ant.token.fontSizeHeading1, Ant.token.fontSizeHeading2, Ant.token.fontSizeHeading3,
               Ant.token.fontSizeHeading4, Ant.token.fontSizeHeading5][__level]
    lineHeight: [0, Ant.token.lineHeightHeading1, Ant.token.lineHeightHeading2, Ant.token.lineHeightHeading3,
                 Ant.token.lineHeightHeading4, Ant.token.lineHeightHeading5][__level]
    fontWeight: Ant.token.fontWeightStrong
    color: root.colorFor(Ant.token, type, disabled || !enabled, Ant.token.colorTextHeading)

    Accessible.role: Accessible.Heading
    Accessible.name: text
}
