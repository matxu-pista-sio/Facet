// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Statistic: a title over a large formatted number.
//
//     Statistic { title: "Active Users"; value: 112893 }
//     Statistic { title: "Account Balance (CNY)"; value: 112893; precision: 2 }
//     Statistic {
//         title: "Active"; value: 11.28; precision: 2
//         valueColor: "#3f8600"; prefixIcon: "ArrowUpOutlined"; suffix: "%"
//     }
//     Statistic { title: "Status"; text: "Online" }
//
// The integer part gets groupSeparator (","), the decimal part
// decimalSeparator (".") and `precision` digits (-1 keeps the value as is).
// `text` shows a string instead of a number. Title: colorTextDescription;
// value: fontSizeHeading3 in colorTextHeading unless valueColor is set.
import QtQuick
import Facet.Ant

Item {
    id: root

    property string title
    property real value: 0
    property string text
    property int precision: -1
    property string groupSeparator: ","
    property string decimalSeparator: "."
    property string prefix
    property string prefixIcon
    property string suffix
    property string suffixIcon
    property color valueColor: __t.colorTextHeading
    property int valueFontSize: __t.fontSizeHeading3

    readonly property AntToken __t: Ant.token
    readonly property string formatted: {
        if (text.length > 0)
            return text
        const negative = value < 0
        let digits = precision >= 0 ? Math.abs(value).toFixed(precision) : String(Math.abs(value))
        let [integer, decimals] = digits.split(".")
        integer = integer.replace(/\B(?=(\d{3})+(?!\d))/g, groupSeparator)
        return (negative ? "-" : "") + integer + (decimals !== undefined ? decimalSeparator + decimals : "")
    }

    implicitWidth: Math.max(titleLabel.visible ? titleLabel.implicitWidth : 0, content.implicitWidth)
    implicitHeight: (titleLabel.visible ? titleLabel.implicitHeight + __t.marginXXS : 0) + content.implicitHeight

    Text {
        id: titleLabel
        visible: root.title.length > 0
        text: root.title
        color: root.__t.colorTextDescription
        font.pixelSize: root.__t.fontSize
        lineHeightMode: Text.FixedHeight
        lineHeight: Math.round(root.__t.fontSize * root.__t.lineHeight)
        verticalAlignment: Text.AlignVCenter
    }

    Row {
        id: content
        y: titleLabel.visible ? titleLabel.implicitHeight + root.__t.marginXXS : 0
        height: Math.round(root.valueFontSize * root.__t.lineHeight)
        spacing: root.__t.marginXXS

        Icon {
            visible: root.prefixIcon.length > 0
            anchors.verticalCenter: parent.verticalCenter
            name: root.prefixIcon
            size: root.valueFontSize
            color: root.valueColor
        }
        Text {
            visible: root.prefix.length > 0
            anchors.verticalCenter: parent.verticalCenter
            text: root.prefix
            color: root.valueColor
            font.pixelSize: root.valueFontSize
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.formatted
            color: root.valueColor
            font.pixelSize: root.valueFontSize
        }
        Text {
            visible: root.suffix.length > 0
            anchors.verticalCenter: parent.verticalCenter
            text: root.suffix
            color: root.valueColor
            font.pixelSize: root.valueFontSize
        }
        Icon {
            visible: root.suffixIcon.length > 0
            anchors.verticalCenter: parent.verticalCenter
            name: root.suffixIcon
            size: root.valueFontSize
            color: root.valueColor
        }
    }
}
