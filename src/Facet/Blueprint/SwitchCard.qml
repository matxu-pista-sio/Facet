// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint SwitchCard: a card that is one big switch (spec section 40).
// Clicking anywhere on the card toggles it; when checked it is drawn
// selected. It is a Switch, so checked, toggled() and position work as usual.
//
//     SwitchCard { text: "Dark mode"; checked: true }
//     CardList { SwitchCard { text: "Wi-Fi" } SwitchCard { text: "Bluetooth"; checked: true } }
//
// alignIndicator: Qt.AlignRight (the default here) puts the switch at the far
// end, Qt.AlignLeft before the label. showAsSelectedWhenChecked: false keeps
// the plain card look when checked.
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.Switch {
    id: control

    property bool showAsSelectedWhenChecked: true
    property int alignIndicator: Qt.AlignRight
    property bool compact
    property int elevation: 0

    // Set by CardList.
    property CardList __list: null
    readonly property bool __inList: __list !== null
    readonly property bool __dark: Blueprint.dark
    // Indicator at the visual left edge?
    readonly property bool __indicatorLeft: (alignIndicator === Qt.AlignRight) === mirrored

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding,
                             implicitIndicatorHeight + topPadding + bottomPadding)

    padding: compact || (__inList && __list.compact) ? 16 : 20
    spacing: 8
    hoverEnabled: true
    font.pixelSize: Tokens.fontSize

    indicator: SwitchIndicator {
        x: control.__indicatorLeft ? control.leftPadding : control.width - width - control.rightPadding
        y: control.topPadding
        checked: control.checked
        mirrored: control.mirrored
        dark: control.__dark
        intent: control.Blueprint.intent
        hovered: control.hovered
        pressed: control.down
        disabled: !control.enabled
        focusVisible: control.visualFocus
    }

    contentItem: Text {
        leftPadding: control.__indicatorLeft ? control.indicator.width + control.spacing : 0
        rightPadding: control.__indicatorLeft ? 0 : control.indicator.width + control.spacing
        text: control.text
        font: control.font
        color: control.enabled ? Tokens.of(control.__dark).text : Tokens.of(control.__dark).textDisabled
        wrapMode: Text.Wrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 18
    }

    background: CardBackground {
        dark: control.__dark
        elevation: control.elevation
        interactive: control.enabled
        hovered: control.hovered
        pressed: control.down
        selected: control.showAsSelectedWhenChecked && control.checked
        list: control.__list
        first: control.Positioner.isFirstItem
        last: control.Positioner.isLastItem
    }
}
