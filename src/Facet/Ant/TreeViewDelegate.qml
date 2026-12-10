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
//   - `disabled`: true draws the node in colorTextDisabled;
//   - `checkState` (Qt::CheckStateRole): the node's checkbox state.
//
// Optional properties you can declare on the TreeView:
//
//     TreeView {
//         property bool blockNode: true    // the title background spans the row
//         property bool directory: true    // DirectoryTree: full-row hover and a
//                                          // colorPrimary selected row
//         property bool checkable: true    // antd checkable: a checkbox per node
//         property bool checkStrictly: true  // no parent / child conduction
//         property bool showLine: true     // connector lines and +/- switchers
//         selectionModel: ItemSelectionModel { }
//         ...
//     }
//
// checkable draws antd's checkbox (controlInteractiveSize, marginXXS after
// the switcher and before the title) from the `checkState` role; the model
// must name Qt::CheckStateRole "checkState" in roleNames() and accept
// setData() for it. Clicking a checkbox conducts like antd: the node and
// all its descendants get the new state, then every ancestor becomes
// checked when all its children are, partially checked when some are, and
// unchecked otherwise. Disabled nodes (`disabled` role on the node itself,
// items without Qt::ItemIsEnabled elsewhere) keep their state and do not
// count for their parent.
//
// showLine draws antd's 1px colorBorder guides: a vertical line in every
// indent level whose ancestor has siblings below, "├" / "└" connectors
// before leaves, and PlusSquareOutlined / MinusSquareOutlined switchers.
pragma ComponentBehavior: Bound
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
    // Untyped on purpose: blockNode / directory / checkable / showLine are
    // optional properties the application may declare on its TreeView.
    readonly property var __view: treeView
    readonly property bool __directory: !!(__view && __view.directory)
    readonly property bool __block: __directory || !!(__view && __view.blockNode)
    readonly property bool __checkable: !!(__view && __view.checkable)
    readonly property bool __showLine: !!(__view && __view.showLine)
    readonly property bool __disabled: !enabled || control.model.disabled === true
    readonly property int __checkState: Number(control.model.checkState ?? Qt.Unchecked)
    // The checkbox column: the box and marginXXS after it.
    readonly property real __checkWidth: __checkable ? __t.controlInteractiveSize + __t.marginXXS : 0
    readonly property string __iconName: {
        const d = control.model.decoration
        if (typeof d !== "string" || !AntIcons.contains(d))
            return ""
        return d === "FolderOutlined" && control.expanded ? "FolderOpenOutlined" : d
    }
    readonly property color __textColor: __disabled ? __t.colorTextDisabled
                                       : __directory && highlighted ? __t.colorTextLightSolid
                                       : __t.colorText

    // showLine: [true when the ancestor at that depth has siblings below]
    // and whether this node is the last of its siblings.
    readonly property var __guides: {
        if (!control.__showLine || !control.treeView || control.treeView.rows < 0)
            return []
        const m = control.treeView.model
        const guides = []
        let index = m.parent(control.treeView.modelIndex(Qt.point(0, control.row)))
        for (let d = control.depth - 1; d >= 0 && index.valid; --d) {
            guides[d] = index.row < m.rowCount(m.parent(index)) - 1
            index = m.parent(index)
        }
        return guides
    }
    readonly property bool __lastChild: {
        if (!control.__showLine || !control.treeView || control.treeView.rows < 0)
            return false
        const m = control.treeView.model
        const index = control.treeView.modelIndex(Qt.point(0, control.row))
        return index.row === m.rowCount(m.parent(index)) - 1
    }

    // ---- Checking, with antd's conduction.
    // The row-th child of parent. Qt.labs.qmlmodels' TreeModel hides
    // index(row, column, parent) behind its own index(path, column).
    function __childIndex(parent: var, row: int): var {
        const m = control.treeView.model
        if (typeof m.getRow === "function" && typeof m.appendRow === "function") {
            const path = [row]
            for (let p = parent; p.valid; p = m.parent(p))
                path.unshift(p.row)
            return m.index(path, 0)
        }
        return m.index(row, 0, parent)
    }
    function __checkDisabled(index: var): bool {
        return !(control.treeView.model.flags(index) & Qt.ItemIsEnabled)
    }
    function __stateOf(index: var): int {
        return Number(control.treeView.model.data(index, Qt.CheckStateRole) ?? Qt.Unchecked)
    }
    function __setDown(index: var, state: int) {
        const m = control.treeView.model
        m.setData(index, state, Qt.CheckStateRole)
        const count = m.rowCount(index)
        for (let r = 0; r < count; ++r) {
            const child = control.__childIndex(index, r)
            if (!control.__checkDisabled(child))
                control.__setDown(child, state)
        }
    }
    function __updateUp(index: var) {
        const m = control.treeView.model
        for (let parent = m.parent(index); parent.valid; parent = m.parent(parent)) {
            if (control.__checkDisabled(parent))
                continue
            let total = 0
            let checked = 0
            let partial = false
            const count = m.rowCount(parent)
            for (let r = 0; r < count; ++r) {
                const child = control.__childIndex(parent, r)
                if (control.__checkDisabled(child))
                    continue
                ++total
                const state = control.__stateOf(child)
                if (state === Qt.Checked)
                    ++checked
                else if (state === Qt.PartiallyChecked)
                    partial = true
            }
            if (total === 0)
                continue
            m.setData(parent, checked === total ? Qt.Checked
                            : checked > 0 || partial ? Qt.PartiallyChecked : Qt.Unchecked, Qt.CheckStateRole)
        }
    }
    // Checks or unchecks this node (antd: a partially checked node becomes checked).
    function toggleCheck() {
        if (!control.treeView || control.__disabled)
            return
        const index = control.treeView.modelIndex(Qt.point(0, control.row))
        const state = control.__checkState === Qt.Checked ? Qt.Unchecked : Qt.Checked
        if (control.__view.checkStrictly) {
            control.treeView.model.setData(index, state, Qt.CheckStateRole)
            return
        }
        control.__setDown(index, state)
        control.__updateUp(index)
    }

    implicitWidth: leftPadding + implicitContentWidth + rightPadding
    implicitHeight: __node + __gap

    indentation: __node
    leftMargin: 0
    rightMargin: 0
    spacing: 0
    leftPadding: !isTreeNode ? 0 : depth * indentation + __node + __switcherEnd + __checkWidth
    rightPadding: __t.paddingXXS
    topPadding: 0
    bottomPadding: __gap
    font.pixelSize: __t.fontSize

    highlighted: control.selected
                 || ((control.treeView.selectionBehavior === TableView.SelectRows
                      || control.treeView.selectionBehavior === TableView.SelectionDisabled)
                     && control.row === control.treeView.currentRow
                     && !control.treeView.selectionModel)

    // Directory trees color the whole row; showLine draws the indent guides.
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

        // showLine: "├" in the switcher slot of leaves, "└" for the last one.
        // (The template hides the indicator of leaves, so they live here.)
        Item {
            readonly property real __x: control.depth * control.indentation
            visible: control.isTreeNode && !control.hasChildren && control.__showLine
            x: control.mirrored ? control.width - __x - width : __x
            width: control.__node
            height: control.height
            Rectangle {
                x: control.mirrored ? parent.width - control.__node / 2 : control.__node / 2 - control.__t.lineWidth
                width: control.__t.lineWidth
                height: control.__lastChild ? control.__node / 2 : parent.height
                color: control.__t.colorBorder
            }
            Rectangle {
                readonly property real __length: control.__node / 2 * 0.8
                x: control.mirrored ? parent.width - control.__node / 2 - __length : control.__node / 2
                y: control.__node / 2 - control.__t.lineWidth
                width: __length
                height: control.__t.lineWidth
                color: control.__t.colorBorder
            }
        }

        // One vertical guide per indent level whose ancestor continues below,
        // centered in the level (x = titleHeight / 2 - 1), over the whole row.
        Repeater {
            model: control.__guides.length
            delegate: Rectangle {
                id: guide
                required property int index
                readonly property real __x: index * control.indentation + control.__node / 2 - control.__t.lineWidth
                visible: control.__guides[guide.index] === true
                x: control.mirrored ? control.width - guide.__x - width : guide.__x
                width: control.__t.lineWidth
                height: control.height
                color: control.__t.colorBorder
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

        HoverHandler {
            id: switcherHover
            enabled: control.hasChildren
        }

        // Switcher hover: colorBgTextHover behind the caret.
        Rectangle {
            anchors.fill: parent
            radius: control.__t.borderRadius
            color: switcherHover.hovered && control.hasChildren && !control.__directory
                   ? control.__t.colorBgTextHover : "transparent"
            Behavior on color {
                ColorAnimation { duration: control.__t.motionDurationSlow }
            }
        }

        Icon {
            visible: control.hasChildren && !control.__showLine
            anchors.centerIn: parent
            name: "CaretDownFilled"
            size: 10
            color: control.__textColor
            rotation: control.expanded ? 0 : (control.mirrored ? 90 : -90)
            Behavior on rotation {
                NumberAnimation { duration: control.__t.motionDurationSlow; easing.type: Easing.InOutQuad }
            }
        }

        // showLine: the +/- box for parents.
        Icon {
            visible: control.hasChildren && control.__showLine
            anchors.centerIn: parent
            name: control.expanded ? "MinusSquareOutlined" : "PlusSquareOutlined"
            size: control.__t.fontSize
            color: control.__textColor
        }

    }

    contentItem: Item {
        implicitWidth: wrapper.implicitWidth
        implicitHeight: control.__node
        visible: !control.editing

        // antd's tree checkbox: marginXXS after the switcher, centered on the node.
        T.AbstractButton {
            id: checkBox
            objectName: "treeCheckBox"
            visible: control.__checkable
            x: control.mirrored ? parent.width + control.__t.marginXXS : -control.__checkWidth
            y: (control.__node - height) / 2
            width: control.__t.controlInteractiveSize
            height: width
            padding: 0
            hoverEnabled: true
            focusPolicy: Qt.NoFocus
            enabled: !control.__disabled
            Accessible.role: Accessible.CheckBox
            Accessible.checkable: true
            Accessible.checked: control.__checkState === Qt.Checked
            Accessible.name: control.model.display ?? ""

            onClicked: control.toggleCheck()

            contentItem: SelectionCheckIndicator {
                token: control.__t
                checkState: control.__checkState
                hovered: checkBox.hovered
                enabled: checkBox.enabled
            }
            background: null
        }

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
