// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Form.Item: a label, the field(s), and help / extra text.
//
//     FormItem {
//         label: "Username"
//         required: true
//         Input { Layout.fillWidth: true; prefixIcon: "UserOutlined" }
//     }
//     FormItem {
//         label: "Password"
//         Ant.status: Ant.Error          // antd validateStatus
//         hasFeedback: true
//         help: "Please input your password!"
//         Input { Layout.fillWidth: true; password: true }
//     }
//     FormItem { layout: Qt.Vertical; label: "Note"; TextArea { Layout.fillWidth: true } }
//
// Children are laid out in a row (use Layout.fillWidth). In horizontal forms
// an item without a label keeps the label column. Ant.status set on
// the FormItem is passed on to the controls inside it; with hasFeedback an
// Input also shows the status icon. Stack items in a ColumnLayout with
// spacing Ant.token.marginLG (antd's itemMarginBottom, 24px).
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Facet.Ant

Item {
    id: root

    property string label
    property bool required
    property bool colon: true
    property string help
    property string extra
    property bool hasFeedback
    // Qt.Horizontal (label left of the field) or Qt.Vertical (label above it).
    property int layout: Qt.Horizontal
    property real labelWidth: 100
    // Horizontal label alignment: Qt.AlignRight (antd default) or Qt.AlignLeft.
    property int labelAlignment: Qt.AlignRight
    default property alias content: field.data

    readonly property AntToken __t: Ant.token
    readonly property bool __horizontal: layout === Qt.Horizontal
    readonly property color __helpColor: Ant.status === Ant.Error ? __t.colorError
                                       : Ant.status === Ant.Warning ? __t.colorWarning
                                       : __t.colorTextDescription

    implicitWidth: grid.implicitWidth
    implicitHeight: grid.implicitHeight

    function __applyStatus() {
        for (const child of field.children)
            child.Ant.status = root.Ant.status
    }
    Ant.onStatusChanged: __applyStatus()
    Component.onCompleted: __applyStatus()

    GridLayout {
        id: grid
        anchors.fill: parent
        columns: root.__horizontal ? 2 : 1
        columnSpacing: 0
        rowSpacing: 0

        // ---- Label ------------------------------------------------------------
        // In horizontal forms an item without a label keeps the empty label
        // column, so its field lines up with the others (antd's wrapperCol offset).
        Item {
            visible: root.label.length > 0 || (root.__horizontal && root.labelWidth > 0)
            Layout.preferredWidth: root.__horizontal ? root.labelWidth : -1
            Layout.fillWidth: !root.__horizontal
            Layout.alignment: Qt.AlignTop
            implicitWidth: labelRow.implicitWidth
            // labelHeight = controlHeight; vertical: label line plus paddingXS below.
            implicitHeight: root.__horizontal ? root.__t.controlHeight
                                              : labelRow.implicitHeight + root.__t.paddingXS

            Row {
                id: labelRow
                anchors.verticalCenter: root.__horizontal ? parent.verticalCenter : undefined
                anchors.top: root.__horizontal ? undefined : parent.top
                x: root.__horizontal && root.labelAlignment === Qt.AlignRight
                   ? parent.width - width : 0

                Text {
                    visible: root.required
                    text: "*"
                    rightPadding: root.__t.marginXXS
                    font.pixelSize: root.__t.fontSize
                    font.family: "sans-serif"
                    color: root.__t.colorError
                    anchors.verticalCenter: parent.verticalCenter
                }
                Text {
                    text: root.label
                    font.pixelSize: root.__t.fontSize
                    color: root.__t.colorTextHeading
                    anchors.verticalCenter: parent.verticalCenter
                }
                // ':' with marginInlineStart 2 and marginInlineEnd 8; hidden when
                // vertical, a plain gap without colon.
                Text {
                    text: root.colon && root.__horizontal ? ":" : " "
                    leftPadding: root.__t.marginXXS / 2
                    rightPadding: root.__t.marginXS
                    visible: root.__horizontal && root.label.length > 0
                    font.pixelSize: root.__t.fontSize
                    color: root.__t.colorTextHeading
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }

        // ---- Control ----------------------------------------------------------
        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignTop
            spacing: 0

            RowLayout {
                id: field
                Layout.fillWidth: true
                Layout.minimumHeight: root.__t.controlHeight
                spacing: root.__t.marginXS
                onChildrenChanged: root.__applyStatus()
            }

            Text {
                visible: root.help.length > 0
                Layout.fillWidth: true
                text: root.help
                wrapMode: Text.Wrap
                font.pixelSize: root.__t.fontSize
                lineHeightMode: Text.FixedHeight
                lineHeight: root.__t.fontSize * root.__t.lineHeight
                color: root.__helpColor
                opacity: visible ? 1 : 0

                Behavior on color {
                    ColorAnimation { duration: root.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: root.__t.motionEaseOut }
                }
                Behavior on opacity {
                    NumberAnimation { duration: root.__t.motionDurationMid; easing.type: Easing.Bezier; easing.bezierCurve: root.__t.motionEaseOut }
                }
            }

            Text {
                visible: root.extra.length > 0
                Layout.fillWidth: true
                Layout.minimumHeight: root.__t.controlHeightSM
                text: root.extra
                wrapMode: Text.Wrap
                font.pixelSize: root.__t.fontSize
                lineHeightMode: Text.FixedHeight
                lineHeight: root.__t.fontSize * root.__t.lineHeight
                color: root.__t.colorTextDescription
            }
        }
    }
}
