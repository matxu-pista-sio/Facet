// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design Typography.Text: a run of styled text. (QtQuick already has a
// `Text` type, so antd's Typography.Text is called Typography here.)
//
//     Typography { text: "Ant Design" }
//     Typography { text: "secondary"; type: Typography.Secondary }
//     Typography { text: "code"; code: true }
//     Typography { text: "Ctrl"; keyboard: true }
//     Typography { text: "marked"; mark: true }
//     Typography { text: "copy me"; copyable: true }
//     Typography { text: "a long sentence..."; ellipsis: true; width: 120 }
//
// type: Default, Secondary, Success, Warning, Danger. `deleted` is antd's
// `delete` (a JavaScript keyword). `disabled` and `enabled: false` both dim it.
pragma ComponentBehavior: Bound
import QtQuick
import Facet.Ant

Item {
    id: root

    enum Type { Default, Secondary, Success, Warning, Danger }

    property string text
    property int type: Typography.Default
    property bool disabled
    property bool mark
    property bool code
    property bool keyboard
    property bool underline
    property bool deleted
    property bool strong
    property bool italic
    property bool copyable
    // Single line, elided with "…" when narrower than the text.
    property bool ellipsis
    property int fontSize: Ant.token.fontSize
    property real lineHeight: Ant.token.lineHeight
    property int fontWeight: strong ? Ant.token.fontWeightStrong : Font.Normal
    property int wrapMode: Text.NoWrap
    property int maximumLineCount: ellipsis ? 1 : 0
    property int horizontalAlignment: Text.AlignLeft
    // The text color; follows `type` and `disabled` unless set.
    property color color: root.colorFor(Ant.token, type, disabled || !enabled, Ant.token.colorText)

    readonly property bool __boxed: code || keyboard
    readonly property real __boxFontSize: fontSize * (code ? 0.85 : keyboard ? 0.9 : 1)
    // antd: code padding .2em .4em .1em, kbd .15em .4em .1em; margin 0 .2em.
    readonly property real __padTop: __boxed ? __boxFontSize * (code ? 0.2 : 0.15) : 0
    readonly property real __padBottom: __boxed ? __boxFontSize * 0.1 : 0
    readonly property real __padX: __boxed ? __boxFontSize * 0.4 : 0
    readonly property real __marginX: __boxed ? __boxFontSize * 0.2 : 0
    readonly property real __copyWidth: copyable ? Ant.token.marginXXS + fontSize : 0

    signal copied()

    // The color of a Typography type; used by Title and Paragraph too.
    function colorFor(t: AntToken, kind: int, off: bool, fallback: color): color {
        if (off)
            return t.colorTextDisabled
        switch (kind) {
        case Typography.Secondary: return t.colorTextDescription
        case Typography.Success: return t.colorSuccessText
        case Typography.Warning: return t.colorWarningText
        case Typography.Danger: return t.colorErrorText
        }
        return fallback
    }

    implicitWidth: __marginX * 2 + __padX * 2 + (__boxed ? 2 * Ant.token.lineWidth : 0) + label.implicitWidth + __copyWidth
    // Height of the text line(s) and decorations, without outer margins.
    readonly property real __contentHeight: Math.max(Math.round(fontSize * lineHeight), box.implicitHeight)

    implicitHeight: __contentHeight

    Rectangle {
        id: box

        x: root.__marginX
        y: Math.round((root.__contentHeight - height) / 2)
        width: Math.max(0, Math.min(implicitWidth, root.width - root.__marginX * 2 - root.__copyWidth))
        height: implicitHeight
        implicitWidth: label.implicitWidth + root.__padX * 2 + (root.__boxed ? 2 * border.width : 0)
        implicitHeight: label.height + root.__padTop + root.__padBottom
                        + (root.__boxed ? border.width + (root.keyboard ? 2 : 1) * root.Ant.token.lineWidth : 0)
        radius: root.__boxed ? 3 : 0
        // gold[2] from the static palette in both themes, like antd's <mark>.
        color: root.mark ? Colors.gold[2]
             : root.code ? Qt.rgba(150 / 255, 150 / 255, 150 / 255, 0.1)
             : root.keyboard ? Qt.rgba(150 / 255, 150 / 255, 150 / 255, 0.06) : "transparent"
        border.width: root.__boxed ? root.Ant.token.lineWidth : 0
        border.color: Qt.rgba(100 / 255, 100 / 255, 100 / 255, 0.2)

        // kbd has a 2px bottom border.
        Rectangle {
            visible: root.keyboard
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.leftMargin: parent.radius
            anchors.rightMargin: parent.radius
            height: root.Ant.token.lineWidth * 2
            color: parent.border.color
        }

        Text {
            id: label

            x: root.__padX + (root.__boxed ? box.border.width : 0)
            y: root.__padTop + (root.__boxed ? box.border.width : 0)
            width: Math.max(0, box.width - x * 2)
            text: root.text
            color: root.mark ? "#000000" : root.color
            wrapMode: root.wrapMode
            maximumLineCount: root.maximumLineCount > 0 ? root.maximumLineCount : 2147483647
            elide: root.ellipsis || root.maximumLineCount > 0 ? Text.ElideRight : Text.ElideNone
            horizontalAlignment: root.horizontalAlignment
            lineHeightMode: Text.FixedHeight
            lineHeight: Math.round(root.__boxFontSize * root.lineHeight)
            verticalAlignment: Text.AlignVCenter
            font.pixelSize: Math.round(root.__boxFontSize * 10) / 10
            font.weight: root.fontWeight
            font.italic: root.italic
            font.underline: root.underline
            font.strikeout: root.deleted
            // antd's web font stack starts with platform fonts; use the
            // application font like the other controls, monospace for code.
            font.family: root.__boxed ? "monospace" : defaultFont.font.family
        }
    }

    // Reads the application's default font family.
    TextMetrics {
        id: defaultFont
    }

    // copyable: CopyOutlined (colorLink) turns into CheckOutlined (colorSuccess).
    Icon {
        id: copyIcon

        property bool done

        visible: root.copyable
        x: box.x + box.width + root.__marginX + root.Ant.token.marginXXS
        anchors.verticalCenter: box.verticalCenter
        name: done ? "CheckOutlined" : "CopyOutlined"
        size: root.fontSize
        color: done ? root.Ant.token.colorSuccess
             : copyArea.containsMouse ? root.Ant.token.colorLinkHover : root.Ant.token.colorLink

        MouseArea {
            id: copyArea
            anchors.fill: parent
            anchors.margins: -2
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                clipboard.text = root.text
                clipboard.selectAll()
                clipboard.copy()
                copyIcon.done = true
                copyReset.restart()
                root.copied()
            }
        }
        Timer {
            id: copyReset
            interval: 3000
            onTriggered: copyIcon.done = false
        }
        // Invisible helper: QML has no clipboard API, TextEdit can copy.
        TextEdit {
            id: clipboard
            visible: false
        }
    }
}
