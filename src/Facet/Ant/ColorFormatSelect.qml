// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The HEX / HSB / RGB select of antd's color picker (color-picker/style/
// input.js): a borderless small Select with no padding, fontSizeSM text, the
// DownOutlined arrow 4px after it in colorTextQuaternary, and a 68px dropdown
// aligned to its right edge with 20px-line options.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.ComboBox {
    id: control

    required property AntToken token

    model: ["HEX", "HSB", "RGB"]

    implicitWidth: implicitContentWidth + leftPadding + rightPadding
    implicitHeight: Math.max(implicitBackgroundHeight, implicitContentHeight)

    leftPadding: control.mirrored ? token.fontSizeIcon + token.marginXXS : 0
    rightPadding: control.mirrored ? 0 : token.fontSizeIcon + token.marginXXS
    topPadding: 0
    bottomPadding: 0
    hoverEnabled: true
    font.pixelSize: token.fontSizeSM

    Accessible.name: qsTr("Color format")

    contentItem: Text {
        text: control.displayText
        font: control.font
        color: control.enabled ? control.token.colorText : control.token.colorTextDisabled
        verticalAlignment: Text.AlignVCenter
    }

    indicator: Icon {
        x: control.mirrored ? 0 : control.width - width
        y: (control.height - height) / 2
        name: "DownOutlined"
        size: control.token.fontSizeIcon
        color: control.enabled ? control.token.colorTextQuaternary : control.token.colorTextDisabled
    }

    background: Item {
        implicitHeight: control.token.controlHeightSM
    }

    delegate: InputOption {
        required property var modelData
        required property int index

        width: ListView.view.width
        token: control.token
        text: modelData
        selected: control.currentIndex === index
        highlighted: control.highlightedIndex === index
        font.pixelSize: control.token.fontSizeSM
        // minHeight auto: the 20px line plus the option padding.
        implicitHeight: Math.round(control.token.fontSizeSM * control.token.lineHeightSM) + 2 * topPadding
    }

    popup: InputDropdown {
        token: control.token
        x: control.mirrored ? 0 : control.width - width
        y: control.height + control.token.paddingXXS
        width: 68
        height: contentItem.implicitHeight + topPadding + bottomPadding

        contentItem: ListView {
            clip: true
            implicitHeight: contentHeight
            model: control.delegateModel
            currentIndex: control.highlightedIndex
            highlightMoveDuration: 0
            boundsBehavior: Flickable.StopAtBounds
        }
    }
}
