// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint CheckboxCard: a card that is one big checkbox (spec section 40).
// Clicking anywhere on the card toggles it; when checked it is drawn
// selected. It is a CheckBox, so checked, checkState, tristate, toggled() and
// ButtonGroup work as usual.
//
//     CheckboxCard { text: "Email me a weekly summary"; checked: true }
//     CheckboxCard { text: "Compact"; compact: true; alignIndicator: Qt.AlignRight }
//     CardList { CheckboxCard { text: "Row one" } CheckboxCard { text: "Row two" } }
//
// alignIndicator: Qt.AlignLeft (the default here) puts the box before the
// label, Qt.AlignRight at the far end. showAsSelectedWhenChecked: false keeps
// the plain card look when checked.
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.CheckBox {
    id: control

    property bool showAsSelectedWhenChecked: true
    property int alignIndicator: Qt.AlignLeft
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

    indicator: SelectionIndicator {
        x: control.__indicatorLeft ? control.leftPadding : control.width - width - control.rightPadding
        y: control.topPadding
        size: 16
        checkState: control.checkState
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
