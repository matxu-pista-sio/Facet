// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint Dialog (spec section 18): 500px wide, a white header with an
// optional icon, the title and a close button, 16px body margins and a
// footer with the buttons on the right. Opens with Blueprint's 300 ms bounce.
//
//     Dialog {
//         title: "Delete project?"
//         iconName: "trash"                // Blueprint icon in the header
//         standardButtons: Dialog.Ok | Dialog.Cancel
//         Label { text: "This cannot be undone." }
//     }
//
// iconName and closeButtonVisible are Facet.Blueprint additions; with
// `import QtQuick.Controls` they work at run time, `import Facet.Blueprint`
// also makes them known to qmllint.
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.Dialog {
    id: control

    // Blueprint icon shown before the title.
    property string iconName
    // Show the "cross" close button in the header (Blueprint's isCloseButtonShown).
    property bool closeButtonVisible: true

    readonly property ThemeTokens __t: Tokens.of(Blueprint.dark)

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding,
                            implicitHeaderWidth,
                            implicitFooterWidth)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding
                             + (implicitHeaderHeight > 0 ? implicitHeaderHeight + spacing : 0)
                             + (implicitFooterHeight > 0 ? implicitFooterHeight + spacing : 0))

    // Popups attach to their window's Blueprint object, so a theme set on a
    // Page would not reach them. Follow the item the popup belongs to instead,
    // like Blueprint's `inheritDarkTheme` (a binding on the popup overrides it).
    Blueprint.theme: parent ? parent.Blueprint.theme : Blueprint.System

    padding: 16
    spacing: 0
    font.pixelSize: Tokens.fontSize

    enter: Transition {
        NumberAnimation { property: "scale"; from: 0.5; to: 1; duration: 300; easing.type: Easing.Bezier; easing.bezierCurve: Tokens.bounceCurve }
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 300; easing.type: Easing.Bezier; easing.bezierCurve: Tokens.easeCurve }
    }
    exit: Transition {
        NumberAnimation { property: "scale"; from: 1; to: 0.9; duration: Tokens.layoutTransitionDuration }
        NumberAnimation { property: "opacity"; from: 1; to: 0; duration: Tokens.layoutTransitionDuration }
    }

    background: SurfaceBackground {
        implicitWidth: 500
        color: control.__t.dialog
        dark: control.Blueprint.dark
        elevation: 3
        radius: Tokens.radius
    }

    header: Rectangle {
        visible: control.title.length > 0
        implicitHeight: 40
        // From implicit sizes: the title fills the row, so the row's own
        // width would keep the dialog at any width it once had.
        implicitWidth: 16 + 4 + (control.iconName.length > 0 ? Tokens.iconSize + headerRow.spacing : 0)
                       + titleText.implicitWidth
                       + (closeButton.visible ? closeButton.implicitWidth + headerRow.spacing : 0)
        color: control.__t.dialogHeader
        topLeftRadius: Tokens.radius
        topRightRadius: Tokens.radius
        // Dark: the surface ring stays visible around the header.
        border.width: control.Blueprint.dark ? 1 : 0
        border.color: control.__t.divider

        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 1
            color: control.__t.divider
        }

        Row {
            id: headerRow
            anchors.fill: parent
            anchors.leftMargin: 16
            anchors.rightMargin: 4
            spacing: 8

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                visible: control.iconName.length > 0
                name: control.iconName
                color: control.__t.icon
            }
            Text {
                id: titleText
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - x - (closeButton.visible ? closeButton.width + parent.spacing : 0)
                text: control.title
                elide: Text.ElideRight
                color: control.__t.text
                font.pixelSize: Tokens.fontSize
                font.weight: Font.DemiBold
            }
            Button {
                id: closeButton
                anchors.verticalCenter: parent.verticalCenter
                visible: control.closeButtonVisible
                icon.name: "cross"
                flat: true
                focusPolicy: Qt.NoFocus
                Accessible.name: qsTr("Close")
                onClicked: control.reject()
            }
        }
    }

    footer: DialogButtonBox {
        visible: count > 0
    }

    T.Overlay.modal: OverlayBackdrop { }
    T.Overlay.modeless: Rectangle { color: "transparent" }
}
