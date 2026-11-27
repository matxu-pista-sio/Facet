// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// Blueprint running text. Set `Blueprint.intent` for intent-colored text.
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.Label {
    id: control

    color: !enabled ? Tokens.of(Blueprint.dark).textDisabled
         : Blueprint.intent !== Blueprint.NoIntent ? Tokens.intentTextColor(Blueprint.intent, Blueprint.dark)
         : Tokens.of(Blueprint.dark).text
    linkColor: Tokens.of(Blueprint.dark).link
}
