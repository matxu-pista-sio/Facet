// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint FileInput: an input-looking field with a "Browse" button inside
// its end edge (spec section 40). Clicking it (or Space / Enter) opens the
// file dialog you give it, like the browser's file picker under Blueprint's.
//
//     import QtQuick.Dialogs
//
//     FileInput {
//         dialog: FileDialog { nameFilters: ["Images (*.png *.jpg)"] }
//         onAccepted: console.log(selectedFile)
//     }
//     FileInput { dialog: FolderDialog { } }                  // selectedFolder works too
//     FileInput { onBrowseRequested: myPicker.open() }       // any other picker:
//                                                            // set selectedFiles yourself
//     FileInput { buttonText: "Upload"; Blueprint.size: Blueprint.Large; Layout.fillWidth: true }
//
// `dialog` is any object with open(), an accepted() signal and selectedFiles
// (FileDialog) or selectedFolder (FolderDialog). Facet does not import
// QtQuick.Dialogs itself, so apps that never use a FileInput don't deploy it.
// `text` is shown until a file is chosen, then `selectionText` (the file
// names) in the regular text color. Call browse() to open the dialog from code.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as T
import Facet.Blueprint

T.Control {
    id: control

    // Shown while nothing is selected.
    property string text: qsTr("Choose file...")
    property string buttonText: qsTr("Browse")
    // The chosen files (also set them to show a selection).
    property list<url> selectedFiles
    readonly property url selectedFile: selectedFiles.length > 0 ? selectedFiles[0] : ""
    property bool hasSelection: selectedFiles.length > 0
    // Shown once files are chosen: their names, comma separated.
    property string selectionText: selectedFiles.map(f => decodeURIComponent(f.toString().replace(/^.*[\/\\]/, ""))).join(", ")

    // The dialog browse() opens: a FileDialog or FolderDialog from
    // QtQuick.Dialogs, or any object with open(), accepted() and
    // selectedFiles / selectedFolder. Without one, browse() only emits
    // browseRequested().
    property var dialog: null

    // Emitted when the dialog closes with a selection.
    signal accepted()
    // Emitted by browse(), with or without a dialog.
    signal browseRequested()

    function browse() {
        if (!enabled)
            return
        browseRequested()
        const d = control.dialog
        if (d && typeof d.open === "function")
            d.open()
    }

    Connections {
        target: control.dialog
        ignoreUnknownSignals: true
        function onAccepted() {
            const d = control.dialog
            if (!d)
                return
            if (d.selectedFiles !== undefined && d.selectedFiles.length > 0)
                control.selectedFiles = d.selectedFiles
            else if (d.selectedFolder !== undefined && d.selectedFolder.toString().length > 0)
                control.selectedFiles = [d.selectedFolder]
            else
                return
            control.accepted()
        }
    }

    readonly property bool __dark: Blueprint.dark
    readonly property ThemeTokens __t: Tokens.of(__dark)
    readonly property int __size: Blueprint.size
    readonly property int __height: Tokens.controlHeight(__size)
    // The button: width and margin per size (small, medium, large).
    readonly property int __buttonWidth: __size === Blueprint.Small ? 55 : __size === Blueprint.Large ? 85 : 70
    readonly property int __buttonMargin: __size === Blueprint.Small ? 2 : __size === Blueprint.Large ? 5 : 3
    readonly property string __buttonState: !enabled ? "disabled" : tap.pressed ? "pressed" : hovered ? "hover" : "rest"
    readonly property var __buttonColors: {
        const c = Tokens.button(__dark, Blueprint.NoIntent, Blueprint.Solid, __buttonState)
        if (!enabled)
            return { background: Tokens.alpha(Colors.gray3, __dark ? 0.04 : 0.2), text: __t.textDisabled,
                     icon: __t.textDisabled, border: "transparent" }
        return c
    }

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    leftPadding: mirrored ? __buttonWidth + 2 * __buttonMargin + 8 : 8
    rightPadding: mirrored ? 8 : __buttonWidth + 2 * __buttonMargin + 8
    topPadding: 0
    bottomPadding: 0
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    font.pixelSize: __size === Blueprint.Small ? Tokens.fontSizeSmall
                  : __size === Blueprint.Large ? Tokens.fontSizeLarge : Tokens.fontSize

    Accessible.role: Accessible.Button
    Accessible.name: (hasSelection ? selectionText : text) + ", " + buttonText
    Accessible.onPressAction: browse()

    Keys.onSpacePressed: browse()
    Keys.onReturnPressed: browse()
    Keys.onEnterPressed: browse()

    TapHandler {
        id: tap
        enabled: control.enabled
        onTapped: {
            control.forceActiveFocus(Qt.MouseFocusReason)
            control.browse()
        }
    }
    HoverHandler {
        enabled: control.enabled
        cursorShape: Qt.PointingHandCursor
    }

    contentItem: Text {
        text: control.hasSelection ? control.selectionText : control.text
        font: control.font
        color: !control.enabled ? control.__t.textDisabled
             : control.hasSelection ? control.__t.text : control.__t.textMuted
        elide: Text.ElideRight
        verticalAlignment: Text.AlignVCenter
    }

    background: Item {
        implicitWidth: 250
        implicitHeight: control.__height

        InputBackground {
            anchors.fill: parent
            dark: control.__dark
            focused: control.activeFocus
            enabled: control.enabled
        }

        // The "Browse" button: a solid default Blueprint button.
        ButtonBackground {
            x: control.mirrored ? control.__buttonMargin : parent.width - width - control.__buttonMargin
            y: control.__buttonMargin
            width: control.__buttonWidth
            height: parent.height - 2 * control.__buttonMargin
            colors: control.__buttonColors
            dark: control.__dark
            state_: control.__buttonState

            Text {
                anchors.centerIn: parent
                width: Math.min(implicitWidth, parent.width - 8)
                text: control.buttonText
                font: control.font
                color: control.__buttonColors.text
                elide: Text.ElideRight
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }
}
