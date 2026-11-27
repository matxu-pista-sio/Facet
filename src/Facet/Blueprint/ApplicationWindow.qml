// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.ApplicationWindow {
    id: window

    readonly property ThemeTokens __t: Tokens.of(Blueprint.dark)

    color: __t.appBackground
    font.pixelSize: Tokens.fontSize

    // Controls this style does not draw itself (Basic fallbacks) and plain
    // Qt Quick items that use the palette still follow the Blueprint theme.
    palette {
        window: __t.appBackground
        windowText: __t.text
        base: __t.surface
        alternateBase: __t.appBackground
        text: __t.text
        button: Blueprint.dark ? "#303740" : "#f7f8f8"
        buttonText: __t.text
        brightText: Colors.white
        highlight: Colors.blue3
        highlightedText: Colors.white
        link: __t.link
        placeholderText: __t.textDisabled
        toolTipBase: __t.tooltip
        toolTipText: __t.tooltipText
        light: Blueprint.dark ? Colors.darkGray5 : Colors.white
        midlight: Blueprint.dark ? Colors.darkGray4 : Colors.lightGray4
        mid: Blueprint.dark ? Colors.darkGray3 : Colors.lightGray1
        dark: Blueprint.dark ? Colors.black : Colors.gray4
        shadow: Colors.black
        accent: Colors.blue3
        disabled {
            windowText: __t.textDisabled
            text: __t.textDisabled
            buttonText: __t.textDisabled
        }
    }
}
