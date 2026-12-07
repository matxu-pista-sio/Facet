// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// A row header column for a TableView, in the antd Table header colors.
pragma ComponentBehavior: Bound
import QtQuick.Templates as T

T.VerticalHeaderView {
    id: control

    // At least 1px so TableView loads delegates before contentWidth is known.
    implicitWidth: Math.max(1, contentWidth)
    implicitHeight: syncView ? syncView.height : 0

    delegate: VerticalHeaderViewDelegate { }
}
