// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// antd Tabs nav (tabs/style): tabs 32px apart over a 1px colorBorderSecondary
// baseline, with a 2px ink bar (colorPrimary) that slides to the selected tab
// over motionDurationSlow.
//
//     TabBar {
//         TabButton { text: "Overview" }
//         TabButton { text: "Settings"; icon.name: "SettingOutlined" }
//     }
//     TabBar { card: true; ... }            // antd type="card"
//     TabBar { Ant.size: Ant.Large; ... }   // 38 / 46 / 56px line tabs
//     TabBar {                              // antd type="editable-card"
//         editable: true
//         onAddRequested: model.append(...)
//         Repeater {
//             model: tabs
//             TabButton { text: model.title; onCloseRequested: tabs.remove(index) }
//         }
//     }
//
// An editable TabBar draws card tabs, gives every TabButton antd's close
// button (`closable`, true by default there; false keeps a tab) and ends with
// the add button (hidden with hideAdd). TabButton emits closeRequested() from
// its close button or the Delete / Backspace keys; TabBar emits
// addRequested(). Adding and removing the tabs is up to the application.
//
// `card`, `editable`, `hideAdd`, `addRequested` and TabButton's `closable` /
// `closeRequested` are Facet.Ant additions: under `import QtQuick.Controls`
// they work at run time; `import Facet.Ant` also makes them known to qmllint.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.TabBar {
    id: control

    // antd type="card": boxed tabs 2px apart, no ink bar.
    property bool card: false
    // antd type="editable-card": card tabs with close buttons and an add button.
    property bool editable: false
    // Hide the add button of an editable TabBar (antd hideAdd).
    property bool hideAdd: false

    // The add button of an editable TabBar was clicked.
    signal addRequested()

    readonly property AntToken __t: Ant.token
    readonly property bool __card: card || editable

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    // horizontalItemGutter (32) for line tabs, cardGutter (2) for cards.
    spacing: __card ? 2 : 32
    padding: 0
    font.pixelSize: Ant.size === Ant.Large ? __t.fontSizeLG : __t.fontSize

    contentItem: ListView {
        id: list
        implicitWidth: contentWidth
        implicitHeight: currentItem ? currentItem.implicitHeight : 0
        model: control.contentModel
        currentIndex: control.currentIndex
        spacing: control.spacing
        orientation: ListView.Horizontal
        boundsBehavior: Flickable.StopAtBounds
        flickableDirection: Flickable.AutoFlickIfNeeded
        snapMode: ListView.SnapToItem
        highlightFollowsCurrentItem: false
        highlightRangeMode: ListView.ApplyRange
        preferredHighlightBegin: 40
        preferredHighlightEnd: width - 40

        // The ink bar: lineWidthBold high, as wide as the tab, animated like
        // antd's `transition: width 0.3s, left 0.3s` (CSS "ease").
        highlight: Item {
            z: 2
            visible: !control.__card && list.currentItem !== null
            x: list.currentItem ? list.currentItem.x : 0
            width: list.currentItem ? list.currentItem.width : 0
            height: list.height
            Behavior on x {
                NumberAnimation { duration: control.__t.motionDurationSlow; easing.type: Easing.Bezier; easing.bezierCurve: [0.25, 0.1, 0.25, 1, 1, 1] }
            }
            Behavior on width {
                NumberAnimation { duration: control.__t.motionDurationSlow; easing.type: Easing.Bezier; easing.bezierCurve: [0.25, 0.1, 0.25, 1, 1, 1] }
            }
            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: control.__t.lineWidthBold
                color: control.__t.colorPrimary
            }
        }

        // The add button of editable tabs, cardGutter after the last tab.
        footer: Item {
            readonly property bool __shown: control.editable && !control.hideAdd
            width: __shown ? control.spacing + addButton.width : 0
            height: list.height
            NavTabAddButton {
                id: addButton
                visible: parent.__shown
                x: control.spacing
                width: height
                height: parent.height
                onClicked: control.addRequested()
            }
        }
    }

    // The nav baseline under all tabs.
    background: Item {
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: control.__t.lineWidth
            color: control.__t.colorBorderSecondary
        }
    }
}
