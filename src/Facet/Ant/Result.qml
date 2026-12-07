// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Result: the outcome of an operation, with a big status icon.
//
//     Result {
//         status: "success"
//         title: "Successfully Purchased Cloud Server ECS!"
//         subTitle: "Order number: 2017182818828182881"
//         extra: [ Button { text: "Go Console"; Ant.type: Ant.Primary }, Button { text: "Buy Again" } ]
//     }
//     Result { status: "error"; title: "Submission Failed"; Label { text: "Details..." } }
//     Result { icon: "SmileTwoTone"; title: "Great, we have done all the operations!" }
//
// status: "info" (default), "success", "warning" or "error", each with its
// 72px filled icon in the status color; `icon` replaces it with any Ant icon.
// `extra` holds the action buttons; children go in a colorFillAlter box below.
// antd's 403 / 404 / 500 illustrations are not included (they fall back to
// the warning / info / error icons).
import QtQuick
import QtQuick.Layouts
import Facet.Ant

Item {
    id: root

    property string status: "info"
    property string icon
    property string title
    property string subTitle
    property alias extra: extraRow.data
    default property alias content: bodyColumn.data

    readonly property AntToken __t: Ant.token
    readonly property string __status: status === "403" ? "warning" : status === "404" ? "info"
                                     : status === "500" ? "error" : status
    readonly property string __iconName: icon.length > 0 ? icon
                                       : __status === "success" ? "CheckCircleFilled"
                                       : __status === "error" ? "CloseCircleFilled"
                                       : __status === "warning" ? "WarningFilled" : "ExclamationCircleFilled"
    readonly property color __iconColor: __status === "success" ? __t.colorSuccess
                                       : __status === "error" ? __t.colorError
                                       : __status === "warning" ? __t.colorWarning : __t.colorInfo

    implicitWidth: layout.implicitWidth + 2 * __t.paddingXL
    implicitHeight: layout.implicitHeight + 4 * __t.paddingLG

    ColumnLayout {
        id: layout
        x: root.__t.paddingXL
        y: 2 * root.__t.paddingLG
        width: root.width - 2 * root.__t.paddingXL
        spacing: 0

        Icon {
            Layout.alignment: Qt.AlignHCenter
            Layout.bottomMargin: root.__t.paddingLG
            name: root.__iconName
            size: root.__t.fontSizeHeading3 * 3
            color: root.__iconColor
            twoToneColor: root.__iconColor
        }
        Text {
            visible: root.title.length > 0
            Layout.fillWidth: true
            Layout.topMargin: root.__t.marginXS
            Layout.bottomMargin: root.__t.marginXS
            text: root.title
            wrapMode: Text.Wrap
            horizontalAlignment: Text.AlignHCenter
            color: root.__t.colorTextHeading
            font.pixelSize: root.__t.fontSizeHeading3
            lineHeightMode: Text.FixedHeight
            lineHeight: Math.round(root.__t.fontSizeHeading3 * root.__t.lineHeightHeading3)
        }
        Text {
            visible: root.subTitle.length > 0
            Layout.fillWidth: true
            text: root.subTitle
            wrapMode: Text.Wrap
            horizontalAlignment: Text.AlignHCenter
            color: root.__t.colorTextDescription
            font.pixelSize: root.__t.fontSize
            lineHeightMode: Text.FixedHeight
            lineHeight: Math.round(root.__t.fontSize * root.__t.lineHeight)
        }
        Row {
            id: extraRow
            visible: children.length > 0
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: root.__t.paddingLG
            spacing: root.__t.paddingXS
        }
        Rectangle {
            visible: bodyColumn.children.length > 0
            Layout.fillWidth: true
            Layout.topMargin: root.__t.paddingLG
            implicitHeight: bodyColumn.implicitHeight + 2 * root.__t.paddingLG
            color: root.__t.colorFillAlter

            ColumnLayout {
                id: bodyColumn
                x: root.__t.padding * 2.5
                y: root.__t.paddingLG
                width: parent.width - 2 * x
                spacing: root.__t.marginXS
            }
        }
    }
}
