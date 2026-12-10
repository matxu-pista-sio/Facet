// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint MultistepDialog: a dialog that walks through steps (spec
// section 40). The steps are listed on the left with numbered circles: the
// current one in blue, visited ones in gray (click them to go back), the
// others faded. The current step's panel fills the right side, above a
// footer with Back, Next and, on the last step, the final button.
//
//     MultistepDialog {
//         anchors.centerIn: Overlay.overlay
//         title: "Create project"
//         finalButtonText: "Create"
//         onFinished: createProject()
//         DialogStep { title: "Template"; Label { text: "Pick a template" } }
//         DialogStep { title: "Details"; TextField { placeholderText: "Name" } }
//         DialogStep { title: "Confirm"; Label { text: "Ready." } }
//     }
//
// currentIndex is the shown step, lastViewedIndex the furthest one reached.
// The final button emits finished() and accepts the dialog. With
// resetOnClose (the default) closing goes back to the first step.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import Facet.Blueprint

Dialog {
    id: control

    // The DialogSteps.
    default property alias steps: stepHost.data
    property int currentIndex: 0
    property int lastViewedIndex: 0
    property string backButtonText: qsTr("Back")
    property string nextButtonText: qsTr("Next")
    property string finalButtonText: qsTr("Submit")
    property bool resetOnClose: true

    signal finished()

    function next() {
        if (currentIndex < __steps.length - 1) {
            currentIndex += 1
            lastViewedIndex = Math.max(lastViewedIndex, currentIndex)
        }
    }
    function back() {
        if (currentIndex > 0)
            currentIndex -= 1
    }

    readonly property var __steps: stepHost.children.filter(c => c instanceof DialogStep)
    readonly property bool __dark: Blueprint.dark
    readonly property bool __last: currentIndex >= __steps.length - 1

    padding: 0
    onClosed: {
        if (resetOnClose) {
            currentIndex = 0
            lastViewedIndex = 0
        }
    }

    background: SurfaceBackground {
        implicitWidth: 800
        color: control.__t.dialog
        dark: control.__dark
        elevation: 3
        radius: Tokens.radius
    }

    contentItem: RowLayout {
        spacing: 0

        // --- Step list ------------------------------------------------------
        Rectangle {
            Layout.preferredWidth: parent.width / 4
            Layout.fillHeight: true
            implicitHeight: stepColumn.implicitHeight
            color: control.__dark ? Colors.darkGray2 : "transparent"
            bottomLeftRadius: Tokens.radius

            Column {
                id: stepColumn
                width: parent.width

                Repeater {
                    model: control.__steps.length
                    delegate: Rectangle {
                        id: container
                        required property int index
                        readonly property bool viewed: index <= control.lastViewedIndex
                        readonly property bool active: index === control.currentIndex
                        readonly property color fill: viewed ? (control.__dark ? Colors.darkGray4 : Colors.white)
                                                             : (control.__dark ? Colors.darkGray3 : Colors.lightGray5)
                        readonly property color faded: control.__dark ? Tokens.alpha(Colors.gray4, 0.6)
                                                                      : Tokens.alpha(Colors.gray1, 0.6)
                        width: parent.width
                        height: 45
                        color: fill

                        Rectangle {
                            id: step
                            anchors.fill: parent
                            anchors.margins: 4
                            anchors.bottomMargin: 5
                            radius: Tokens.radius
                            color: container.viewed && stepHover.hovered && !container.active
                                   ? (control.__dark ? Colors.darkGray3 : Colors.lightGray5) : container.fill

                            HoverHandler {
                                id: stepHover
                                enabled: container.viewed
                                cursorShape: container.viewed ? Qt.PointingHandCursor : Qt.ForbiddenCursor
                            }
                            TapHandler {
                                enabled: container.viewed
                                onTapped: control.currentIndex = container.index
                            }

                            Rectangle {
                                id: number
                                x: 14
                                anchors.verticalCenter: parent.verticalCenter
                                width: 24
                                height: 24
                                radius: 12
                                color: container.active && container.viewed ? Colors.blue3
                                     : container.viewed ? Colors.gray3 : container.faded
                                Text {
                                    anchors.centerIn: parent
                                    text: container.index + 1
                                    font.pixelSize: Tokens.fontSize
                                    color: Colors.white
                                }
                            }
                            Text {
                                anchors.left: number.right
                                anchors.leftMargin: 8
                                anchors.right: parent.right
                                anchors.rightMargin: 14
                                anchors.verticalCenter: parent.verticalCenter
                                text: control.__steps[container.index]?.title ?? ""
                                font.pixelSize: Tokens.fontSize
                                elide: Text.ElideRight
                                color: container.active && container.viewed
                                       ? (control.__dark ? Colors.blue5 : Colors.blue3)
                                       : container.viewed ? control.__t.text : container.faded
                            }
                        }

                        Rectangle {
                            anchors.bottom: parent.bottom
                            width: parent.width
                            height: 1
                            color: control.__t.divider
                        }
                    }
                }
            }
        }

        // --- Current step and footer ----------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            implicitHeight: body.implicitHeight + footerBar.implicitHeight
            color: control.__dark ? Colors.darkGray3 : Colors.lightGray5
            bottomRightRadius: Tokens.radius

            Rectangle {
                width: 1
                height: parent.height
                color: control.__t.divider
            }

            Item {
                id: body
                x: 17
                y: 16
                width: parent.width - 33
                height: parent.height - footerBar.height - 32
                implicitHeight: (control.__steps[control.currentIndex]?.implicitHeight ?? 0) + 32

                Item {
                    id: stepHost
                    anchors.fill: parent
                    onChildrenChanged: control.__layoutSteps()
                }
            }

            Rectangle {
                id: footerBar
                anchors.bottom: parent.bottom
                x: 1
                width: parent.width - 1
                implicitHeight: 47
                height: implicitHeight
                color: control.__dark ? Colors.darkGray4 : Colors.white
                bottomRightRadius: Tokens.radius

                Rectangle {
                    width: parent.width
                    height: 1
                    color: control.__t.divider
                }

                Row {
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: 0.5
                    spacing: 8

                    Button {
                        visible: control.currentIndex > 0
                        text: control.backButtonText
                        onClicked: control.back()
                    }
                    Button {
                        text: control.__last ? control.finalButtonText : control.nextButtonText
                        Blueprint.intent: Blueprint.Primary
                        onClicked: {
                            if (control.__last) {
                                control.finished()
                                control.accept()
                            } else {
                                control.next()
                            }
                        }
                    }
                }
            }
        }
    }

    function __layoutSteps() {
        for (const step of __steps) {
            step.anchors.fill = stepHost
            step.visible = Qt.binding(() => control.__steps.indexOf(step) === control.currentIndex)
        }
    }
    Component.onCompleted: __layoutSteps()
}
