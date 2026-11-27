// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint Alert: a small modal dialog with an icon, a message and a
// confirm (plus optional cancel) button (spec section 20).
//
//     Alert {
//         id: deleteAlert
//         Blueprint.intent: Blueprint.Danger
//         iconName: "trash"
//         text: "Are you sure you want to move this file to Trash?"
//         confirmButtonText: "Move to Trash"
//         cancelButtonText: "Cancel"
//         onAccepted: fileModel.trash(currentFile)
//     }
//     Button { text: "Delete"; onClicked: deleteAlert.open() }
//
// Extra children are placed under the message.
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Facet.Blueprint

T.Dialog {
    id: control

    // The message.
    property string text
    // Blueprint icon name shown at 20px left of the message.
    property string iconName
    property string confirmButtonText: qsTr("OK")
    // An empty string hides the cancel button.
    property string cancelButtonText
    // Shows a spinner on the confirm button.
    property bool loading
    default property alias extraContent: extra.data

    readonly property ThemeTokens __t: Tokens.of(Blueprint.dark)

    parent: T.Overlay.overlay
    x: parent ? Math.round((parent.width - width) / 2) : 0
    y: parent ? Math.round((parent.height - height) / 2) : 0
    // Blueprint alerts are max-width 400 and wrap their text, so in practice
    // they are 400 wide.
    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset, 400)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    modal: true
    padding: 20
    font.pixelSize: Tokens.fontSize
    closePolicy: cancelButtonText.length > 0 ? T.Popup.CloseOnEscape : T.Popup.NoAutoClose

    contentItem: ColumnLayout {
        spacing: 12

        RowLayout {
            spacing: 20
            Layout.fillWidth: true

            Icon {
                Layout.alignment: Qt.AlignTop
                visible: control.iconName.length > 0
                name: control.iconName
                size: 20
                Blueprint.intent: control.Blueprint.intent
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 8
                Text {
                    Layout.fillWidth: true
                    visible: text.length > 0
                    text: control.text
                    font: control.font
                    color: control.__t.text
                    wrapMode: Text.Wrap
                    lineHeight: 18
                    lineHeightMode: Text.FixedHeight
                }
                Item {
                    id: extra
                    Layout.fillWidth: true
                    visible: children.length > 0
                    implicitWidth: childrenRect.width
                    implicitHeight: childrenRect.height
                }
            }
        }

        RowLayout {
            Layout.alignment: Qt.AlignRight
            layoutDirection: Qt.RightToLeft
            spacing: 8

            Button {
                text: control.confirmButtonText
                Blueprint.intent: control.Blueprint.intent
                Blueprint.loading: control.loading
                onClicked: control.accept()
            }
            Button {
                visible: control.cancelButtonText.length > 0
                text: control.cancelButtonText
                enabled: !control.loading
                onClicked: control.reject()
            }
        }
    }

    background: SurfaceBackground {
        color: control.__t.dialog
        dark: control.Blueprint.dark
        elevation: 3
        radius: Tokens.radius
    }

    T.Overlay.modal: Rectangle {
        color: Tokens.alpha(Colors.black, 0.7)
        Behavior on opacity { NumberAnimation { duration: 200 } }
    }

    enter: Transition {
        NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 300; easing.type: Easing.Bezier; easing.bezierCurve: Tokens.easeCurve }
        NumberAnimation { property: "scale"; from: 0.5; to: 1; duration: 300; easing.type: Easing.Bezier; easing.bezierCurve: Tokens.bounceCurve }
    }
    exit: Transition {
        NumberAnimation { property: "opacity"; from: 1; to: 0; duration: 300; easing.type: Easing.Bezier; easing.bezierCurve: Tokens.easeCurve }
        NumberAnimation { property: "scale"; from: 1; to: 0.5; duration: 300; easing.type: Easing.Bezier; easing.bezierCurve: Tokens.bounceCurve }
    }
}
