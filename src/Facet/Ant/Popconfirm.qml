// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// antd Popconfirm: a small popover asking to confirm an action, with a
// colorWarning icon, a title, an optional description and small Cancel / OK
// buttons. It opens when the item it is declared in is clicked.
//
//     Button {
//         text: "Delete"
//         Ant.danger: true
//         Popconfirm {
//             title: "Delete the task"
//             description: "Are you sure to delete this task?"
//             onConfirmed: model.remove(index)
//         }
//     }
pragma ComponentBehavior: Bound
import QtQuick
import Facet.Ant

Popover {
    id: control

    property string description
    property string okText: qsTr("OK")
    property string cancelText: qsTr("Cancel")
    // Ant.type of the OK button (antd `okType`).
    property int okType: Ant.Primary
    property bool okDanger: false
    property bool showCancel: true
    property string iconName: "ExclamationCircleFilled"
    property color iconColor: __t.colorWarning

    signal confirmed()
    signal cancelled()

    trigger: "click"
    __showTitle: false

    Column {
        spacing: control.__t.marginXS

        Row {
            spacing: control.__t.marginXS

            Icon {
                y: Math.round((titleText.implicitHeight - height) / 2)
                name: control.iconName
                size: control.__t.fontSize
                color: control.iconColor
            }
            Column {
                spacing: control.__t.marginXXS
                Text {
                    id: titleText
                    text: control.title
                    color: control.__t.colorTextHeading
                    font.pixelSize: control.__t.fontSize
                    // A lone title is not bold (antd :only-child).
                    font.weight: control.description.length > 0 ? control.__t.fontWeightStrong : Font.Normal
                }
                Text {
                    visible: control.description.length > 0
                    text: control.description
                    color: control.__t.colorText
                    font.pixelSize: control.__t.fontSize
                }
            }
        }

        Row {
            id: buttons
            x: parent.width - width
            spacing: control.__t.marginXS
            Ant.size: Ant.Small

            Button {
                objectName: "cancelButton"
                visible: control.showCancel
                text: control.cancelText
                onClicked: {
                    control.cancelled()
                    control.close()
                }
            }
            Button {
                objectName: "okButton"
                text: control.okText
                Ant.type: control.okType
                Ant.danger: control.okDanger
                onClicked: {
                    control.confirmed()
                    control.close()
                }
            }
        }
    }
}
