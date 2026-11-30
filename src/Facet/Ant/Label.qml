// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
// antd body text (colorText). Typography offers secondary / success / ... text.
import QtQuick
import QtQuick.Templates as T
import Facet.Ant

T.Label {
    id: control

    color: enabled ? Ant.token.colorText : Ant.token.colorTextDisabled
    linkColor: Ant.token.colorLink
    font.pixelSize: Ant.token.fontSize
}
