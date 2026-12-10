// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Switch.
//
//     Switch { checked: true }
//     Switch { Ant.size: Ant.Small }
//     Switch { Ant.loading: true; checked: true }
//     Switch { text: "Notifications" }          // Qt's label, beside the track
//     Switch { checkedText: "ON"; uncheckedText: "OFF" }                   // inside the track
//     Switch { checkedIcon: "CheckOutlined"; uncheckedIcon: "CloseOutlined" }
//
// Track, handle, the pressed stretch, loading and the wave follow antd's
// switch/style/index.js. A loading switch ignores clicks, like antd.
// checkedText / uncheckedText and checkedIcon / uncheckedIcon (Ant icon
// names) are antd's checkedChildren / unCheckedChildren: 12px white content
// inside the track, which grows to fit it. They are Facet.Ant additions:
// they work under `import QtQuick.Controls`, and `import Facet.Ant` also
// makes them known to qmllint.
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.Switch {
    id: control

    property string checkedText
    property string uncheckedText
    property string checkedIcon
    property string uncheckedIcon

    readonly property AntToken __t: Ant.token

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding,
                             implicitIndicatorHeight + topPadding + bottomPadding)

    padding: 0
    spacing: __t.paddingXS
    font.pixelSize: __t.fontSize

    // antd's loading switch cannot be toggled.
    checkable: !Ant.loading

    onClicked: {
        if (Ant.wave && !Ant.loading)
            switchIndicator.wave()
    }

    indicator: SelectionSwitchIndicator {
        id: switchIndicator
        x: control.text ? (control.mirrored ? control.width - width - control.rightPadding : control.leftPadding)
                        : control.leftPadding + (control.availableWidth - width) / 2
        y: control.topPadding + (control.availableHeight - height) / 2
        token: control.__t
        checked: control.checked
        hovered: control.hovered
        pressed: control.down
        enabled: control.enabled
        small: control.Ant.size === Ant.Small
        loading: control.Ant.loading
        focusVisible: control.visualFocus
        mirrored: control.mirrored
        checkedText: control.checkedText
        uncheckedText: control.uncheckedText
        checkedIcon: control.checkedIcon
        uncheckedIcon: control.uncheckedIcon
    }

    contentItem: SelectionLabel {
        leftPadding: control.indicator && !control.mirrored ? control.indicator.width + (control.text.length > 0 ? control.spacing : 0) : 0
        rightPadding: control.indicator && control.mirrored ? control.indicator.width + (control.text.length > 0 ? control.spacing : 0) : 0
        lineHeight: control.__t.lineHeight
        text: control.text
        font: control.font
        color: control.enabled ? control.__t.colorText : control.__t.colorTextDisabled
    }
}
