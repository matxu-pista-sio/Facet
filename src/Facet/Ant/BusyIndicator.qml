// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Spin indicator.
//
//     BusyIndicator { }                          // 20px
//     BusyIndicator { Ant.size: Ant.Small }      // 14px
//     BusyIndicator { Ant.size: Ant.Large }      // 32px
//
// Four colorPrimary dots, as in antd's Spin. Use the Spin component to
// cover content while it loads.
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.BusyIndicator {
    id: control

    readonly property AntToken __t: Ant.token

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    padding: 0

    contentItem: SelectionSpinDots {
        token: control.__t
        size: control.Ant.size === Ant.Small ? control.__t.controlHeightLG * 0.35
            : control.Ant.size === Ant.Large ? control.__t.controlHeight
            : control.__t.controlHeightLG / 2
        running: control.running
    }
}
