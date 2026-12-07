// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design `message`: brief feedback shown centered at the top.
//
// Place one host over the area the messages belong to (usually the window)
// and call its methods:
//
//     ApplicationWindow {
//         MessageHost { id: message; anchors.fill: parent; z: 1000 }
//         Button { text: "Save"; onClicked: message.success("Saved.") }
//     }
//
//     message.info("Hello")                        // 3 s, the default duration
//     message.error("Failed", 10)                  // seconds; 0 keeps it open
//     const key = message.loading("Saving…", 0)
//     message.open({ key, type: "success", content: "Saved!", duration: 2 })   // updates in place
//     message.destroy(key)                         // or destroy() for all
//
// open() takes { content, type: "info" | "success" | "warning" | "error" |
// "loading", duration, key, icon, onClose, onClick } and returns the key.
// Messages stack downwards 16px apart, slide in over motionDurationMid and
// pause their timer while hovered. topOffset is antd's `top` (8px; the name
// `top` belongs to Item). To show messages above dialogs, set
// `parent: Overlay.overlay`.
import QtQuick
import Facet.Ant

Item {
    id: root

    // Distance of the first message from the top (antd `top`).
    property real topOffset: 8
    // Default duration in seconds; 0 keeps messages until destroyed.
    property real duration: 3
    // Maximum number of messages; older ones are removed first. 0 is unlimited.
    property int maxCount: 0

    function open(config: var): string {
        const c = config || {}
        const key = c.key !== undefined ? String(c.key) : "facet-message-" + (++__counter)
        __callbacks[key] = { onClose: c.onClose, onClick: c.onClick }
        const data = {
            type: c.type ?? "",
            content: c.content !== undefined ? String(c.content) : "",
            duration: c.duration !== undefined ? Number(c.duration) : root.duration,
            icon: c.icon ?? ""
        }
        const i = list.indexOf(key)
        if (i >= 0) {
            for (const role in data)
                list.notices.setProperty(i, role, data[role])
            list.notices.setProperty(i, "revision", list.notices.get(i).revision + 1)
            return key
        }
        list.notices.append(Object.assign({
            key, title: "", description: "", closable: false, showProgress: false,
            pauseOnHover: true, actions: "", leaving: false, revision: 0
        }, data))
        if (maxCount > 0) {
            let live = 0
            for (let j = list.notices.count - 1; j >= 0; --j) {
                const n = list.notices.get(j)
                if (n.leaving)
                    continue
                if (++live > maxCount)
                    list.dismiss(n.key)
            }
        }
        return key
    }
    // Like antd, each shortcut takes (content, duration, onClose) or a config
    // object, and a function in place of the duration is the onClose callback.
    // These functions are untyped on purpose: a typed QML function called
    // with fewer arguments than it declares does not run.
    function info(content, duration, onClose) {
        return __typed("info", content, duration, onClose)
    }
    function success(content, duration, onClose) {
        return __typed("success", content, duration, onClose)
    }
    function warning(content, duration, onClose) {
        return __typed("warning", content, duration, onClose)
    }
    function error(content, duration, onClose) {
        return __typed("error", content, duration, onClose)
    }
    function loading(content, duration, onClose) {
        return __typed("loading", content, duration, onClose)
    }
    // Closes the message with `key`, or every message without a key.
    function destroy(key) {
        if (key === undefined)
            list.dismissAll()
        else
            list.dismiss(String(key))
    }

    property int __counter: 0
    property var __callbacks: ({})

    // Calls callbacks[name] if it is a function. (No `?.()`: qmlcachegen 6.12 crashes on it.)
    function __call(callbacks: var, name: var) {
        const fn = callbacks ? callbacks[name] : undefined
        if (typeof fn === "function")
            fn()
    }
    function __typed(type: string, content: var, duration: var, onClose: var): string {
        if (content !== null && typeof content === "object")
            return open(Object.assign({}, content, { type }))
        if (typeof duration === "function")
            return open({ type, content, onClose: duration })
        return open({ type, content, duration, onClose })
    }

    FeedbackNoticeList {
        id: list
        anchors.fill: parent
        kind: "message"
        placement: "top"
        offset: root.topOffset
        edgeMargin: Ant.token.marginLG
        gap: Ant.token.margin
        motionOffset: 64

        onNoticeClicked: key => root.__call(root.__callbacks[key], "onClick")
        onNoticeClosed: key => {
            const callbacks = root.__callbacks[key]
            if (list.indexOf(key) < 0)
                delete root.__callbacks[key]
            root.__call(callbacks, "onClose")
        }
    }
}
