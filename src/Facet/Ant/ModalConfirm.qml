// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// antd Modal.confirm / Modal.info / success / error / warning: a 416px modal
// with a status icon, a title and text, and the buttons below. `type` picks
// the icon and its color; "confirm" offers OK and Cancel, the others OK only.
//
//     ModalConfirm {
//         id: confirm
//         anchors.centerIn: Overlay.overlay
//         type: "confirm"
//         title: "Do you want to delete these items?"
//         text: "When clicked the OK button, this dialog will be closed after 1 second"
//         onAccepted: model.removeSelected()
//     }
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

Dialog {
    id: control

    // "confirm", "info", "success", "error" or "warning".
    property string type: "confirm"
    property string text
    // Defaults to the icon of `type`.
    property string iconName: type === "info" ? "InfoCircleFilled"
                            : type === "success" ? "CheckCircleFilled"
                            : type === "error" ? "CloseCircleFilled" : "ExclamationCircleFilled"
    property color iconColor: type === "info" ? __t.colorInfo
                            : type === "success" ? __t.colorSuccess
                            : type === "error" ? __t.colorError : __t.colorWarning

    implicitWidth: 416
    modal: true
    closable: false
    __titleInHeader: false
    standardButtons: type === "confirm" ? T.Dialog.Ok | T.Dialog.Cancel : T.Dialog.Ok

    contentItem: Item {
        implicitWidth: icon.width + control.__t.marginSM + paragraph.implicitWidth
        implicitHeight: Math.max(icon.y + icon.height, paragraph.implicitHeight)

        Icon {
            id: icon
            // Centered on the title line: (modalTitleHeight - fontHeight) / 2.
            y: Math.round((control.__titleHeight - height) / 2)
            x: control.mirrored ? parent.width - width : 0
            name: control.iconName
            size: control.__t.fontHeight
            color: control.iconColor
        }
        Column {
            id: paragraph
            x: control.mirrored ? 0 : icon.width + control.__t.marginSM
            width: parent.width - icon.width - control.__t.marginSM
            spacing: control.__t.marginXS

            Text {
                visible: control.title.length > 0
                width: parent.width
                lineHeightMode: Text.FixedHeight
                lineHeight: control.__titleHeight
                text: control.title
                wrapMode: Text.Wrap
                color: control.__t.colorTextHeading
                font.pixelSize: control.__t.fontSizeHeading5
                font.weight: control.__t.fontWeightStrong
            }
            Text {
                visible: control.text.length > 0
                width: parent.width
                text: control.text
                wrapMode: Text.Wrap
                color: control.__t.colorText
                font.pixelSize: control.__t.fontSize
            }
        }
    }
}
