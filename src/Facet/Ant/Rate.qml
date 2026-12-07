// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Rate: a row of stars.
//
//     Rate { value: 3 }
//     Rate { value: 2.5; allowHalf: true }
//     Rate { count: 10; value: 6; Ant.size: Ant.Small }
//     Rate { iconName: "HeartFilled"; value: 3 }
//     Rate { character: "A"; value: 2 }
//     Rate { value: 4; enabled: false }                 // read-only, like antd's `disabled`
//
// Stars are controlHeight * 0.625 (20px; 15 small, 25 large) StarFilled
// icons, yellow6 when filled and colorFillContent when empty, marginXS apart.
// The hovered star grows to 1.1 and the row previews the hovered value.
// Clicking the current value again clears it unless `allowClear` is false.
// Keyboard: the arrow keys step by 1 (or 0.5 with allowHalf).
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.Control {
    id: root

    property int count: 5
    property real value: 0
    property bool allowHalf: false
    property bool allowClear: true
    property string iconName: "StarFilled"
    property string character
    // The value under the pointer, or -1.
    readonly property real hoverValue: __hoverValue

    property real __hoverValue: -1
    readonly property AntToken __t: Ant.token
    readonly property real __size: Ant.size === Ant.Small ? __t.controlHeightSM * 0.625
                                 : Ant.size === Ant.Large ? __t.controlHeightLG * 0.625
                                 : __t.controlHeight * 0.625
    readonly property real __shown: __hoverValue >= 0 ? __hoverValue : value
    readonly property real __step: allowHalf ? 0.5 : 1

    signal activated(real value)

    function __pick(v: real) {
        const next = allowClear && v === value ? 0 : v
        value = next
        activated(next)
    }

    implicitWidth: implicitContentWidth + leftPadding + rightPadding
    implicitHeight: implicitContentHeight + topPadding + bottomPadding
    padding: 0
    focusPolicy: Qt.StrongFocus

    Keys.onLeftPressed: event => {
        const v = Math.max(0, value - __step)
        if (v !== value) { value = v; activated(v) }
        event.accepted = true
    }
    Keys.onRightPressed: event => {
        const v = Math.min(count, value + __step)
        if (v !== value) { value = v; activated(v) }
        event.accepted = true
    }

    contentItem: Row {
        spacing: root.__t.marginXS

        Repeater {
            model: root.count

            Item {
                id: star

                required property int index
                readonly property real fill: Math.max(0, Math.min(1, root.__shown - index))
                readonly property bool hovered: area.containsMouse && root.enabled

                width: root.__size
                height: root.__size
                readonly property bool focused: root.visualFocus && Math.max(0, Math.ceil(root.value) - 1) === index
                scale: hovered || focused ? 1.1 : 1

                Behavior on scale { NumberAnimation { duration: root.__t.motionDurationMid } }

                // The empty star, then the filled star clipped to the left half
                // (half) or not at all (full).
                StarGlyph {
                    anchors.fill: parent
                    iconName: root.iconName
                    character: root.character
                    size: root.__size
                    duration: root.__t.motionDurationMid
                    color: star.fill >= 1 ? root.__t.yellow6 : root.__t.colorFillContent
                }
                Item {
                    visible: star.fill > 0 && star.fill < 1
                    width: parent.width / 2
                    height: parent.height
                    clip: true
                    StarGlyph {
                        width: star.width
                        height: star.height
                        iconName: root.iconName
                        character: root.character
                        size: root.__size
                        duration: root.__t.motionDurationMid
                        color: root.__t.yellow6
                    }
                }

                // Keyboard focus: a 1px dashed outline in the star color.
                DashedBorder {
                    visible: star.focused
                    anchors.margins: -2
                    color: root.__t.yellow6
                    lineWidth: 1
                    radius: 0
                }

                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    enabled: root.enabled
                    cursorShape: Qt.PointingHandCursor
                    onPositionChanged: mouse => root.__hoverValue = star.index + (root.allowHalf && mouse.x < width / 2 ? 0.5 : 1)
                    onExited: root.__hoverValue = -1
                    onClicked: mouse => {
                        root.forceActiveFocus(Qt.MouseFocusReason)
                        root.__pick(star.index + (root.allowHalf && mouse.x < width / 2 ? 0.5 : 1))
                    }
                }
            }
        }
    }

    component StarGlyph: Item {
        id: glyph

        property color color
        property string iconName
        property string character
        property real size
        property int duration

        Icon {
            visible: glyph.character.length === 0
            anchors.fill: parent
            name: glyph.iconName
            size: glyph.size
            color: glyph.color
            Behavior on color { ColorAnimation { duration: glyph.duration } }
        }
        Text {
            visible: glyph.character.length > 0
            anchors.fill: parent
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: glyph.character
            font.pixelSize: glyph.size
            color: glyph.color
        }
    }
}
