// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// One example box on an Ant gallery page, like the antd docs' code boxes:
// the demo on top, the title and description below a divider.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Facet.Ant

Rectangle {
    id: root

    property string title
    property string description
    default property alias content: flow.data
    property alias flow: flow

    Layout.fillWidth: true
    implicitHeight: layout.implicitHeight
    radius: Ant.token.borderRadiusLG
    color: Ant.token.colorBgContainer
    border.width: Ant.token.lineWidth
    border.color: Ant.token.colorSplit

    ColumnLayout {
        id: layout
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: 0

        Flow {
            id: flow
            Layout.fillWidth: true
            Layout.margins: 24
            spacing: 12
        }
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: root.Ant.token.lineWidth
            color: root.Ant.token.colorSplit
        }
        ColumnLayout {
            Layout.fillWidth: true
            Layout.margins: 16
            Layout.leftMargin: 24
            Layout.rightMargin: 24
            spacing: 4
            Label {
                text: root.title
                font.weight: Font.DemiBold
                color: root.Ant.token.colorTextHeading
            }
            Label {
                visible: text.length > 0
                Layout.fillWidth: true
                text: root.description
                wrapMode: Text.Wrap
                color: root.Ant.token.colorTextSecondary
            }
        }
    }
}
