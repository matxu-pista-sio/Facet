// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// One view of a PanelStack (spec section 40): the surface, a 30px header with
// the back button (chevron-left and the previous panel's title) and the
// centered title, and the panel itself below. Created by PanelStack.
pragma ComponentBehavior: Bound
import QtQuick
import Facet.Blueprint

Item {
    id: root

    property PanelStack stack: null
    property string title
    property string previousTitle
    property bool showHeader: true
    property bool canGoBack
    property Component panelComponent: null
    property var panelProperties: ({})
    // The panel created from panelComponent.
    property Item panel: null

    signal backRequested()

    readonly property bool __dark: Blueprint.dark
    readonly property ThemeTokens __t: Tokens.of(__dark)

    Component.onCompleted: {
        if (!panelComponent)
            return
        const created = panelComponent.createObject(body, panelProperties || {}) as Item
        if (!created) {
            console.warn("PanelStack: a panel must be an Item:", panelComponent.errorString())
            return
        }
        created.width = Qt.binding(() => body.width)
        created.height = Qt.binding(() => body.height)
        __giveStack(created)
        panel = created
    }

    // Panels that declare a `panelStack` property get the PanelStack.
    function __giveStack(target: var) {
        if (target.panelStack !== undefined)
            target.panelStack = stack
    }

    Rectangle {
        anchors.fill: parent
        color: root.__t.surface
    }
    // Blueprint's views overlap by 1px; the edge line shows while they slide.
    Rectangle {
        x: root.LayoutMirroring.enabled ? -1 : parent.width
        width: 1
        height: parent.height
        color: Tokens.alpha(Colors.black, 0.15)
    }

    Item {
        id: header
        visible: root.showHeader
        width: parent.width
        height: visible ? 30 : 0
        z: 1

        Button {
            id: backButton
            visible: root.canGoBack
            x: root.LayoutMirroring.enabled ? parent.width - width - 4 : 4
            anchors.verticalCenter: parent.verticalCenter
            text: root.previousTitle
            icon.name: "chevron-left"
            flat: true
            Blueprint.size: Blueprint.Small
            Blueprint.alignText: Qt.AlignLeft
            leftPadding: 2
            rightPadding: 8
            spacing: 2
            focusPolicy: Qt.TabFocus
            Accessible.name: qsTr("Back to %1").arg(root.previousTitle)
            onClicked: root.backRequested()
        }

        Text {
            id: titleText
            // Centered, but never over the back button.
            readonly property real reserved: backButton.visible ? backButton.width + 8 : 4
            width: Math.min(implicitWidth, parent.width - 2 * reserved)
            x: (parent.width - width) / 2
            anchors.verticalCenter: parent.verticalCenter
            text: root.title
            font.pixelSize: Tokens.fontSize
            font.weight: Font.DemiBold
            color: root.__t.text
            elide: Text.ElideRight
        }

        // box-shadow: 0 1px divider, just below the header.
        Rectangle {
            y: parent.height
            width: parent.width
            height: 1
            color: root.__t.divider
        }
    }

    Item {
        id: body
        anchors.top: header.bottom
        anchors.bottom: parent.bottom
        width: parent.width
    }
}
