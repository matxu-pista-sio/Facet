// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// CheckDelegate: a list row with an antd checkbox on the right, drawn like
// an antd dropdown menu item (32px, borderRadiusSM, hover and highlight
// backgrounds).
//
//     ListView { delegate: CheckDelegate { required property string modelData; text: modelData } }
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.CheckDelegate {
    id: control

    readonly property AntToken __t: Ant.token

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding,
                             implicitIndicatorHeight + topPadding + bottomPadding)

    topPadding: (__t.controlHeight - __t.fontSize * __t.lineHeight) / 2
    bottomPadding: topPadding
    leftPadding: __t.controlPaddingHorizontal
    rightPadding: __t.controlPaddingHorizontal
    spacing: __t.marginXS
    font.pixelSize: __t.fontSize
    icon.width: __t.fontSize
    icon.height: __t.fontSize

    onClicked: {
        if (Ant.wave)
            checkIndicator.wave()
    }

    contentItem: SelectionDelegateLabel {
        leftPadding: control.mirrored ? control.indicator.width + control.spacing : 0
        rightPadding: !control.mirrored ? control.indicator.width + control.spacing : 0
        mirrored: control.mirrored
        text: control.text
        iconName: control.icon.name
        iconSource: control.icon.source
        iconSize: control.icon.width
        spacing: control.spacing
        font: control.font
        color: control.enabled ? control.__t.colorText : control.__t.colorTextDisabled
    }

    indicator: SelectionCheckIndicator {
        id: checkIndicator
        x: control.mirrored ? control.leftPadding : control.width - width - control.rightPadding
        y: control.topPadding + (control.availableHeight - height) / 2
        token: control.__t
        checkState: control.checkState
        hovered: control.hovered && control.enabled
        enabled: control.enabled
    }

    background: SelectionDelegateBackground {
        token: control.__t
        hovered: control.hovered
        highlighted: control.highlighted
        enabled: control.enabled
        focusVisible: control.visualFocus
    }
}
