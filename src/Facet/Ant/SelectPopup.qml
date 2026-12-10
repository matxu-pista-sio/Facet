// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The dropdown of Select, AutoComplete and Cascader: the antd select
// dropdown surface (InputDropdown: colorBgElevated, borderRadiusLG,
// boxShadowSecondary, the slide-up motion) 4px below its owner.
//
// Popups attach to their window's Ant object, so a seed set on an item
// (theme, primary color, ...) would not reach the popup's own items (an
// Empty, an Icon). Follow the owner instead, like the other Facet popups.
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

InputDropdown {
    id: root

    required property Item owner

    token: owner.Ant.token
    y: owner.height + token.paddingXXS
    // The owner keeps the keyboard: typing goes on filtering while open.
    focus: false
    closePolicy: T.Popup.CloseOnEscape | T.Popup.CloseOnPressOutsideParent

    Ant.theme: owner.Ant.theme
    Ant.compact: owner.Ant.compact
    Ant.primaryColor: owner.Ant.primaryColor
    Ant.borderRadius: owner.Ant.borderRadius
    Ant.infoColor: owner.Ant.infoColor
    Ant.successColor: owner.Ant.successColor
    Ant.warningColor: owner.Ant.warningColor
    Ant.errorColor: owner.Ant.errorColor
    Ant.fontSize: owner.Ant.fontSize
    Ant.controlHeight: owner.Ant.controlHeight
    Ant.size: owner.Ant.size
    Ant.wave: owner.Ant.wave
}
