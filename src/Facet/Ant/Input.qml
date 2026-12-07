// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Input with its extras: a TextField plus prefix / suffix,
// addons, a clear button, a character count and a password toggle.
//
//     Input { placeholderText: "Username"; prefixIcon: "UserOutlined" }
//     Input { addonBefore: "http://"; addonAfter: ".com"; text: "mysite" }
//     Input { allowClear: true; showCount: true; maximumLength: 20 }
//     Input { password: true; placeholderText: "Password" }
//     Input { prefix: Label { text: "¥" }; suffix: Label { text: "RMB" } }
//
// prefixIcon / suffixIcon take Ant icon names; prefix / suffix take items;
// addonBefore / addonAfter take a string or an item (e.g. a ComboBox).
// Inside a FormItem with hasFeedback, the status icon is shown as a suffix.
pragma ComponentBehavior: Bound
import QtQuick
import Facet.Ant

TextField {
    id: control

    property string prefixIcon
    property string suffixIcon
    property Item prefix: null
    property Item suffix: null
    property var addonBefore
    property var addonAfter
    property bool allowClear
    property bool showCount
    property bool password
    property bool passwordVisible

    // Emitted after the clear button emptied the field.
    signal cleared()

    // Status: the input's own Ant.status, else the enclosing FormItem's.
    readonly property FormItem __formItem: __findFormItem()
    readonly property int __status: Ant.status !== Ant.NoStatus ? Ant.status
                                  : __formItem ? __formItem.Ant.status : Ant.NoStatus
    readonly property bool __feedback: __formItem !== null && __formItem.hasFeedback && __status !== Ant.NoStatus
    readonly property bool __hasBefore: addonBefore !== undefined && addonBefore !== null && addonBefore !== ""
    readonly property bool __hasAfter: addonAfter !== undefined && addonAfter !== null && addonAfter !== ""
    readonly property real __affixGap: __t.paddingXXS
    readonly property real __addonPadding: (Ant.size === Ant.Small ? __t.controlPaddingHorizontalSM : __t.paddingSM) - __t.lineWidth
    readonly property color __affixColor: enabled ? __statusColors.affix : __t.colorTextDisabled

    readonly property InputColors __statusColors: InputColors {
        token: control.__t
        variant: control.Ant.variant
        status: control.__status
        hovered: control.hovered
        focused: control.activeFocus
        enabled: control.enabled
    }

    function __findFormItem(): FormItem {
        for (let p = parent; p; p = p.parent) {
            const item = p as FormItem
            if (item)
                return item
        }
        return null
    }

    leftInset: __hasBefore ? beforeBox.width : 0
    rightInset: __hasAfter ? afterBox.width : 0
    leftPadding: leftInset + __paddingInline + (prefixRow.width > 0 ? prefixRow.width + __affixGap : 0)
    rightPadding: rightInset + __paddingInline + (suffixRow.width > 0 ? suffixRow.width + __affixGap : 0)
    echoMode: password && !passwordVisible ? TextInput.Password : TextInput.Normal

    // The input's own colors follow the resolved status (FormItem included).
    __colors.status: __status

    // Square the corners that touch an addon.
    Binding {
        target: control.background
        property: "topLeftRadius"
        value: 0
        when: control.__hasBefore
    }
    Binding {
        target: control.background
        property: "bottomLeftRadius"
        value: 0
        when: control.__hasBefore
    }
    Binding {
        target: control.background
        property: "topRightRadius"
        value: 0
        when: control.__hasAfter
    }
    Binding {
        target: control.background
        property: "bottomRightRadius"
        value: 0
        when: control.__hasAfter
    }

    // ---- Addons: gray boxes joined to the input ----------------------------
    // antd draws addons without their inner border (border-inline-end: 0), so
    // the input's own border is the seam. Each box clips its inner edge away.
    // (A child below the background, z < -1, would hide TextInput's text.)

    component AddonBox: Item {
        id: box
        required property var content
        required property bool before

        readonly property real contentWidth: textItem.visible ? textItem.implicitWidth
                                           : (content as Item) ? (content as Item).implicitWidth : 0

        visible: content !== undefined && content !== null && content !== ""
        width: visible ? Math.ceil(contentWidth + 2 * control.__addonPadding + control.__t.lineWidth) : 0
        height: control.height
        clip: true

        Rectangle {
            // Wider than the box by the inner border and radius, which are clipped.
            x: box.before ? 0 : -(control.__t.lineWidth + control.__radius)
            width: box.width + control.__t.lineWidth + control.__radius
            height: box.height
            radius: control.__radius
            color: control.__statusColors.addonBackground
            border.width: control.__t.lineWidth
            border.color: control.__statusColors.addonBorder
        }

        Text {
            id: textItem
            visible: typeof box.content === "string"
            x: box.before ? control.__t.lineWidth + control.__addonPadding : control.__addonPadding
            anchors.verticalCenter: parent.verticalCenter
            text: visible ? box.content : ""
            font: control.font
            color: control.__statusColors.addonText
        }

        onContentChanged: {
            const item = content as Item
            if (item) {
                item.parent = box
                item.anchors.centerIn = box
            }
        }
        Component.onCompleted: contentChanged()
    }

    AddonBox {
        id: beforeBox
        content: control.addonBefore
        before: true
        x: 0
    }
    AddonBox {
        id: afterBox
        content: control.addonAfter
        before: false
        x: control.width - width
    }

    // ---- Prefix --------------------------------------------------------------

    Row {
        id: prefixRow
        x: control.leftInset + control.__paddingInline
        anchors.verticalCenter: parent.verticalCenter
        spacing: control.__t.paddingXS

        Icon {
            visible: control.prefixIcon.length > 0
            name: control.prefixIcon
            size: control.font.pixelSize
            color: control.__affixColor
        }
    }

    // ---- Suffix: clear, count, password, feedback, suffix, suffixIcon --------

    Row {
        id: suffixRow
        x: control.width - control.rightInset - control.__paddingInline - width
        anchors.verticalCenter: parent.verticalCenter
        spacing: control.__t.paddingXS

        // allowClear keeps its space while hidden (antd: visibility hidden).
        Item {
            visible: control.allowClear
            width: control.__t.fontSizeIcon
            height: control.__t.fontSizeIcon
            readonly property bool shown: control.length > 0 && control.enabled && !control.readOnly

            Icon {
                anchors.centerIn: parent
                visible: parent.shown
                name: "CloseCircleFilled"
                size: control.__t.fontSizeIcon
                color: clearArea.pressed ? control.__t.colorText
                     : clearArea.containsMouse ? control.__t.colorIcon : control.__t.colorTextQuaternary

                Behavior on color {
                    ColorAnimation { duration: control.__t.motionDurationSlow }
                }
            }
            MouseArea {
                id: clearArea
                anchors.fill: parent
                anchors.margins: -4
                enabled: parent.shown
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    control.clear()
                    control.forceActiveFocus()
                    control.cleared()
                }
            }
        }

        Text {
            visible: control.showCount
            text: control.length + (control.maximumLength < 32767 ? " / " + control.maximumLength : "")
            font: control.font
            color: control.enabled ? control.__t.colorTextDescription : control.__t.colorTextDisabled
        }

        Item {
            visible: control.password
            width: control.font.pixelSize
            height: control.font.pixelSize

            Icon {
                anchors.centerIn: parent
                name: control.passwordVisible ? "EyeOutlined" : "EyeInvisibleOutlined"
                size: control.font.pixelSize
                color: eyeArea.containsMouse && control.enabled ? control.__t.colorIconHover : control.__t.colorIcon

                Behavior on color {
                    ColorAnimation { duration: control.__t.motionDurationSlow }
                }
            }
            MouseArea {
                id: eyeArea
                anchors.fill: parent
                anchors.margins: -4
                enabled: control.enabled
                hoverEnabled: true
                cursorShape: control.enabled ? Qt.PointingHandCursor : Qt.ForbiddenCursor
                onClicked: control.passwordVisible = !control.passwordVisible
            }
        }

        Icon {
            visible: control.suffixIcon.length > 0
            name: control.suffixIcon
            size: control.font.pixelSize
            color: control.__affixColor
        }

        // Form.Item hasFeedback icon.
        Icon {
            visible: control.__feedback
            name: control.__status === Ant.Success ? "CheckCircleFilled"
                : control.__status === Ant.Warning ? "ExclamationCircleFilled"
                : control.__status === Ant.Error ? "CloseCircleFilled" : "LoadingOutlined"
            spin: control.__status === Ant.Validating
            size: control.__t.fontSize
            color: control.__status === Ant.Success ? control.__t.colorSuccess
                 : control.__status === Ant.Warning ? control.__t.colorWarning
                 : control.__status === Ant.Error ? control.__t.colorError : control.__t.colorPrimary
        }
    }

    onPrefixChanged: {
        if (prefix)
            prefix.parent = prefixRow
    }
    onSuffixChanged: {
        if (suffix)
            suffix.parent = suffixRow
    }
    Component.onCompleted: {
        prefixChanged()
        suffixChanged()
    }
}
