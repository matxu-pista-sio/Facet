// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint design tokens. Everything the controls draw comes from here, so a
// custom component can match the style:
//
//     Rectangle {
//         readonly property ThemeTokens t: Tokens.of(Blueprint.dark)
//         color: t.surface
//         radius: Tokens.radius
//     }
//
// Values come from docs/blueprint-spec.md (computed from Blueprint 6 CSS).
pragma Singleton
import QtQuick
import Facet.Blueprint

QtObject {
    id: tokens

    // --- Metrics -----------------------------------------------------------
    readonly property int radius: 4
    readonly property int spacing: 4          // Blueprint's spacing unit
    readonly property int gridSize: 10
    readonly property int fontSize: 14
    readonly property int fontSizeSmall: 12
    readonly property int fontSizeLarge: 16
    readonly property int iconSize: 16
    readonly property int iconSizeLarge: 20
    readonly property int focusWidth: 2
    readonly property int focusOffset: 2
    readonly property int transitionDuration: 100
    readonly property int layoutTransitionDuration: 200
    // cubic-bezier(0.4, 1, 0.75, 0.9) and the "bounce" variant
    readonly property list<real> easeCurve: [0.4, 1, 0.75, 0.9, 1, 1]
    readonly property list<real> bounceCurve: [0.54, 1.12, 0.38, 1.11, 1, 1]

    function controlHeight(size: int): int {
        return size === Blueprint.Small ? 24 : size === Blueprint.Large ? 40 : 30
    }
    function fontSizeFor(size: int): int {
        return size === Blueprint.Large ? fontSizeLarge : fontSize
    }

    // --- Themes ------------------------------------------------------------
    readonly property ThemeTokens light: ThemeTokens {
        dark: false
        text: Colors.darkGray1
        textMuted: Colors.gray1
        textDisabled: tokens.alpha(Colors.gray1, 0.6)
        link: Colors.blue2
        icon: Colors.gray1

        appBackground: Colors.lightGray5
        surface: Colors.white
        popover: Colors.white
        dialog: Colors.lightGray5
        dialogHeader: Colors.white
        tooltip: Colors.darkGray5
        tooltipText: Colors.lightGray5

        divider: tokens.alpha(Colors.black, 0.15)
        border: tokens.alpha(Colors.gray1, 0.12)
        borderStrong: tokens.alpha(Colors.gray1, 0.25)

        focus: tokens.alpha(Colors.blue2, 0.752)

        inputBackground: Colors.white
        inputDisabledBackground: tokens.alpha(Colors.lightGray1, 0.5)
        inputRing: tokens.alpha(Colors.black, 0.2)
        inputShade: tokens.alpha(Colors.black, 0.3)

        track: tokens.alpha(Colors.gray1, 0.2)
        meter: tokens.alpha(Colors.gray1, 0.8)

        rowHover: tokens.alpha(Colors.gray3, 0.15)
        rowPressed: tokens.alpha(Colors.gray3, 0.3)
    }

    readonly property ThemeTokens dark: ThemeTokens {
        dark: true
        text: Colors.lightGray5
        textMuted: Colors.gray4
        textDisabled: tokens.alpha(Colors.gray4, 0.6)
        link: Colors.blue5
        icon: Colors.gray4

        appBackground: Colors.darkGray1
        surface: Colors.darkGray2
        popover: Colors.darkGray3
        dialog: Colors.darkGray1
        dialogHeader: Colors.darkGray3
        tooltip: Colors.lightGray3
        tooltipText: Colors.darkGray5

        divider: tokens.alpha(Colors.white, 0.2)
        border: tokens.alpha(Colors.white, 0.2)
        borderStrong: tokens.alpha(Colors.white, 0.3)

        focus: tokens.alpha(Colors.blue5, 0.752)

        inputBackground: tokens.alpha(Colors.black, 0.3)
        inputDisabledBackground: tokens.alpha(Colors.darkGray5, 0.5)
        inputRing: tokens.alpha(Colors.white, 0.2)
        inputShade: tokens.alpha(Colors.white, 0.3)

        track: tokens.alpha(Colors.black, 0.5)
        meter: Colors.gray3

        rowHover: tokens.alpha(Colors.gray3, 0.15)
        rowPressed: tokens.alpha(Colors.gray3, 0.3)
    }

    function of(isDark: bool): ThemeTokens {
        return isDark ? tokens.dark : tokens.light
    }

    // --- Color helpers -----------------------------------------------------
    function alpha(c: color, a: real): color {
        return Qt.rgba(c.r, c.g, c.b, c.a * a)
    }

    // Solid fill of an intent: rest / hover / pressed (same in both themes).
    function intentColor(intent: int): color {
        switch (intent) {
        case Blueprint.Primary: return Colors.blue3
        case Blueprint.Success: return Colors.green3
        case Blueprint.Warning: return Colors.orange3
        case Blueprint.Danger: return Colors.red3
        }
        return Colors.gray1
    }
    function intentHoverColor(intent: int): color {
        switch (intent) {
        case Blueprint.Primary: return Colors.blue2
        case Blueprint.Success: return Colors.green2
        case Blueprint.Warning: return Colors.orange2
        case Blueprint.Danger: return Colors.red2
        }
        return Colors.darkGray5
    }
    function intentPressedColor(intent: int): color {
        switch (intent) {
        case Blueprint.Primary: return Colors.blue1
        case Blueprint.Success: return Colors.green1
        case Blueprint.Warning: return Colors.orange1
        case Blueprint.Danger: return Colors.red1
        }
        return Colors.darkGray4
    }
    // Color of intent text on neutral surfaces (callouts, menu items, minimal tags).
    function intentTextColor(intent: int, isDark: bool): color {
        switch (intent) {
        case Blueprint.Primary: return isDark ? Colors.blue5 : Colors.blue2
        case Blueprint.Success: return isDark ? Colors.green5 : Colors.green2
        case Blueprint.Warning: return isDark ? Colors.orange5 : Colors.orange2
        case Blueprint.Danger: return isDark ? Colors.red5 : Colors.red2
        }
        return isDark ? Colors.lightGray5 : Colors.darkGray1
    }
    function intentPressedTextColor(intent: int, isDark: bool): color {
        switch (intent) {
        case Blueprint.Primary: return isDark ? "#99c4ff" : Colors.blue1
        case Blueprint.Success: return isDark ? "#7cd7a2" : Colors.green1
        case Blueprint.Warning: return isDark ? "#f5c186" : Colors.orange1
        case Blueprint.Danger: return isDark ? "#ffa1a4" : Colors.red1
        }
        return intentTextColor(intent, isDark)
    }
    // Input ring color for an intent (light: intent3, dark: intent4).
    function intentRingColor(intent: int, isDark: bool): color {
        switch (intent) {
        case Blueprint.Primary: return isDark ? Colors.blue4 : Colors.blue3
        case Blueprint.Success: return isDark ? Colors.green4 : Colors.green3
        case Blueprint.Warning: return isDark ? Colors.orange4 : Colors.orange3
        case Blueprint.Danger: return isDark ? Colors.red4 : Colors.red3
        }
        return isDark ? Colors.blue5 : Colors.blue2
    }

    // --- Buttons -----------------------------------------------------------
    // Returns { background, text, icon, border } for a button. `state` is one
    // of "rest", "hover", "pressed", "disabled". Tables: spec section 3.
    function button(isDark: bool, intent: int, variant: int, state: string): var {
        const solid = variant === Blueprint.Solid
        const i = intent
        let bg = "transparent", fg, ic, border = "transparent"

        if (solid) {
            if (i === Blueprint.NoIntent) {
                bg = isDark ? { rest: "#303740", hover: "#252a31", pressed: "#1d2126", disabled: alpha(Colors.gray3, 0.04) }[state]
                            : { rest: "#f7f8f8", hover: "#eeeff0", pressed: "#dfe0e2", disabled: alpha(Colors.gray3, 0.2) }[state]
                fg = state === "disabled" ? of(isDark).textDisabled
                                          : (isDark ? (state === "rest" ? Colors.white : "#f7f8f8") : Colors.darkGray1)
                ic = state === "disabled" ? fg : of(isDark).icon
            } else if (i === Blueprint.Warning) {
                bg = { rest: Colors.orange5, hover: "#e39d4e", pressed: "#b27534", disabled: alpha(Colors.orange3, 0.4) }[state]
                fg = state === "disabled" ? alpha(Colors.black, isDark ? 0.5 : 0.6) : Colors.black
                ic = fg
            } else {
                bg = { rest: intentColor(i), hover: intentHoverColor(i), pressed: intentPressedColor(i),
                       disabled: alpha(intentColor(i), 0.5) }[state]
                fg = state === "disabled" ? alpha(Colors.white, isDark ? 0.3 : 0.6) : Colors.white
                ic = fg
            }
            return { background: bg, text: fg, icon: ic, border: border }
        }

        // Minimal and outlined share colors; outlined adds a 1px border.
        if (i === Blueprint.NoIntent) {
            bg = isDark ? { rest: "transparent", hover: alpha(Colors.gray1, 0.24), pressed: alpha(Colors.gray1, 0.49), disabled: "transparent" }[state]
                        : { rest: "transparent", hover: alpha(Colors.darkGray5, 0.08), pressed: alpha(Colors.darkGray4, 0.16), disabled: "transparent" }[state]
            fg = state === "disabled" ? of(isDark).textDisabled : (isDark ? Colors.white : Colors.darkGray1)
            ic = state === "disabled" ? fg : of(isDark).icon
            border = state === "disabled" ? (isDark ? alpha(Colors.white, 0.2) : alpha(Colors.gray1, 0.12))
                                          : (isDark ? alpha(Colors.white, 0.3) : alpha(Colors.gray1, 0.25))
        } else {
            const fill = i === Blueprint.Warning ? Colors.orange5 : intentColor(i)
            bg = { rest: "transparent", hover: alpha(fill, isDark ? 0.2 : 0.15), pressed: alpha(fill, 0.3), disabled: "transparent" }[state]
            // Dark minimal text is a muted mix that gets darker on hover/press.
            const darkText = {
                [Blueprint.Primary]: ["#95b8eb", "#8dacd9", "#86a1c8"],
                [Blueprint.Success]: ["#8fbd9e", "#88af95", "#82a38d"],
                [Blueprint.Warning]: ["#e5b790", "#c7a485", "#b79980"],
                [Blueprint.Danger]: ["#ec9f9b", "#da948f", "#c88e8a"]
            }[i]
            const restText = isDark ? darkText[0] : intentTextColor(i, false)
            if (state === "disabled")
                fg = alpha(restText, i === Blueprint.Warning && !isDark ? 0.4 : 0.5)
            else if (isDark)
                fg = darkText[state === "hover" ? 1 : state === "pressed" ? 2 : 0]
            else
                fg = state === "pressed" ? intentPressedColor(i) : restText
            ic = fg
            border = alpha(restText, state === "disabled" ? 0.2 : 0.6)
        }
        return { background: bg, text: fg, icon: ic, border: variant === Blueprint.Outlined ? border : "transparent" }
    }
}
