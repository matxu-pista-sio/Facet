// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// ComboBox drawn as a Blueprint HTMLSelect (spec section 6) whose list opens
// in a Blueprint menu popover (sections 15 and 16).
//
//     ComboBox { model: ["Apple", "Banana", "Cherry"] }
//     ComboBox { model: fruits; Blueprint.variant: Blueprint.Minimal }
//     ComboBox { editable: true; model: ["One", "Two"] }   // input look
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.ComboBox {
    id: control

    readonly property ThemeTokens __t: Tokens.of(Blueprint.dark)
    readonly property int __height: Tokens.controlHeight(Blueprint.size)
    readonly property bool __large: Blueprint.size === Blueprint.Large
    readonly property int __variant: flat && Blueprint.variant === Blueprint.Solid ? Blueprint.Minimal
                                   : Blueprint.variant === Blueprint.Outlined ? Blueprint.Solid
                                   : Blueprint.variant
    readonly property string __state: !enabled ? "disabled" : (pressed || popup.visible) ? "pressed"
                                    : hovered ? "hover" : "rest"
    readonly property var __colors: Tokens.button(Blueprint.dark, Blueprint.NoIntent, __variant, __state)

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding,
                             implicitIndicatorHeight + topPadding + bottomPadding)

    // Like a native <select>, size to the widest item.
    implicitContentWidthPolicy: T.ComboBox.WidestTextWhenCompleted

    leftPadding: control.mirrored ? (__large ? 28 : 24) : 8
    rightPadding: control.mirrored ? 8 : (__large ? 28 : 24)
    topPadding: 0
    bottomPadding: 0

    font.pixelSize: Blueprint.size === Blueprint.Small ? Tokens.fontSizeSmall
                  : __large ? Tokens.fontSizeLarge : Tokens.fontSize

    delegate: T.ItemDelegate {
        id: row

        required property var model
        required property int index

        readonly property bool current: control.currentIndex === index
        readonly property bool dark: control.Blueprint.dark

        width: ListView.view.width
        implicitHeight: control.__large ? 40 : control.Blueprint.size === Blueprint.Small ? 24 : 30
        leftPadding: 8
        rightPadding: 8
        topPadding: 0
        bottomPadding: 0
        text: model[control.textRole]
        font: control.font
        highlighted: control.highlightedIndex === index
        hoverEnabled: control.hoverEnabled

        contentItem: Text {
            text: row.text
            font: row.font
            elide: Text.ElideRight
            verticalAlignment: Text.AlignVCenter
            color: row.current ? Tokens.intentTextColor(Blueprint.Primary, row.dark) : control.__t.text
        }

        background: Rectangle {
            radius: Tokens.radius
            color: row.down ? control.__t.rowPressed
                 : row.current ? Tokens.alpha(Colors.blue3, row.dark ? 0.2 : 0.1)
                 : row.highlighted || row.hovered ? control.__t.rowHover
                 : "transparent"
        }
    }

    indicator: Icon {
        x: control.mirrored ? (control.__large ? 12 : 8) : control.width - width - (control.__large ? 12 : 8)
        y: (control.height - height) / 2
        name: "double-caret-vertical"
        color: control.enabled ? control.__t.icon : control.__t.textDisabled
    }

    contentItem: T.TextField {
        leftPadding: 0
        rightPadding: 0
        topPadding: 0
        bottomPadding: 0

        text: control.editable ? control.editText : control.displayText

        enabled: control.editable
        autoScroll: control.editable
        readOnly: control.down
        inputMethodHints: control.inputMethodHints
        validator: control.validator
        selectByMouse: control.selectTextByMouse

        font: control.font
        color: control.enabled ? (control.editable ? control.__t.text : control.__colors.text) : control.__t.textDisabled
        selectionColor: Qt.rgba(125 / 255, 188 / 255, 1, 0.6)
        selectedTextColor: color
        verticalAlignment: Text.AlignVCenter
    }

    background: Item {
        implicitWidth: control.editable ? 180 : control.__height
        implicitHeight: control.__height

        // Closed select: a solid (or minimal) default button.
        ButtonBackground {
            visible: !control.editable
            anchors.fill: parent
            colors: control.enabled ? control.__colors
                  : ({ background: control.Blueprint.dark ? Tokens.alpha(Colors.gray3, 0.04)
                                                          : Tokens.alpha(Colors.lightGray1, 0.5),
                       text: control.__t.textDisabled, icon: control.__t.textDisabled,
                       border: "transparent" })
            dark: control.Blueprint.dark
            variant: control.__variant
            state_: control.__state
            focusVisible: control.visualFocus
        }

        // Editable combo box: an input.
        InputBackground {
            visible: control.editable
            anchors.fill: parent
            dark: control.Blueprint.dark
            intent: control.Blueprint.intent
            focused: control.activeFocus
            enabled: control.enabled
        }
    }

    popup: T.Popup {
        y: control.height + 4
        width: Math.max(control.width, 180)
        height: Math.min(contentItem.implicitHeight + topPadding + bottomPadding,
                         (T.Overlay.overlay ? T.Overlay.overlay.height : control.height * 10)
                         - topMargin - bottomMargin)
        topMargin: 8
        bottomMargin: 8
        padding: 4

        enter: Transition {
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Tokens.transitionDuration }
        }
        exit: Transition {
            NumberAnimation { property: "opacity"; from: 1; to: 0; duration: Tokens.transitionDuration }
        }

        contentItem: ListView {
            clip: true
            implicitHeight: contentHeight
            model: control.delegateModel
            currentIndex: control.highlightedIndex
            highlightMoveDuration: 0
            boundsBehavior: Flickable.StopAtBounds
        }

        background: SurfaceBackground {
            color: control.__t.popover
            dark: control.Blueprint.dark
            elevation: 3
            outerBorder: control.Blueprint.dark ? "#5e6064" : "transparent"
        }
    }
}
