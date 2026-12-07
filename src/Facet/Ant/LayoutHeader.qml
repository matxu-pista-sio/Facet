// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Layout.Header: the top bar of a page layout.
//
//     ColumnLayout {
//         LayoutHeader {
//             Layout.fillWidth: true
//             RowLayout { anchors.fill: parent; Label { text: "App"; color: "white" } }
//         }
//         LayoutContent { Layout.fillWidth: true; Layout.fillHeight: true }
//         LayoutFooter { Layout.fillWidth: true; Label { text: "Footer" } }
//     }
//
// headerHeight is 2 x controlHeight (64px), padding 0 50px and the
// background antd's headerBg (#001529). QML has no Layout container
// (the name belongs to QtQuick.Layouts), so arrange the pieces with
// ColumnLayout / RowLayout.
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.Pane {
    id: control

    // antd Layout headerBg.
    property color color: "#001529"

    readonly property AntToken __t: Ant.token

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            contentWidth + leftPadding + rightPadding)
    implicitHeight: __t.controlHeight * 2
    topPadding: 0
    bottomPadding: 0
    leftPadding: Math.round(__t.controlHeightLG * 1.25)
    rightPadding: leftPadding
    font.pixelSize: __t.fontSize

    background: Rectangle {
        color: control.color
    }
}
