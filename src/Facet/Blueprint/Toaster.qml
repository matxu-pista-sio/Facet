// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Blueprint OverlayToaster: shows a stack of toasts over its parent
// (spec section 21).
//
//     Toaster {
//         id: toaster
//         anchors.fill: parent
//         position: Qt.AlignTop | Qt.AlignHCenter
//     }
//     Button {
//         text: "Save"
//         onClicked: toaster.show({
//             message: "Saved.",
//             intent: Blueprint.Success,
//             icon: "tick",
//             action: { text: "Undo", onClicked: () => model.undo() },
//             timeout: 3000
//         })
//     }
//
// show() returns a key; show() again with { key } updates that toast in place.
pragma ComponentBehavior: Bound
import QtQuick
import Facet.Blueprint

Item {
    id: root

    // Where the stack sits: Qt.AlignTop or Qt.AlignBottom, combined with
    // Qt.AlignLeft, Qt.AlignHCenter or Qt.AlignRight.
    property int position: Qt.AlignTop | Qt.AlignHCenter
    // Default timeout for show() in milliseconds; 0 keeps toasts open.
    property int defaultTimeout: 5000
    // Oldest toasts are dismissed beyond this many; 0 means no limit.
    property int maxToasts: 0
    readonly property int count: toasts.count

    property var __callbacks: ({})
    property int __nextKey: 0
    readonly property bool __bottom: (position & Qt.AlignBottom) !== 0

    z: 1000

    // Shows a toast and returns its key. `props`: message, intent, icon,
    // action: { text, onClicked }, timeout, onDismiss(timedOut), key.
    function show(props: var): string {
        const key = props.key !== undefined ? String(props.key) : "toast-" + (__nextKey++)
        const entry = {
            key: key,
            message: props.message !== undefined ? String(props.message) : "",
            intent: props.intent !== undefined ? props.intent : Blueprint.NoIntent,
            icon: props.icon !== undefined ? String(props.icon) : "",
            actionText: props.action && props.action.text !== undefined ? String(props.action.text) : "",
            timeout: props.timeout !== undefined ? props.timeout : defaultTimeout,
            serial: __nextKey++
        }
        __callbacks[key] = {
            action: props.action && props.action.onClicked ? props.action.onClicked : null,
            dismiss: props.onDismiss ? props.onDismiss : null
        }
        const existing = __indexOf(key)
        if (existing >= 0) {
            toasts.set(existing, entry)
            return key
        }
        if (__bottom)
            toasts.append(entry)
        else
            toasts.insert(0, entry)
        if (maxToasts > 0) {
            while (toasts.count > maxToasts)
                dismiss(toasts.get(__bottom ? 0 : toasts.count - 1).key)
        }
        return key
    }

    // Dismisses the toast with `key`.
    function dismiss(key: string, timedOut: bool) {
        const i = __indexOf(key)
        if (i < 0)
            return
        toasts.remove(i)
        const cb = __callbacks[key]
        delete __callbacks[key]
        if (cb && cb.dismiss)
            cb.dismiss(!!timedOut)
    }

    // Dismisses every toast.
    function clear() {
        while (toasts.count > 0)
            dismiss(toasts.get(0).key, false)
    }

    function __indexOf(key: string): int {
        for (let i = 0; i < toasts.count; ++i) {
            if (toasts.get(i).key === key)
                return i
        }
        return -1
    }

    ListModel { id: toasts }

    Column {
        id: stack
        spacing: 20
        y: root.__bottom ? root.height - height - 20 : 20
        x: (root.position & Qt.AlignLeft) ? 20
         : (root.position & Qt.AlignRight) ? root.width - width - 20
         : Math.round((root.width - width) / 2)

        move: Transition {
            NumberAnimation {
                property: "y"
                duration: 300
                easing.type: Easing.Bezier
                easing.bezierCurve: Tokens.bounceCurve
            }
        }

        Repeater {
            model: toasts
            delegate: Toast {
                id: toast
                required property var model
                readonly property string key: model.key

                message: model.message
                iconName: model.icon
                actionText: model.actionText
                timeout: model.timeout
                Blueprint.intent: model.intent
                // Column only sets y; align each toast inside the stack.
                x: (root.position & Qt.AlignLeft) ? 0
                 : (root.position & Qt.AlignRight) ? stack.width - width
                 : Math.round((stack.width - width) / 2)

                // Enter: slide in from the toaster edge and fade in (300 ms bounce).
                opacity: 0
                transform: Translate { id: slide; y: root.__bottom ? 40 : -40 }
                Component.onCompleted: enter.start()
                ParallelAnimation {
                    id: enter
                    NumberAnimation { target: toast; property: "opacity"; to: 1; duration: 300; easing.type: Easing.OutQuad }
                    NumberAnimation { target: slide; property: "y"; to: 0; duration: 300; easing.type: Easing.Bezier; easing.bezierCurve: Tokens.bounceCurve }
                }

                onDismissed: timedOut => root.dismiss(toast.key, timedOut)
                onActionTriggered: {
                    const cb = root.__callbacks[toast.key]
                    if (cb && cb.action)
                        cb.action()
                    root.dismiss(toast.key, false)
                }
            }
        }
    }
}
