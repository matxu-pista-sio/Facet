// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// The header row of an antd Table, for a TableView (see TableViewDelegate
// for the optional size / bordered properties it reads from the syncView).
pragma ComponentBehavior: Bound
import QtQuick.Templates as T

T.HorizontalHeaderView {
    id: control

    implicitWidth: syncView ? syncView.width : 0
    // At least 1px so TableView loads delegates before contentHeight is known.
    implicitHeight: Math.max(1, contentHeight)

    delegate: HorizontalHeaderViewDelegate { }
}
