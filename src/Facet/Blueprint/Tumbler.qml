// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Tumbler in Blueprint colors. Blueprint has no wheel picker, so the current
// item is drawn like an active menu item (a #2d72d2 10% band, 20% in dark,
// with link-colored text) and the other items fade with their distance.
// Rows are 30px like menu items (24 / 40 with Blueprint.size).
//
//     Tumbler { model: 24 }
//     Row { Tumbler { model: 12 } Tumbler { model: ["AM", "PM"] } }
//
// Spec section 40.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.impl
import QtQuick.Templates as T
import Facet.Blueprint

T.Tumbler {
    id: control

    readonly property ThemeTokens __t: Tokens.of(Blueprint.dark)
    readonly property real __delegateHeight: availableHeight / visibleItemCount
    readonly property int __rowHeight: Tokens.controlHeight(Blueprint.size)

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    font.pixelSize: Tokens.fontSizeFor(Blueprint.size)

    delegate: Text {
        required property var modelData
        // Declared for the Tumbler attached properties (see QQuickTumblerAttachedPrivate::init).
        required property int index

        readonly property real __distance: Math.abs(Tumbler.displacement)

        text: modelData
        font: control.font
        color: !control.enabled ? control.__t.textDisabled
             : __distance < 0.5 ? control.__t.link : control.__t.text
        opacity: Math.max(0.25, 1 - __distance / (control.visibleItemCount / 2))
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // TumblerView switches between a PathView (wrap) and a ListView inside,
    // as Qt's own styles do; qmllint only knows the two view types.
    // qmllint disable Quick.unexpected-var-type
    contentItem: TumblerView {
        implicitWidth: 60
        implicitHeight: control.__rowHeight * control.visibleItemCount
        model: control.model
        delegate: control.delegate
        path: Path {
            startX: control.contentItem.width / 2
            startY: -control.__delegateHeight / 2

            PathLine {
                x: control.contentItem.width / 2
                y: (control.visibleItemCount + 1) * control.__delegateHeight - control.__delegateHeight / 2
            }
        }
    }
    // qmllint enable Quick.unexpected-var-type

    background: Item {
        implicitWidth: 60
        implicitHeight: control.__rowHeight * control.visibleItemCount

        // The current item's band, fixed in the middle.
        Rectangle {
            x: control.leftPadding
            y: control.topPadding + (control.availableHeight - height) / 2
            width: control.availableWidth
            height: control.__delegateHeight
            radius: Tokens.radius
            color: control.enabled ? Tokens.alpha(Colors.blue3, control.Blueprint.dark ? 0.2 : 0.1) : "transparent"

            FocusRing {
                visible: control.visualFocus
                targetRadius: Tokens.radius
                border.color: control.__t.focus
            }
        }
    }
}
