// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// TreeView rows drawn like antd's Tree (tree/style/index.js): 24px nodes
// with a 4px gap (28px rows), 24px indent per level, a CaretDownFilled
// switcher that turns -90deg when collapsed (motionDurationSlow), and hover
// (controlItemBgHover) / selected (controlItemBgActive) backgrounds with
// borderRadius behind the title.
//
// Optional model roles:
//   - `decoration`: an Ant icon name shown before the title
//     ("FolderOutlined" turns into "FolderOpenOutlined" when expanded);
//   - `disabled`: true draws the node in colorTextDisabled.
//
// Optional properties you can declare on the TreeView:
//
//     TreeView {
//         property bool blockNode: true    // the title background spans the row
//         property bool directory: true    // DirectoryTree: full-row hover and a
//                                          // colorPrimary selected row
//         selectionModel: ItemSelectionModel { }
//         ...
//     }
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.TreeViewDelegate {
    id: control

    required property int row
    required property var model

    readonly property AntToken __t: Ant.token
    readonly property real __node: __t.controlHeightSM          // titleHeight, switcherSize, indentSize
    readonly property real __gap: __t.paddingXS / 2             // treeNodePadding
    readonly property real __switcherEnd: (__node - __t.controlInteractiveSize) / 2
    // Untyped on purpose: blockNode / directory are optional properties the
    // application may declare on its TreeView.
    readonly property var __view: treeView
    readonly property bool __directory: !!(__view && __view.directory)
    readonly property bool __block: __directory || !!(__view && __view.blockNode)
    readonly property bool __disabled: !enabled || control.model.disabled === true
    readonly property string __iconName: {
        const d = control.model.decoration
        if (typeof d !== "string" || !AntIcons.contains(d))
            return ""
        return d === "FolderOutlined" && control.expanded ? "FolderOpenOutlined" : d
    }
    readonly property color __textColor: __disabled ? __t.colorTextDisabled
                                       : __directory && highlighted ? __t.colorTextLightSolid
                                       : __t.colorText

    implicitWidth: leftPadding + implicitContentWidth + rightPadding
    implicitHeight: __node + __gap

    indentation: __node
    leftMargin: 0
    rightMargin: 0
    spacing: 0
    leftPadding: !isTreeNode ? 0 : depth * indentation + __node + __switcherEnd
    rightPadding: __t.paddingXXS
    topPadding: 0
    bottomPadding: __gap
    font.pixelSize: __t.fontSize

    highlighted: control.selected
                 || ((control.treeView.selectionBehavior === TableView.SelectRows
                      || control.treeView.selectionBehavior === TableView.SelectionDisabled)
                     && control.row === control.treeView.currentRow
                     && !control.treeView.selectionModel)

    // Directory trees color the whole row.
    background: Item {
        implicitHeight: control.__node + control.__gap
        Rectangle {
            visible: control.__directory
            width: parent.width
            height: control.__node
            color: control.highlighted ? control.__t.colorPrimary
                 : control.hovered && !control.__disabled ? control.__t.controlItemBgHover
                 : "transparent"
            Behavior on color {
                ColorAnimation { duration: control.__t.motionDurationMid }
            }
        }
    }

    indicator: Item {
        readonly property real __indent: control.depth * control.indentation
        x: !control.mirrored ? __indent : control.width - __indent - width
        y: 0
        implicitWidth: control.__node
        implicitHeight: control.__node
        visible: control.isTreeNode && control.hasChildren

        HoverHandler { id: switcherHover }

        // Switcher hover: colorBgTextHover behind the caret.
        Rectangle {
            anchors.fill: parent
            radius: control.__t.borderRadius
            color: switcherHover.hovered && !control.__directory ? control.__t.colorBgTextHover : "transparent"
            Behavior on color {
                ColorAnimation { duration: control.__t.motionDurationSlow }
            }
        }

        Icon {
            anchors.centerIn: parent
            name: "CaretDownFilled"
            size: 10
            color: control.__textColor
            rotation: control.expanded ? 0 : (control.mirrored ? 90 : -90)
            Behavior on rotation {
                NumberAnimation { duration: control.__t.motionDurationSlow; easing.type: Easing.InOutQuad }
            }
        }
    }

    contentItem: Item {
        implicitWidth: wrapper.implicitWidth
        implicitHeight: control.__node
        visible: !control.editing

        // node-content-wrapper: padding 0 8, radius 6.
        Rectangle {
            id: wrapper
            // From the parts' implicit sizes (not the Row) so the title can
            // elide without a binding loop.
            readonly property real __iconWidth: control.__iconName.length > 0 ? control.__node : 0
            implicitWidth: __iconWidth + label.implicitWidth + 2 * control.__t.paddingXS
            width: control.__block ? parent.width : Math.min(implicitWidth, parent.width)
            height: control.__node
            radius: control.__t.borderRadius
            color: control.__directory || control.__disabled ? "transparent"
                 : control.highlighted ? control.__t.controlItemBgActive
                 : control.hovered ? control.__t.controlItemBgHover
                 : "transparent"
            Behavior on color {
                ColorAnimation { duration: control.__t.motionDurationMid }
            }

            Row {
                id: titleRow
                x: control.__t.paddingXS
                anchors.verticalCenter: parent.verticalCenter
                width: Math.max(0, parent.width - 2 * control.__t.paddingXS)

                // iconEle: a switcher-wide box around the icon.
                Item {
                    visible: control.__iconName.length > 0
                    width: control.__node
                    height: control.__node
                    Icon {
                        anchors.centerIn: parent
                        name: control.__iconName
                        color: control.__textColor
                    }
                }
                Text {
                    id: label
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.max(0, Math.min(implicitWidth,
                                                wrapper.width - 2 * control.__t.paddingXS - wrapper.__iconWidth))
                    text: control.model.display ?? ""
                    font: control.font
                    color: control.__textColor
                    elide: Text.ElideRight
                }
            }

            FocusOutline {
                visible: control.current && control.treeView.activeFocus
                targetRadius: control.__t.borderRadius
                lineWidth: control.__t.lineWidthFocus
                border.color: control.__t.colorPrimaryBorder
            }
        }
    }
}
