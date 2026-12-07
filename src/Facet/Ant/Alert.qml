// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Alert: a static message box inside the page.
//
//     Alert { title: "Saved." ; type: "success"; showIcon: true }
//     Alert {
//         type: "warning"
//         title: "Storage almost full"
//         description: "Delete old snapshots to free up space."
//         showIcon: true
//         closable: true
//         onClosed: console.log("gone")
//     }
//     Alert { banner: true; title: "Scheduled maintenance tonight." }
//     Alert { title: "New version"; action: Button { text: "Update"; Ant.size: Ant.Small } }
//
// type is "success", "info" (default), "warning" or "error"; a banner
// defaults to "warning" with an icon. `title` is the antd 6 name of the old
// `message` prop, which is still accepted. Ant.variant: Ant.Filled hides the
// border. Clicking the close button emits closeClicked(), collapses the alert
// over motionDurationSlow and then emits closed() (antd onClose / afterClose).
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Facet.Ant

T.Control {
    id: control

    property string type
    property string title
    // antd 5 name of `title`.
    property string message
    property string description
    property bool banner
    property bool showIcon: banner
    // Ant icon name replacing the type's default icon.
    property string icon
    property bool closable
    // Items shown at the end of the alert (antd `action`).
    property alias action: actionSlot.data

    signal closeClicked()
    signal closed()

    // Collapses and hides the alert, like clicking its close button.
    function close() {
        if (__closing)
            return
        __closing = true
        collapse.start()
    }

    readonly property AntToken __t: Ant.token
    readonly property string __type: type.length > 0 ? type : banner ? "warning" : "info"
    readonly property string __title: title.length > 0 ? title : message
    readonly property bool __hasDescription: description.length > 0
    readonly property bool __hasTitle: __title.length > 0
    readonly property bool __hasAction: actionSlot.children.length > 0
    property bool __closing
    // 1 while shown; animates to 0 when closing (max-height, padding, opacity).
    property real __shown: 1

    readonly property color __iconColor: __type === "success" ? __t.colorSuccess
                                       : __type === "warning" ? __t.colorWarning
                                       : __type === "error" ? __t.colorError : __t.colorInfo
    readonly property color __background: __type === "success" ? __t.colorSuccessBg
                                        : __type === "warning" ? __t.colorWarningBg
                                        : __type === "error" ? __t.colorErrorBg : __t.colorInfoBg
    readonly property color __border: banner || Ant.variant === Ant.Filled ? "transparent"
                                    : __type === "success" ? __t.colorSuccessBorder
                                    : __type === "warning" ? __t.colorWarningBorder
                                    : __type === "error" ? __t.colorErrorBorder : __t.colorInfoBorder
    readonly property string __defaultIcon: __type === "success" ? "CheckCircleFilled"
                                          : __type === "warning" ? "ExclamationCircleFilled"
                                          : __type === "error" ? "CloseCircleFilled" : "InfoCircleFilled"
    // CSS line boxes: font size x lineHeight.
    readonly property real __titleSize: __hasDescription ? __t.fontSizeLG : __t.fontSize
    readonly property real __titleLine: Math.round(__titleSize * __t.lineHeight)
    readonly property real __bodyLine: Math.round(__t.fontSize * __t.lineHeight)

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: (implicitContentHeight + topPadding + bottomPadding) * __shown
    visible: __shown > 0
    clip: __shown < 1
    opacity: __shown

    // antd: 8px 12px, or 20px 24px with a description, inside a 1px border
    // (CSS border-box: the border adds to the padding).
    readonly property real __borderWidth: __border.a > 0 ? __t.lineWidth : 0
    topPadding: (__hasDescription ? __t.paddingMD : __t.paddingContentVerticalSM) + __borderWidth
    bottomPadding: topPadding
    leftPadding: (__hasDescription ? __t.paddingContentHorizontalLG : 12) + __borderWidth
    rightPadding: leftPadding

    font.pixelSize: __t.fontSize

    NumberAnimation {
        id: collapse
        target: control
        property: "__shown"
        to: 0
        duration: control.__t.motionDurationSlow
        easing.type: Easing.Bezier
        easing.bezierCurve: control.__t.motionEaseInOutCirc
        onFinished: control.closed()
    }

    background: Rectangle {
        radius: control.banner ? 0 : control.__t.borderRadiusLG
        color: control.__background
        border.width: control.__borderWidth
        border.color: control.__border
    }

    contentItem: RowLayout {
        spacing: 0

        Icon {
            visible: control.showIcon
            name: control.icon.length > 0 ? control.icon : control.__defaultIcon
            size: control.__hasDescription ? control.__t.fontSizeHeading3 : control.__t.fontSize
            color: control.__iconColor
            Layout.alignment: control.__hasDescription ? Qt.AlignTop : Qt.AlignVCenter
            // With a description the 24px icon lines up with the title's line box.
            Layout.topMargin: control.__hasDescription ? Math.max(0, (control.__titleLine - size) / 2) : 0
            Layout.rightMargin: control.__hasDescription ? control.__t.marginSM : control.__t.marginXS
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: control.__hasDescription ? Qt.AlignTop : Qt.AlignVCenter
            spacing: 0

            Text {
                visible: control.__hasTitle
                Layout.fillWidth: true
                text: control.__title
                color: control.__t.colorTextHeading
                font.family: control.font.family
                font.pixelSize: control.__titleSize
                wrapMode: Text.Wrap
                lineHeightMode: Text.FixedHeight
                lineHeight: control.__titleLine
                verticalAlignment: Text.AlignVCenter
            }
            Text {
                visible: control.__hasDescription
                Layout.fillWidth: true
                Layout.topMargin: control.__hasTitle ? control.__t.marginXS : 0
                text: control.description
                color: control.__t.colorText
                font.family: control.font.family
                font.pixelSize: control.__t.fontSize
                wrapMode: Text.Wrap
                lineHeightMode: Text.FixedHeight
                lineHeight: control.__bodyLine
                verticalAlignment: Text.AlignVCenter
            }
        }

        Row {
            id: actionSlot
            visible: control.__hasAction
            Layout.leftMargin: control.__t.marginXS
            Layout.alignment: control.__hasDescription ? Qt.AlignTop : Qt.AlignVCenter
            spacing: control.__t.marginXS
        }

        T.AbstractButton {
            id: closeButton
            visible: control.closable
            Layout.leftMargin: control.__t.marginXS
            Layout.alignment: control.__hasDescription ? Qt.AlignTop : Qt.AlignVCenter
            // Centered on the title line when there is a description.
            Layout.topMargin: control.__hasDescription ? Math.max(0, (control.__titleLine - implicitHeight) / 2) : 0
            implicitWidth: control.__t.fontSizeIcon
            implicitHeight: control.__t.fontSizeIcon
            focusPolicy: Qt.TabFocus
            Accessible.name: qsTr("Close")
            onClicked: {
                control.closeClicked()
                control.close()
            }

            contentItem: Icon {
                name: "CloseOutlined"
                size: control.__t.fontSizeIcon
                color: closeButton.hovered ? control.__t.colorIconHover : control.__t.colorIcon
                Behavior on color {
                    ColorAnimation { duration: control.__t.motionDurationMid }
                }
            }
            background: Item {
                FocusOutline {
                    visible: closeButton.visualFocus
                    targetRadius: control.__t.borderRadiusSM
                    lineWidth: control.__t.lineWidthFocus
                    border.color: control.__t.colorPrimaryBorder
                }
            }
        }
    }
}
