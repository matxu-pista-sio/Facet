// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The right-click menu of the Ant text inputs (undo, redo, cut, copy, paste,
// delete, select all). Qt's own TextEditingContextMenu is tied to the Basic
// style; this one is a Menu of this module, so it follows the Ant style.
import QtQuick
import QtQuick.Controls.impl
import Facet.Ant

Menu {
    id: menu

    required property Item editor

    popupType: Qt.platform.pluginName !== "wayland" ? Popup.Window : Popup.Item

    UndoAction {
        editor: menu.editor
    }
    RedoAction {
        editor: menu.editor
    }

    MenuSeparator {}

    CutAction {
        editor: menu.editor
    }
    CopyAction {
        editor: menu.editor
    }
    PasteAction {
        editor: menu.editor
    }
    DeleteAction {
        editor: menu.editor
    }

    MenuSeparator {}

    SelectAllAction {
        editor: menu.editor
    }
}
