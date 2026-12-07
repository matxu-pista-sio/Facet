// Copyright 2026 Yasser Grimes. SPDX-License-Identifier: Apache-2.0
//
// Ant Design `notification`: a card in a corner of the window.
//
// Place one host over the area the notifications belong to (usually the
// window) and call its methods:
//
//     ApplicationWindow {
//         NotificationHost { id: notification; anchors.fill: parent; z: 1000 }
//         Button {
//             text: "Notify"
//             onClicked: notification.success({
//                 title: "Upload complete",
//                 description: "3 files were uploaded to /reports.",
//                 actions: [ { text: "Open folder", type: "primary", onClicked: () => openFolder() } ]
//             })
//         }
//     }
//
// open() takes { title, description, type: "success" | "info" | "warning" |
// "error", placement: "topRight" (default) | "topLeft" | "bottomRight" |
// "bottomLeft" | "top" | "bottom", duration (seconds, 4.5 by default; 0 keeps
// it), key, icon, closable (true), showProgress, pauseOnHover (true), actions
// [{ text, type, danger, onClicked }], onClose, onClick } and returns the key;
// open() with an existing key updates that notification. `message` and `btn`
// are accepted as the antd 5 names of `title` and `actions`.
//
// Like antd, more than stackThreshold (3) notifications in one corner
// collapse into a stack that expands while hovered. topOffset / bottomOffset
// are antd's `top` / `bottom` (24px; those names belong to Item).
pragma ComponentBehavior: Bound
import QtQuick
import Facet.Ant

Item {
    id: root

    // Distance of the first notification from the top / bottom (antd top / bottom).
    property real topOffset: Ant.token.marginLG
    property real bottomOffset: Ant.token.marginLG
    property string placement: "topRight"
    // Default duration in seconds; 0 keeps notifications until closed.
    property real duration: 4.5
    property bool showProgress: false
    property bool pauseOnHover: true
    property bool stack: true
    property int stackThreshold: 3
    property int maxCount: 0

    function open(config: var): string {
        const c = config || {}
        const key = c.key !== undefined ? String(c.key) : "facet-notification-" + (++__counter)
        const actions = c.actions ?? c.btn ?? []
        __callbacks[key] = {
            onClose: c.onClose,
            onClick: c.onClick,
            actions: actions.map(a => a.onClicked)
        }
        const data = {
            type: c.type ?? "",
            title: String(c.title ?? c.message ?? ""),
            description: String(c.description ?? ""),
            duration: c.duration !== undefined && c.duration !== null ? Number(c.duration) : root.duration,
            icon: c.icon ?? "",
            closable: c.closable ?? true,
            showProgress: c.showProgress ?? root.showProgress,
            pauseOnHover: c.pauseOnHover ?? root.pauseOnHover,
            actions: actions.length > 0
                     ? JSON.stringify(actions.map(a => ({ text: a.text, type: a.type, danger: a.danger })))
                     : ""
        }
        const existing = __placementOf[key]
        if (existing) {
            const list = __list(existing)
            const i = list.indexOf(key)
            if (i >= 0) {
                for (const role in data)
                    list.notices.setProperty(i, role, data[role])
                list.notices.setProperty(i, "revision", list.notices.get(i).revision + 1)
                return key
            }
        }
        const placement = c.placement ?? root.placement
        const list = __list(placement)
        __placementOf[key] = placement
        list.notices.append(Object.assign({ key, content: "", leaving: false, revision: 0 }, data))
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
    function success(config: var): string { return open(Object.assign({}, config, { type: "success" })) }
    function info(config: var): string { return open(Object.assign({}, config, { type: "info" })) }
    function warning(config: var): string { return open(Object.assign({}, config, { type: "warning" })) }
    function error(config: var): string { return open(Object.assign({}, config, { type: "error" })) }
    // Closes the notification with `key`, or every notification without a key.
    // Untyped on purpose so that destroy() without an argument runs.
    function destroy(key) {
        if (key === undefined) {
            for (let i = 0; i < corners.count; ++i)
                (corners.itemAt(i) as FeedbackNoticeList).dismissAll()
        } else if (__placementOf[String(key)]) {
            __list(__placementOf[String(key)]).dismiss(String(key))
        }
    }

    property int __counter: 0
    property var __callbacks: ({})
    property var __placementOf: ({})
    readonly property list<string> __placements: ["topRight", "topLeft", "bottomRight", "bottomLeft", "top", "bottom"]

    // Calls callbacks[name] if it is a function. (No `?.()`: qmlcachegen 6.12 crashes on it.)
    function __call(callbacks: var, name: var) {
        const fn = callbacks ? callbacks[name] : undefined
        if (typeof fn === "function")
            fn()
    }
    function __list(placement: string): FeedbackNoticeList {
        const i = Math.max(0, __placements.indexOf(placement))
        return corners.itemAt(i) as FeedbackNoticeList
    }
    function __closed(key: string) {
        const callbacks = __callbacks[key]
        const placement = __placementOf[key]
        // Forget the key unless a new notification reused it meanwhile.
        if (placement === undefined || __list(placement).indexOf(key) < 0) {
            delete __callbacks[key]
            delete __placementOf[key]
        }
        root.__call(callbacks, "onClose")
    }

    Repeater {
        id: corners
        model: root.__placements
        delegate: FeedbackNoticeList {
            required property string modelData
            anchors.fill: parent
            kind: "notification"
            placement: modelData
            offset: modelData.startsWith("bottom") ? root.bottomOffset : root.topOffset
            edgeMargin: root.Ant.token.marginLG
            gap: root.Ant.token.margin
            stack: root.stack
            stackThreshold: root.stackThreshold
            stackOffset: 8
            motionOffset: 64
            noticeWidth: 384
            onNoticeClicked: key => root.__call(root.__callbacks[key], "onClick")
            onNoticeClosed: key => root.__closed(key)
            onActionTriggered: (key, action) => root.__call(root.__callbacks[key]?.actions, action)
        }
    }
}
